const mongoose = require('mongoose');
const Booking = require('../models/Booking');
const Location = require('../models/Location');
const User = require('../models/User');
const { AppError } = require('../utils/errors');
const { bookingCode } = require('../utils/code');
const { minutesFromHHMM, minutesToHHMM, nowInTunis, tunisDateTime } = require('../utils/time');
const { generateSlots, hasHoldingClash, loadActiveServices } = require('./slotService');

const CANCEL_WINDOW_MS = 3 * 60 * 60 * 1000;

function isTransactionError(err) {
  if (!err || err instanceof AppError) return false;
  const message = `${err.message || ''}`;
  const labels = []
    .concat(err.errorLabels || [])
    .concat(err.errorResponse?.errorLabels || []);
  if (
    labels.includes('TransientTransactionError')
    || labels.includes('UnknownTransactionCommitResult')
  ) {
    return true;
  }
  if ([20, 112, 244, 251, 263, 303].includes(err.code)) return true;
  return /replica set|transaction numbers|transaction/i.test(message);
}

async function insertWithCode(doc, session) {
  for (let attempt = 0; attempt < 5; attempt += 1) {
    try {
      const payload = { ...doc, code: bookingCode() };
      if (session) {
        const [created] = await Booking.create([payload], { session });
        return created;
      }
      return Booking.create(payload);
    } catch (err) {
      if (err?.code === 11000) continue;
      throw err;
    }
  }
  throw new AppError(500, 'INTERNAL', 'Could not assign a booking code');
}

function clientSnapshot(client) {
  const phone = client.whatsapp || client.phone || '';
  return {
    name: client.name || '',
    phone,
    whatsapp: client.whatsapp || phone,
    address: client.address || '',
    mapLink: client.mapLink || '',
    facebook: client.facebook || '',
    instagram: client.instagram || '',
  };
}

async function reserveInTransaction(doc) {
  const session = await mongoose.startSession();
  try {
    let created;
    await session.withTransaction(async () => {
      const clash = await hasHoldingClash(doc, { session });
      if (clash) {
        throw new AppError(409, 'SLOT_TAKEN', 'That time was just taken');
      }
      created = await insertWithCode(doc, session);
    });
    if (!created) throw new AppError(409, 'SLOT_TAKEN', 'That time was just taken');
    return created;
  } finally {
    await session.endSession();
  }
}

async function reserveWithAtomicOverlap(doc) {
  const created = await insertWithCode(doc);
  const clash = await hasHoldingClash(doc, { excludeId: created._id });
  if (clash) {
    await Booking.deleteOne({ _id: created._id });
    throw new AppError(409, 'SLOT_TAKEN', 'That time was just taken');
  }
  return created;
}

async function reserve(doc) {
  try {
    return await reserveInTransaction(doc);
  } catch (err) {
    if (err instanceof AppError) throw err;
    if (!isTransactionError(err)) throw err;
    console.error(`Booking transaction failed (${err.message}). Using atomic overlap check.`);
    return reserveWithAtomicOverlap(doc);
  }
}

async function buildBookingDoc(input) {
  const today = nowInTunis().format('YYYY-MM-DD');
  if (input.date < today) {
    throw new AppError(400, 'VALIDATION_ERROR', 'Date is in the past');
  }
  const slots = await generateSlots(input);
  if (!slots.includes(input.startTime)) {
    throw new AppError(409, 'SLOT_TAKEN', 'That time was just taken');
  }
  const services = await loadActiveServices(input.serviceIds);
  const totalDurationMin = services.reduce((sum, service) => sum + service.durationMin, 0);
  const totalPrice = services.reduce((sum, service) => sum + service.price, 0);
  const endMinutes = minutesFromHHMM(input.startTime) + totalDurationMin;
  if (endMinutes >= 24 * 60) {
    throw new AppError(409, 'SLOT_TAKEN', 'That time was just taken');
  }
  const startAt = tunisDateTime(input.date, input.startTime);
  return {
    locationId: input.locationId,
    employeeId: input.employeeId || null,
    clientUserId: input.clientUserId || null,
    serviceIds: input.serviceIds,
    servicesSnapshot: services.map((service) => ({
      name: {
        fr: service.name.fr,
        ar: service.name.ar,
        en: service.name.en,
      },
      price: service.price,
      durationMin: service.durationMin,
    })),
    date: input.date,
    startTime: input.startTime,
    endTime: minutesToHHMM(endMinutes),
    startAt,
    endAt: new Date(startAt.getTime() + totalDurationMin * 60 * 1000),
    totalPrice,
    totalDurationMin,
    client: clientSnapshot(input.client),
    source: input.source || 'app',
    status: 'confirmed',
    note: input.note || '',
  };
}

