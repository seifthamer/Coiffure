const bcrypt = require('bcryptjs');
const Availability = require('../models/Availability');
const Booking = require('../models/Booking');
const Catalog = require('../models/Catalog');
const { SERVICE_CATEGORIES } = require('../constants/serviceCategories');
const Client = require('../models/Client');
const Location = require('../models/Location');
const RefreshToken = require('../models/RefreshToken');
const Service = require('../models/Service');
const TimeOff = require('../models/TimeOff');
const User = require('../models/User');
const env = require('../config/env');
const { AppError } = require('../utils/errors');
const { nowInTunis } = require('../utils/time');
const { removeStoredPhoto } = require('../middleware/servicePhoto');
const {
  createAssignedBooking,
  listBookings,
  presentBooking,
  rescheduleBooking,
  setBookingStatus,
} = require('./bookingService');
const { readAvailability, toPublicUser } = require('./meService');

const BCRYPT_COST = 12;

async function activeSalon() {
  const salon = await Location.findOne({ isActive: true }).sort({ name: 1 });
  if (!salon) throw new AppError(400, 'INVALID_LOCATION', 'No salon is active');
  return salon;
}

function salonOpenOn(location, weekday) {
  const day = (location.openingHours || []).find((item) => item.day === weekday);
  return Boolean(day && !day.closed);
}

function employeeOnDuty(user, { off, shifts, openSalons, weekday }) {
  if (user.status !== 'active' || off) return false;
  if (shifts.length === 0) {
    const ids = (user.locationIds || []).map(String);
    if (!ids.length) return openSalons.size > 0;
    return ids.some((id) => openSalons.has(id));
  }
  return shifts.some(
    (shift) => shift.weekday === weekday
      && shift.ranges
      && shift.ranges.length > 0
      && openSalons.has(String(shift.locationId)),
  );
}

async function listEmployees(status) {
  const query = { role: 'employee' };
  if (status) query.status = status;
  const rows = await User.find(query).sort({ createdAt: -1 });
  if (!rows.length) return [];
  const today = nowInTunis();
  const date = today.format('YYYY-MM-DD');
  const weekday = today.day();
  const ids = rows.map((row) => row._id);
  const [availability, timeOff, locations] = await Promise.all([
    Availability.find({ employeeId: { $in: ids } }).select('employeeId locationId weekday ranges'),
    TimeOff.find({ employeeId: { $in: ids }, date, type: 'off' }).select('employeeId'),
    Location.find({ isActive: true }).select('openingHours'),
  ]);
  const off = new Set(timeOff.map((item) => String(item.employeeId)));
  const shiftsByEmployee = new Map();
  for (const shift of availability) {
    const key = String(shift.employeeId);
    const list = shiftsByEmployee.get(key) || [];
    list.push(shift);
    shiftsByEmployee.set(key, list);
  }
  const openSalons = new Set(
    locations
      .filter((location) => salonOpenOn(location, weekday))
      .map((location) => String(location._id)),
  );
  return rows.map((user) => ({
    ...toPublicUser(user),
    onDuty: employeeOnDuty(user, {
      off: off.has(String(user._id)),
      shifts: shiftsByEmployee.get(String(user._id)) || [],
      openSalons,
      weekday,
    }),
  }));
}

async function createEmployee(body) {
  if (body.email === env.adminEmail) {
    throw new AppError(403, 'FORBIDDEN', 'This email cannot be used');
  }
  const salon = await activeSalon();
  const passwordHash = await bcrypt.hash(body.password, BCRYPT_COST);
  try {
    const user = await User.create({
      fullName: body.fullName,
      email: body.email,
      phone: body.phone,
      passwordHash,
      role: 'employee',
      status: 'active',
      locationIds: [salon._id],
    });
    return toPublicUser(user);
  } catch (err) {
    if (err && err.code === 11000) {
      throw new AppError(409, 'EMAIL_TAKEN', 'An account with this email already exists');
    }
    throw err;
  }
}

