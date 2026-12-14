const {
  TZ,
  isValidTunisDate,
  nowInTunis,
  tunisDateTime,
  tunisDayBounds,
} = require('./time');

describe('Africa/Tunis booking time', () => {
  test('wall-clock slot times are Africa/Tunis, not the host timezone', () => {
    const morning = tunisDateTime('2026-01-15', '10:30');
    const afterMidnight = tunisDateTime('2026-07-01', '00:30');

    expect(TZ).toBe('Africa/Tunis');
    expect(morning.toISOString()).toBe('2026-01-15T09:30:00.000Z');
    expect(afterMidnight.toISOString()).toBe('2026-06-30T23:30:00.000Z');

    const host = new Date(2026, 0, 15, 10, 30);
    if (-host.getTimezoneOffset() !== 60) {
      expect(morning.getTime()).not.toBe(host.getTime());
    }
  });

  test('a booking day is bounded by Tunis midnights', () => {
    const { start, end } = tunisDayBounds('2026-06-15');
    expect(start.toISOString()).toBe('2026-06-14T23:00:00.000Z');
    expect(end.toISOString()).toBe('2026-06-15T23:00:00.000Z');
    expect(tunisDateTime('2026-06-15', '00:00').toISOString()).toBe(start.toISOString());
  });

  test('nowInTunis follows the Africa/Tunis clock', () => {
    const now = nowInTunis();
    expect(now.utcOffset()).toBe(60);

    const parts = new Intl.DateTimeFormat('en-GB', {
      timeZone: 'Africa/Tunis',
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      hourCycle: 'h23',
    }).formatToParts(new Date());
    const part = (type) => parts.find((item) => item.type === type).value;
    expect(now.format('YYYY-MM-DD HH:mm')).toBe(
      `${part('year')}-${part('month')}-${part('day')} ${part('hour')}:${part('minute')}`,
    );
  });

  test('rejects calendar dates that do not exist in Africa/Tunis', () => {
    expect(isValidTunisDate('2026-02-28')).toBe(true);
    expect(isValidTunisDate('2026-02-31')).toBe(false);
    expect(isValidTunisDate('2026-13-01')).toBe(false);
  });
});