async function createPublicBooking(input, user) {
  if (!user || user.role !== 'client') {
    throw new AppError(403, 'FORBIDDEN', 'Sign in as a client before booking');
  }
  const employee = await User.findOne({
    _id: input.employeeId,
    role: 'employee',
    status: 'active',
    locationIds: input.locationId,
  }).select('_id');
  if (!employee) {
    throw new AppError(400, 'INVALID_LOCATION', 'Barber is not active at this salon');
  }
  const phone = user.phone || '';
  const booking = await reserve(await buildBookingDoc({
    ...input,
    employeeId: String(employee._id),
    clientUserId: user._id,
    source: 'app',
    client: {
      name: user.fullName,
      phone,
      whatsapp: phone,
      address: user.address || '',
      mapLink: user.mapLink || '',
    },
  }));
  return presentBooking(booking);
}

async function createAssignedBooking(input) {
  const employee = await User.findOne({
    _id: input.employeeId,
    role: 'employee',
    status: 'active',
    locationIds: input.locationId,
  }).select('_id');
  if (!employee) {
    throw new AppError(400, 'INVALID_LOCATION', 'Barber is not active at this salon');
  }
  const booking = await reserve(await buildBookingDoc({
    ...input,
    employeeId: String(employee._id),
    source: 'app',
    clientUserId: input.clientUserId || null,
    client: clientSnapshot(input.client),
  }));
  return presentBooking(booking);
}

async function createWalkInBooking(input) {
  const booking = await reserve(await buildBookingDoc({
    ...input,
    source: 'walk_in',
    ignoreLead: true,
    client: clientSnapshot({
      name: input.client.name,
      phone: input.client.phone || '',
      whatsapp: input.client.phone || '',
    }),
  }));
  return presentBooking(booking);
}

const STATUS_MOVES = {
  confirmed: ['completed', 'cancelled', 'no_show'],
  completed: ['confirmed'],
};

async function setBookingStatus(booking, status, actor) {
  const allowed = STATUS_MOVES[booking.status] || [];
  if (!allowed.includes(status)) {
    throw new AppError(409, 'NOT_CANCELLABLE', 'This booking can no longer be changed');
  }
  booking.status = status;
  if (status === 'cancelled') booking.cancelledBy = actor;
  if (status === 'confirmed') booking.cancelledBy = undefined;
  await booking.save();
  return presentBooking(booking);
}

async function rescheduleBooking(booking, patch) {
  if (booking.status !== 'confirmed') {
    throw new AppError(409, 'NOT_CANCELLABLE', 'This booking can no longer be changed');
  }
  const employeeId = patch.employeeId || (booking.employeeId ? String(booking.employeeId) : undefined);
  const date = patch.date || booking.date;
  const startTime = patch.startTime || booking.startTime;
  if (employeeId) {
    const employee = await User.findOne({
      _id: employeeId,
      role: 'employee',
      status: 'active',
      locationIds: booking.locationId,
    }).select('_id');
    if (!employee) throw new AppError(400, 'INVALID_LOCATION', 'Barber is not active at this salon');
  }
  const slots = await generateSlots({
    locationId: String(booking.locationId),
    employeeId,
    date,
    serviceIds: booking.serviceIds.map(String),
    durationMin: booking.totalDurationMin,
    excludeBookingId: booking._id,
    ignoreLead: true,
  });
  if (!slots.includes(startTime)) {
    throw new AppError(409, 'SLOT_TAKEN', 'That time was just taken');
  }
  const endMinutes = minutesFromHHMM(startTime) + booking.totalDurationMin;
  const startAt = tunisDateTime(date, startTime);
  const endAt = new Date(startAt.getTime() + booking.totalDurationMin * 60 * 1000);
  const clash = await hasHoldingClash({
    locationId: booking.locationId,
    employeeId: employeeId || null,
    date,
    startTime,
    endTime: minutesToHHMM(endMinutes),
  }, { excludeId: booking._id });
  if (clash) throw new AppError(409, 'SLOT_TAKEN', 'That time was just taken');
  booking.employeeId = employeeId || null;
  booking.date = date;
  booking.startTime = startTime;
  booking.endTime = minutesToHHMM(endMinutes);
  booking.startAt = startAt;
  booking.endAt = endAt;
  await booking.save();
  return presentBooking(booking);
}