async function updateEmployee(id, patch) {
  const user = await User.findById(id);
  if (!user || user.role !== 'employee') {
    throw new AppError(404, 'NOT_FOUND', 'Employee not found');
  }
  if (patch.status) user.status = patch.status;
  if (patch.status === 'active' && !patch.locationIds) {
    const activeCount = await Location.countDocuments({
      _id: { $in: user.locationIds },
      isActive: true,
    });
    if (activeCount === 0) {
      user.locationIds = [(await activeSalon())._id];
    }
  }
  if (patch.locationIds) {
    const count = await Location.countDocuments({ _id: { $in: patch.locationIds } });
    if (count !== patch.locationIds.length) {
      throw new AppError(400, 'INVALID_LOCATION', 'Unknown salon');
    }
    user.locationIds = patch.locationIds;
  }
  if (patch.fullName) user.fullName = patch.fullName;
  if (patch.phone) user.phone = patch.phone;
  if (patch.email && patch.email !== user.email) {
    if (patch.email === env.adminEmail) {
      throw new AppError(403, 'FORBIDDEN', 'This email cannot be used');
    }
    user.email = patch.email;
  }
  if (patch.password) {
    user.passwordHash = await bcrypt.hash(patch.password, BCRYPT_COST);
  }
  try {
    await user.save();
  } catch (err) {
    if (err && err.code === 11000) {
      throw new AppError(409, 'EMAIL_TAKEN', 'An account with this email already exists');
    }
    throw err;
  }
  return toPublicUser(user);
}

async function deleteEmployee(id) {
  const user = await User.findById(id);
  if (!user || user.role !== 'employee') {
    throw new AppError(404, 'NOT_FOUND', 'Employee not found');
  }
  const used = await Booking.exists({ employeeId: user._id });
  if (used) {
    throw new AppError(409, 'ACCOUNT_IN_USE', 'This account has bookings');
  }
  await Promise.all([
    Availability.deleteMany({ employeeId: user._id }),
    TimeOff.deleteMany({ employeeId: user._id }),
    RefreshToken.deleteMany({ userId: user._id }),
  ]);
  await user.deleteOne();
}

async function employeeDetail(id) {
  const user = await User.findById(id);
  if (!user || user.role !== 'employee') {
    throw new AppError(404, 'NOT_FOUND', 'Employee not found');
  }
  const today = nowInTunis().format('YYYY-MM-DD');
  const [availability, bookings] = await Promise.all([
    readAvailability(user._id),
    listBookings({ employeeId: user._id, from: today }),
  ]);
  return { employee: toPublicUser(user), availability, bookings };
}

function toLocation(location) {
  return {
    id: String(location._id),
    name: location.name,
    address: location.address,
    city: location.city,
    phone: location.phone,
    whatsapp: location.whatsapp || '',
    mapLink: location.mapLink || '',
    facebook: location.facebook || '',
    instagram: location.instagram || '',
    tiktok: location.tiktok || '',
    openingHours: location.openingHours.map((hour) => ({
      day: hour.day,
      open: hour.open,
      close: hour.close,
      closed: hour.closed,
    })),
    isActive: location.isActive,
  };
}

function toClient(client, lastVisit, avatarUrl) {
  return {
    id: String(client._id),
    fullName: client.fullName,
    phone: client.phone,
    profession: client.profession || '',
    avatarUrl: avatarUrl || '',
    lastVisit: lastVisit || null,
    createdAt: client.createdAt,
  };
}

async function listClients() {
  const rows = await Client.find().sort({ createdAt: -1 });
  const phones = rows.map((row) => row.phone);
  const [visits, accounts] = await Promise.all([
    phones.length
      ? Booking.aggregate([
        { $match: { status: 'completed', 'client.phone': { $in: phones } } },
        { $group: { _id: '$client.phone', lastVisit: { $max: '$date' } } },
      ])
      : [],
    phones.length
      ? User.find({ role: 'client', phone: { $in: phones } }).select('phone avatarUrl')
      : [],
  ]);
  const lastByPhone = new Map(visits.map((item) => [item._id, item.lastVisit]));
  const avatarByPhone = new Map(
    accounts.filter((account) => account.avatarUrl).map((account) => [account.phone, account.avatarUrl]),
  );
  return rows.map((row) => toClient(
    row,
    lastByPhone.get(row.phone),
    avatarByPhone.get(row.phone),
  ));
}

