const Availability = require('../models/Availability');
const Booking = require('../models/Booking');
const Location = require('../models/Location');
const TimeOff = require('../models/TimeOff');
const { AppError } = require('../utils/errors');
const { closingMinutes, minutesFromHHMM } = require('../utils/time');
const {
  createWalkInBooking,
  presentBooking,
  setBookingStatus,
} = require('./bookingService');

function ownsLocation(user, locationId) {
  return (user.locationIds || []).some((id) => String(id) === String(locationId));
}

function assertInsideSalon(ranges, opening) {
  if (!opening || opening.closed) {
    if (ranges.length > 0) {
      throw new AppError(400, 'VALIDATION_ERROR', 'The salon is closed that day');
    }
    return;
  }
  const open = minutesFromHHMM(opening.open);
  const close = closingMinutes(opening.open, opening.close);
  for (const range of ranges) {
    const start = minutesFromHHMM(range.start);
    const end = minutesFromHHMM(range.end);
    if (start < open || end > close) {
      throw new AppError(400, 'VALIDATION_ERROR', 'Stay inside the salon hours');
    }
  }
}

function assertRanges(ranges) {
  const items = ranges
    .map((range) => ({
      start: minutesFromHHMM(range.start),
      end: minutesFromHHMM(range.end),
    }))
    .sort((a, b) => a.start - b.start);
  for (let index = 0; index < items.length; index += 1) {
    if (items[index].start >= items[index].end) {
      throw new AppError(400, 'VALIDATION_ERROR', 'A range must end after it starts');
    }
    if (index > 0 && items[index].start < items[index - 1].end) {
      throw new AppError(400, 'VALIDATION_ERROR', 'Ranges overlap');
    }
  }
}

function toPublicUser(user) {
  return {
    id: String(user._id),
    fullName: user.fullName,
    email: user.email,
    phone: user.phone || '',
    address: user.address || '',
    mapLink: user.mapLink || '',
    role: user.role,
    status: user.status,
    locationIds: (user.locationIds || []).map(String),
    avatarUrl: user.avatarUrl || null,
    createdAt: user.createdAt,
  };
}

async function readAvailability(userId) {
  const rows = await Availability.find({ employeeId: userId }).sort({ weekday: 1 });
  return rows.map((row) => ({
    id: String(row._id),
    locationId: String(row.locationId),
    weekday: row.weekday,
    ranges: row.ranges.map((range) => ({ start: range.start, end: range.end })),
    slotStepMin: row.slotStepMin,
  }));
}

async function saveAvailability(user, body) {
  if (user.role === 'employee' && !ownsLocation(user, body.locationId)) {
    throw new AppError(403, 'FORBIDDEN', 'You are not assigned to this salon');
  }
  const location = await Location.findById(body.locationId).select('openingHours');
  if (!location) throw new AppError(404, 'NOT_FOUND', 'Location not found');
  const seen = new Set();
  for (const day of body.days) {
    if (seen.has(day.weekday)) {
      throw new AppError(400, 'VALIDATION_ERROR', 'Duplicate weekday');
    }
    seen.add(day.weekday);
    assertRanges(day.ranges);
    const opening = (location.openingHours || []).find((hour) => hour.day === day.weekday);
    assertInsideSalon(day.ranges, opening);
  }
  const saved = [];
  for (let weekday = 0; weekday < 7; weekday += 1) {
    const day = body.days.find((item) => item.weekday === weekday);
    const row = await Availability.findOneAndUpdate(
      { employeeId: user._id, locationId: body.locationId, weekday },
      { ranges: day ? day.ranges : [], slotStepMin: 15 },
      { upsert: true, new: true, setDefaultsOnInsert: true },
    );
    saved.push(row);
  }
  return saved.map((row) => ({
    id: String(row._id),
    locationId: String(row.locationId),
    weekday: row.weekday,
    ranges: row.ranges.map((range) => ({ start: range.start, end: range.end })),
    slotStepMin: row.slotStepMin,
  }));
}

async function readTimeOff(userId) {
  const rows = await TimeOff.find({ employeeId: userId }).sort({ date: 1 });
  return rows.map(toTimeOff);
}

function toTimeOff(row) {
  return {
    id: String(row._id),
    locationId: row.locationId ? String(row.locationId) : null,
    date: row.date,
    type: row.type,
    ranges: (row.ranges || []).map((range) => ({ start: range.start, end: range.end })),
    note: row.note || '',
  };
}

async function addDayOff(user, body) {
  if (body.locationId && user.role === 'employee' && !ownsLocation(user, body.locationId)) {
    throw new AppError(403, 'FORBIDDEN', 'You are not assigned to this salon');
  }
  const taken = await TimeOff.findOne({ employeeId: user._id, date: body.date }).select('_id');
  if (taken) throw new AppError(400, 'VALIDATION_ERROR', 'This day is already off');
  const row = await TimeOff.create({
    employeeId: user._id,
    locationId: body.locationId || null,
    date: body.date,
    type: 'off',
    ranges: [],
    note: body.note || '',
  });
  return toTimeOff(row);
}

async function removeTimeOff(user, id) {
  const row = await TimeOff.findOne({ _id: id, employeeId: user._id });
  if (!row) throw new AppError(404, 'NOT_FOUND', 'Time off not found');
  await row.deleteOne();
}

async function myBookings(user, query) {
  const filter = {
    $or: [
      { employeeId: user._id },
      { employeeId: null, locationId: { $in: user.locationIds } },
    ],
  };
  if (query.status) filter.status = query.status;
  if (query.from || query.to) {
    filter.date = {};
    if (query.from) filter.date.$gte = query.from;
    if (query.to) filter.date.$lte = query.to;
  }
  const rows = await Booking.find(filter).sort({ date: 1, startTime: 1 }).limit(300);
  return Promise.all(rows.map((row) => presentBooking(row)));
}

async function acceptBooking(user, id) {
  if (user.role !== 'employee') {
    throw new AppError(403, 'FORBIDDEN', 'Only a barber can accept a booking');
  }
  const booking = await Booking.findOneAndUpdate(
    {
      _id: id,
      employeeId: null,
      status: 'confirmed',
      locationId: { $in: user.locationIds },
    },
    { employeeId: user._id },
    { new: true },
  );
  if (booking) return presentBooking(booking);
  const existing = await Booking.findById(id);
  if (!existing) throw new AppError(404, 'NOT_FOUND', 'Booking not found');
  if (existing.employeeId) {
    throw new AppError(409, 'ALREADY_ACCEPTED', 'Another barber already accepted this booking');
  }
  throw new AppError(403, 'FORBIDDEN', 'This booking cannot be accepted');
}

async function walkIn(user, body) {
  if (!ownsLocation(user, body.locationId)) {
    throw new AppError(403, 'FORBIDDEN', 'You are not assigned to this salon');
  }
  return createWalkInBooking({ ...body, employeeId: String(user._id) });
}

async function changeMyBooking(user, id, status) {
  const booking = await Booking.findOne({ _id: id, employeeId: user._id });
  if (!booking) throw new AppError(404, 'NOT_FOUND', 'Booking not found');
  return setBookingStatus(booking, status, 'employee');
}

async function updateProfile(user, body) {
  user.fullName = body.fullName;
  user.phone = body.phone;
  await user.save();
  return toPublicUser(user);
}

module.exports = {
  assertRanges,
  toPublicUser,
  readAvailability,
  saveAvailability,
  readTimeOff,
  addDayOff,
  removeTimeOff,
  myBookings,
  acceptBooking,
  walkIn,
  changeMyBooking,
  updateProfile,
};