async function listBookings(filter) {
  const query = {};
  if (filter.employeeId) query.employeeId = filter.employeeId;
  if (filter.locationId) query.locationId = filter.locationId;
  if (filter.status) query.status = filter.status;
  if (filter.from || filter.to) {
    query.date = {};
    if (filter.from) query.date.$gte = filter.from;
    if (filter.to) query.date.$lte = filter.to;
  }
  const rows = await Booking.find(query).sort({ startAt: 1 }).limit(300);
  return Promise.all(rows.map((row) => presentBooking(row)));
}

async function findOwnedBooking(code, phone) {
  const booking = await Booking.findOne({ code: code.toUpperCase() });
  if (!booking || booking.client.phone !== phone) {
    throw new AppError(404, 'NOT_FOUND', 'Booking not found');
  }
  return booking;
}

async function lookupPublicBooking(code, phone) {
  const booking = await findOwnedBooking(code, phone);
  return presentBooking(booking);
}

async function cancelPublicBooking(code, phone) {
  const booking = await findOwnedBooking(code, phone);
  if (booking.status !== 'confirmed') {
    throw new AppError(409, 'NOT_CANCELLABLE', 'This booking can no longer be cancelled');
  }
  if (booking.startAt.getTime() <= Date.now() + CANCEL_WINDOW_MS) {
    throw new AppError(403, 'CANCEL_TOO_LATE', 'Cancellation closes 3 hours before the appointment');
  }
  booking.status = 'cancelled';
  booking.cancelledBy = 'client';
  await booking.save();
  return presentBooking(booking);
}

async function presentBooking(booking) {
  const [location, employee] = await Promise.all([
    Location.findById(booking.locationId).select('name address city phone'),
    booking.employeeId ? User.findById(booking.employeeId).select('fullName') : null,
  ]);
  const client = booking.client || {};
  return {
    id: String(booking._id),
    code: booking.code,
    location: {
      id: String(booking.locationId),
      name: location?.name || '',
      address: location?.address || '',
      city: location?.city || '',
      phone: location?.phone || '',
    },
    employee: booking.employeeId
      ? {
        id: String(booking.employeeId),
        fullName: employee?.fullName || '',
      }
      : null,
    serviceIds: (booking.serviceIds || []).map(String),
    services: (booking.servicesSnapshot || []).map((service) => ({
      name: {
        fr: service.name.fr,
        ar: service.name.ar,
        en: service.name.en,
      },
      price: service.price,
      durationMin: service.durationMin,
    })),
    date: booking.date,
    startTime: booking.startTime,
    endTime: booking.endTime,
    startAt: booking.startAt.toISOString(),
    endAt: booking.endAt.toISOString(),
    totalPrice: booking.totalPrice,
    totalDurationMin: booking.totalDurationMin,
    client: {
      name: client.name || '',
      phone: client.phone || '',
      whatsapp: client.whatsapp || client.phone || '',
      address: client.address || '',
      mapLink: client.mapLink || '',
      facebook: client.facebook || '',
      instagram: client.instagram || '',
    },
    status: booking.status,
    note: booking.note || '',
    source: booking.source,
  };
}

module.exports = {
  createPublicBooking,
  createAssignedBooking,
  createWalkInBooking,
  lookupPublicBooking,
  cancelPublicBooking,
  listBookings,
  setBookingStatus,
  rescheduleBooking,
  presentBooking,
};
