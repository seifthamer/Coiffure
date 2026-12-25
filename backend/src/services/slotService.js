const Availability = require('../models/Availability');
const Booking = require('../models/Booking');
const Location = require('../models/Location');
const Service = require('../models/Service');
const TimeOff = require('../models/TimeOff');
const User = require('../models/User');
const { AppError } = require('../utils/errors');
const {
  dayjs,
  TZ,
  minutesFromHHMM,
  closingMinutes,
  minutesToHHMM,
  nowInTunis,
} = require('../utils/time');

const LEAD_MIN = 30;
const HOLDING_STATUSES = ['confirmed', 'completed'];

function clockBlock(startTime, endTime) {
  const start = minutesFromHHMM(startTime);
  let end = minutesFromHHMM(endTime);
  if (start < 0 || end < 0) return null;
  if (end <= start) end += 24 * 60;
  return { start, end };
}

function blocksOverlap(left, right) {
  return left.start < right.end && left.end > right.start;
}

function isFreeStart(time, durationMin, blocks) {
  const start = minutesFromHHMM(time);
  if (start < 0 || durationMin < 1) return false;
  const next = { start, end: start + durationMin };
  return !blocks.some((block) => blocksOverlap(next, block));
}

function mergeRanges(ranges) {
  const intervals = ranges
    .map((range) => ({
      start: minutesFromHHMM(range.start),
      end: minutesFromHHMM(range.end),
    }))
    .filter((range) => range.start < range.end)
    .sort((a, b) => a.start - b.start || a.end - b.end);

  const merged = [];
  for (const interval of intervals) {
    const last = merged[merged.length - 1];
    if (!last || interval.start > last.end) {
      merged.push({ ...interval });
    } else if (interval.end > last.end) {
      last.end = interval.end;
    }
  }
  return merged.map((interval) => ({
    start: minutesToHHMM(interval.start),
    end: minutesToHHMM(interval.end),
  }));
}

function intersectRanges(left, right) {
  const result = [];
  for (const a of left) {
    for (const b of right) {
      const start = Math.max(minutesFromHHMM(a.start), minutesFromHHMM(b.start));
      const end = Math.min(minutesFromHHMM(a.end), minutesFromHHMM(b.end));
      if (start < end) {
        result.push({ start: minutesToHHMM(start), end: minutesToHHMM(end) });
      }
    }
  }
  return mergeRanges(result);
}

function candidateStarts(ranges, stepMin, durationMin) {
  const step = Math.max(5, stepMin || 15);
  const starts = [];
  for (const range of ranges) {
    let cursor = minutesFromHHMM(range.start);
    const end = minutesFromHHMM(range.end);
    while (cursor + durationMin <= end) {
      starts.push(minutesToHHMM(cursor));
      cursor += step;
    }
  }
  return starts;
}

function bookableRanges({
  salonWindow,
  configured,
  weeklyRanges,
  timeOffs = [],
  locationId,
}) {
  const base = configured ? weeklyRanges : salonWindow;
  return intersectRanges(salonWindow, workingRanges(base, timeOffs, locationId));
}

function workingRanges(weeklyRanges, timeOffs, locationId) {
  const relevant = timeOffs.filter(
    (item) => !item.locationId || String(item.locationId) === String(locationId),
  );
  if (relevant.some((item) => item.type === 'off')) return [];
  const custom =
    relevant.find((item) => item.type === 'custom' && item.locationId) ||
    relevant.find((item) => item.type === 'custom');
  if (custom) return custom.ranges || [];
  return weeklyRanges;
}

async function loadActiveServices(serviceIds) {
  const services = await Service.find({ _id: { $in: serviceIds }, isActive: true });
  if (services.length !== serviceIds.length) {
    throw new AppError(400, 'VALIDATION_ERROR', 'One or more services are unavailable');
  }
  const byId = new Map(services.map((service) => [String(service._id), service]));
  return serviceIds.map((id) => byId.get(String(id)));
}