async function createClient(body) {
  try {
    const client = await Client.create({
      fullName: body.fullName,
      phone: body.phone,
      profession: body.profession || '',
    });
    return toClient(client);
  } catch (err) {
    if (err && err.code === 11000) {
      throw new AppError(409, 'PHONE_TAKEN', 'A client with this phone already exists');
    }
    throw err;
  }
}

async function updateClient(id, body) {
  const client = await Client.findById(id);
  if (!client) throw new AppError(404, 'NOT_FOUND', 'Client not found');
  client.fullName = body.fullName;
  client.phone = body.phone;
  client.profession = body.profession || '';
  try {
    await client.save();
  } catch (err) {
    if (err && err.code === 11000) {
      throw new AppError(409, 'PHONE_TAKEN', 'A client with this phone already exists');
    }
    throw err;
  }
  return toClient(client);
}

async function deleteClient(id) {
  const client = await Client.findByIdAndDelete(id);
  if (!client) throw new AppError(404, 'NOT_FOUND', 'Client not found');
}

async function listLocations() {
  const rows = await Location.find({ isActive: true }).sort({ name: 1 });
  return rows.map(toLocation);
}

async function updateLocation(id, body) {
  const location = await Location.findById(id);
  if (!location) throw new AppError(404, 'NOT_FOUND', 'Location not found');
  location.name = body.name;
  location.address = body.address;
  location.city = body.city;
  location.phone = body.phone;
  location.whatsapp = body.whatsapp || '';
  location.mapLink = body.mapLink || '';
  location.facebook = body.facebook || '';
  location.instagram = body.instagram || '';
  location.tiktok = body.tiktok || '';
  location.openingHours = body.openingHours;
  await location.save();
  return toLocation(location);
}

function localizedText(value) {
  return {
    fr: value?.fr || '',
    ar: value?.ar || '',
    en: value?.en || '',
  };
}

function toService(service) {
  return {
    id: String(service._id),
    name: { fr: service.name.fr, ar: service.name.ar, en: service.name.en },
    description: localizedText(service.description),
    category: service.category,
    section: service.section || '',
    sortOrder: service.sortOrder || 0,
    price: service.price,
    priceFrom: Boolean(service.priceFrom),
    unit: service.unit || '',
    image: service.image || '',
    durationMin: service.durationMin,
    isActive: service.isActive,
  };
}

async function listServices() {
  const rows = await Service.find().sort({ category: 1, 'name.fr': 1 });
  return rows.map(toService);
}

async function createService(body) {
  const service = await Service.create({
    ...body,
    name: { ...body.name, en: body.name.en || body.name.fr },
  });
  await Catalog.updateOne(
    { key: 'catalog' },
    { $pull: { hiddenCategories: service.category } },
  );
  return toService(service);
}

async function updateService(id, body) {
  const service = await Service.findById(id);
  if (!service) throw new AppError(404, 'NOT_FOUND', 'Service not found');
  service.name = { ...body.name, en: body.name.en || body.name.fr };
  service.category = body.category;
  if (body.description) service.description = localizedText(body.description);
  if (body.section !== undefined) service.section = body.section;
  if (body.sortOrder !== undefined) service.sortOrder = body.sortOrder;
  if (body.priceFrom !== undefined) service.priceFrom = body.priceFrom;
  if (body.unit !== undefined) service.unit = body.unit;
  if (body.image !== undefined) service.image = body.image;
  service.price = body.price;
  service.durationMin = body.durationMin;
  service.isActive = body.isActive;
  await service.save();
  return toService(service);
}

