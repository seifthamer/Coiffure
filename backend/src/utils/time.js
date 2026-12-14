const dayjs = require('dayjs');
const utc = require('dayjs/plugin/utc');
const timezone = require('dayjs/plugin/timezone');
const customParseFormat = require('dayjs/plugin/customParseFormat');

dayjs.extend(utc);
dayjs.extend(timezone);
dayjs.extend(customParseFormat);

const TZ = 'Africa/Tunis';
const HHMM = /^([01]\d|2[0-3]):[0-5]\d$/;
const ISO_DATE = /^\d{4}-\d{2}-\d{2}$/;

function nowInTunis() {
  return dayjs().tz(TZ);
}

function minutesFromHHMM(value) {
  const [hours, minutes] = value.split(':').map(Number);
  return hours * 60 + minutes;
}

function closingMinutes(open, close) {
  const start = minutesFromHHMM(open);
  const end = minutesFromHHMM(close);
  if (close === '00:00' && start > 0) return 24 * 60;
  return end;
}

function minutesToHHMM(total) {
  const hours = Math.floor(total / 60);
  const minutes = total % 60;
  return `${String(hours).padStart(2, '0')}:${String(minutes).padStart(2, '0')}`;
}

function tunisDateTime(dateStr, hhmm) {
  const value = dayjs.tz(`${dateStr} ${hhmm}`, 'YYYY-MM-DD HH:mm', TZ);
  if (!value.isValid()) {
    throw new Error('Invalid Tunis date time');
  }
  return value.toDate();
}

function isValidTunisDate(value) {
  if (typeof value !== 'string' || !ISO_DATE.test(value)) return false;
  const parsed = dayjs.tz(value, 'YYYY-MM-DD', TZ);
  return parsed.isValid() && parsed.format('YYYY-MM-DD') === value;
}

function tunisDayBounds(dateStr) {
  const start = dayjs.tz(dateStr, 'YYYY-MM-DD', TZ);
  if (!start.isValid() || start.format('YYYY-MM-DD') !== dateStr) {
    throw new Error('Invalid Tunis date');
  }
  return {
    start: start.toDate(),
    end: start.add(1, 'day').toDate(),
  };
}

module.exports = {
  dayjs,
  TZ,
  HHMM,
  ISO_DATE,
  nowInTunis,
  minutesFromHHMM,
  closingMinutes,
  minutesToHHMM,
  tunisDateTime,
  isValidTunisDate,
  tunisDayBounds,
};