async function generateSlots({
  locationId,
  employeeId,
  date,
  serviceIds,
  durationMin: storedDuration,
  excludeBookingId,
  ignoreLead = false,
}) {
  const today = nowInTunis().format('YYYY-MM-DD');
  if (date < today) return [];

  const location = await Location.findOne({ _id: locationId, isActive: true });
  if (!location) throw new AppError(404, 'NOT_FOUND', 'Location not found');

  const durationMin = Number.isFinite(storedDuration) && storedDuration > 0
    ? storedDuration
    : (await loadActiveServices(serviceIds)).reduce((sum, service) => sum + service.durationMin, 0);
  const dateObj = dayjs.tz(date, 'YYYY-MM-DD', TZ);
  const weekday = dateObj.day();
  const opening = (location.openingHours || []).find((hour) => hour.day === weekday);
  if (!opening || opening.closed) return [];

  const closeAt = closingMinutes(opening.open, opening.close);
  let ranges = [{ start: opening.open, end: minutesToHHMM(closeAt) }];
  const stepMin = 15;
  if (employeeId) {
    const employee = await User.findOne({
      _id: employeeId,
      role: 'employee',
      status: 'active',
      locationIds: locationId,
    }).select('_id');
    if (!employee) throw new AppError(404, 'NOT_FOUND', 'Employee not found');
    const [weeklyRows, offs] = await Promise.all([
      Availability.find({ employeeId, locationId }).select('weekday ranges'),
      TimeOff.find({ employeeId, date }).select('locationId type ranges'),
    ]);
    const weekly = weeklyRows.find((row) => row.weekday === weekday);
    ranges = bookableRanges({
      salonWindow: ranges,
      configured: weeklyRows.length > 0,
      weeklyRanges: weekly ? weekly.ranges : [],
      timeOffs: offs,
      locationId,
    });
  }
  let slots = candidateStarts(ranges, stepMin, durationMin);
  const blocks = await holdingBlocks({
    locationId,
    employeeId,
    date,
    excludeBookingId,
  });
  slots = slots.filter((time) => isFreeStart(time, durationMin, blocks));

  if (date === today) {
    const cutoff = ignoreLead ? nowInTunis() : nowInTunis().add(LEAD_MIN, 'minute');
    slots = slots.filter((time) => {
      const start = dayjs.tz(`${date} ${time}`, 'YYYY-MM-DD HH:mm', TZ);
      return !start.isBefore(cutoff);
    });
  }

  return slots;
}

function holdingQuery({ locationId, employeeId, date, excludeBookingId }) {
  const query = {
    locationId,
    date,
    status: { $in: HOLDING_STATUSES },
  };
  if (excludeBookingId) query._id = { $ne: excludeBookingId };
  if (employeeId) {
    query.$or = [{ employeeId }, { employeeId: null }];
  }
  return query;
}

async function holdingBlocks({ locationId, employeeId, date, excludeBookingId }) {
  const rows = await Booking.find(
    holdingQuery({ locationId, employeeId, date, excludeBookingId }),
  ).select('startTime endTime');
  return rows.map((row) => clockBlock(row.startTime, row.endTime)).filter(Boolean);
}

async function hasHoldingClash(doc, { session, excludeId } = {}) {
  const next = clockBlock(doc.startTime, doc.endTime);
  if (!next) return false;
  let finder = Booking.find(
    holdingQuery({
      locationId: doc.locationId,
      employeeId: doc.employeeId,
      date: doc.date,
      excludeBookingId: excludeId,
    }),
  ).select('startTime endTime');
  if (session) finder = finder.session(session);
  const rows = await finder;
  return rows.some((row) => {
    const block = clockBlock(row.startTime, row.endTime);
    return block && blocksOverlap(next, block);
  });
}

module.exports = {
  LEAD_MIN,
  HOLDING_STATUSES,
  mergeRanges,
  intersectRanges,
  candidateStarts,
  workingRanges,
  bookableRanges,
  loadActiveServices,
  generateSlots,
  clockBlock,
  blocksOverlap,
  isFreeStart,
  hasHoldingClash,
};