async function setServicePhoto(id, image) {
  const service = await Service.findById(id);
  if (!service) throw new AppError(404, 'NOT_FOUND', 'Service not found');
  const previous = service.image;
  service.image = image;
  await service.save();
  if (previous && previous !== image) removeStoredPhoto(previous);
  return toService(service);
}

async function deleteService(id) {
  const service = await Service.findByIdAndDelete(id);
  if (!service) throw new AppError(404, 'NOT_FOUND', 'Service not found');
  removeStoredPhoto(service.image);
}

async function hiddenCategories() {
  const catalog = await Catalog.findOne({ key: 'catalog' }).select('hiddenCategories');
  return catalog?.hiddenCategories || [];
}

async function deleteCategory(category) {
  if (!SERVICE_CATEGORIES.includes(category)) {
    throw new AppError(400, 'VALIDATION_ERROR', 'Unknown category');
  }
  const rows = await Service.find({ category }).select('image');
  await Service.deleteMany({ category });
  for (const row of rows) removeStoredPhoto(row.image);
  await Catalog.updateOne(
    { key: 'catalog' },
    { $setOnInsert: { key: 'catalog' }, $addToSet: { hiddenCategories: category } },
    { upsert: true },
  );
}

async function adminBookings(query) {
  return listBookings(query);
}

async function adminCreateBooking(body) {
  const phone = body.client.phone;
  const account = await User.findOne({
    role: 'client',
    phone,
    status: { $in: ['active', 'pending'] },
  }).select('_id address mapLink');
  try {
    await Client.updateOne(
      { phone },
      { $setOnInsert: { fullName: body.client.name, phone, profession: '' } },
      { upsert: true },
    );
  } catch (err) {
    if (!err || err.code !== 11000) throw err;
  }
  return createAssignedBooking({
    ...body,
    clientUserId: account ? account._id : null,
    client: {
      name: body.client.name,
      phone,
      whatsapp: phone,
      address: account?.address || '',
      mapLink: account?.mapLink || '',
    },
  });
}

async function adminUpdateBooking(id, patch) {
  const booking = await Booking.findById(id);
  if (!booking) throw new AppError(404, 'NOT_FOUND', 'Booking not found');
  const moving = patch.employeeId || patch.date || patch.startTime;
  let current = booking;
  if (moving) {
    await rescheduleBooking(booking, patch);
    current = await Booking.findById(id);
  }
  if (patch.status) return setBookingStatus(current, patch.status, 'admin');
  return presentBooking(current);
}

function walletWindow(query) {
  const now = nowInTunis();
  const to = now.format('YYYY-MM-DD');
  if (query.range === 'day') return { from: query.date, to: query.date };
  if (query.range === 'week') {
    const weekday = now.day();
    const offset = weekday === 0 ? 6 : weekday - 1;
    return { from: now.subtract(offset, 'day').format('YYYY-MM-DD'), to };
  }
  if (query.range === 'month') {
    return { from: now.startOf('month').format('YYYY-MM-DD'), to };
  }
  return { from: to, to };
}

function addShare(bucket, key, fields, amount) {
  const current = bucket.get(key) || { ...fields, visits: 0, amount: 0 };
  current.visits += 1;
  current.amount += amount;
  bucket.set(key, current);
}

async function wallet(query) {
  const window = walletWindow(query);
  const rows = await Booking.find({
    date: { $gte: window.from, $lte: window.to },
    status: 'completed',
  }).sort({ startAt: -1 });
  const locationIds = [...new Set(rows.map((row) => String(row.locationId)))];
  const employeeIds = [
    ...new Set(rows.filter((row) => row.employeeId).map((row) => String(row.employeeId))),
  ];
  const [locations, employees] = await Promise.all([
    locationIds.length
      ? Location.find({ _id: { $in: locationIds } }).select('name city')
      : [],
    employeeIds.length
      ? User.find({ _id: { $in: employeeIds } }).select('fullName')
      : [],
  ]);
  const locationById = new Map(locations.map((item) => [String(item._id), item]));
  const employeeById = new Map(employees.map((item) => [String(item._id), item]));
  const bySalon = new Map();
  const byBarber = new Map();
  let total = 0;
  const entries = [];
  for (const row of rows) {
    const amount = row.totalPrice || 0;
    total += amount;
    const location = locationById.get(String(row.locationId));
    const employee = row.employeeId ? employeeById.get(String(row.employeeId)) : null;
    const locationId = String(row.locationId);
    const employeeId = row.employeeId ? String(row.employeeId) : '';
    addShare(
      bySalon,
      locationId,
      { id: locationId, name: location?.name || '', city: location?.city || '' },
      amount,
    );
    addShare(
      byBarber,
      employeeId || 'open',
      { id: employeeId, name: employee?.fullName || '' },
      amount,
    );
    if (entries.length < 40) {
      const client = row.client || {};
      entries.push({
        id: String(row._id),
        date: row.date,
        startTime: row.startTime,
        clientName: client.name || '',
        clientPhone: client.phone || '',
        locationName: location?.name || '',
        employeeName: employee?.fullName || '',
        amount,
        services: (row.servicesSnapshot || []).map((service) => ({
          fr: service.name?.fr || '',
          ar: service.name?.ar || '',
          en: service.name?.en || '',
        })),
      });
    }
  }
  const byAmount = (left, right) => right.amount - left.amount;
  const visits = rows.length;
  return {
    range: query.range,
    from: window.from,
    to: window.to,
    total,
    visits,
    average: visits === 0 ? 0 : Math.round((total / visits) * 10) / 10,
    salons: [...bySalon.values()].sort(byAmount),
    barbers: [...byBarber.values()].sort(byAmount),
    entries,
  };
}

async function stats(query) {
  const today = nowInTunis().format('YYYY-MM-DD');
  const from = query.from || nowInTunis().subtract(6, 'day').format('YYYY-MM-DD');
  const to = query.to || today;
  const [rows, locations, pendingEmployees] = await Promise.all([
    Booking.find({ date: { $gte: from, $lte: to } }),
    Location.find({ isActive: true }).sort({ name: 1 }),
    User.countDocuments({ role: 'employee', status: 'pending' }),
  ]);
  const active = (row) => row.status !== 'cancelled';
  const todayRows = rows.filter((row) => row.date === today);
  const days = [];
  let cursor = nowInTunis().subtract(6, 'day').startOf('day');
  for (let index = 0; index < 7; index += 1) {
    const date = cursor.format('YYYY-MM-DD');
    const matches = rows.filter((row) => row.date === date && active(row));
    days.push({
      date,
      count: matches.length,
      revenue: matches
        .filter((row) => row.status === 'completed')
        .reduce((sum, row) => sum + row.totalPrice, 0),
    });
    cursor = cursor.add(1, 'day');
  }
  return {
    todayCount: todayRows.filter(active).length,
    todayRevenue: todayRows
      .filter((row) => row.status === 'completed')
      .reduce((sum, row) => sum + row.totalPrice, 0),
    pendingEmployees,
    locations: locations.map((location) => {
      const mine = todayRows.filter((row) => String(row.locationId) === String(location._id));
      return {
        id: String(location._id),
        name: location.name,
        city: location.city,
        bookings: mine.filter(active).length,
        revenue: mine
          .filter((row) => row.status === 'completed')
          .reduce((sum, row) => sum + row.totalPrice, 0),
      };
    }),
    days,
  };
}

module.exports = {
  listEmployees,
  createEmployee,
  updateEmployee,
  deleteEmployee,
  listClients,
  createClient,
  updateClient,
  deleteClient,
  employeeDetail,
  listLocations,
  updateLocation,
  listServices,
  createService,
  updateService,
  setServicePhoto,
  deleteService,
  hiddenCategories,
  deleteCategory,
  adminBookings,
  adminCreateBooking,
  adminUpdateBooking,
  stats,
  wallet,
};
