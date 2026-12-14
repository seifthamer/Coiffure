const { bookableRanges, candidateStarts, isFreeStart } = require('./slotService');

describe('barber occupancy', () => {
  const day = [{ start: '09:00', end: '13:00' }];

  test('a 45 minute visit at 09:00 blocks the chair until 09:45', () => {
    const starts = candidateStarts(day, 15, 45);
    const blocks = [{ start: 9 * 60, end: 9 * 60 + 45 }];
    const free = starts.filter((time) => isFreeStart(time, 45, blocks));

    expect(free).not.toContain('09:00');
    expect(free).not.toContain('09:15');
    expect(free).not.toContain('09:30');
    expect(free).toContain('09:45');
  });

  test('a 35 minute visit still covers the next 15 minute starts', () => {
    const starts = candidateStarts(day, 15, 35);
    const blocks = [{ start: 9 * 60, end: 9 * 60 + 35 }];
    const free = starts.filter((time) => isFreeStart(time, 35, blocks));

    expect(free).not.toContain('09:15');
    expect(free).not.toContain('09:30');
    expect(free).toContain('09:45');
  });

  test('a 60 minute visit keeps 09:45 taken and frees 10:00', () => {
    const starts = candidateStarts(day, 15, 60);
    const blocks = [{ start: 9 * 60, end: 10 * 60 }];
    const free = starts.filter((time) => isFreeStart(time, 60, blocks));

    expect(free).not.toContain('09:45');
    expect(free).toContain('10:00');
  });

  test('a configured shift is clipped to the salon and a day off clears it', () => {
    const salon = [{ start: '09:00', end: '20:00' }];
    const shift = [
      { start: '08:00', end: '13:00' },
      { start: '14:00', end: '21:00' },
    ];

    expect(bookableRanges({
      salonWindow: salon,
      configured: false,
      weeklyRanges: [],
      locationId: 'salon',
    })).toEqual(salon);

    expect(bookableRanges({
      salonWindow: salon,
      configured: true,
      weeklyRanges: shift,
      locationId: 'salon',
    })).toEqual([
      { start: '09:00', end: '13:00' },
      { start: '14:00', end: '20:00' },
    ]);

    expect(bookableRanges({
      salonWindow: salon,
      configured: true,
      weeklyRanges: shift,
      timeOffs: [{ type: 'off', locationId: null }],
      locationId: 'salon',
    })).toEqual([]);

    expect(bookableRanges({
      salonWindow: salon,
      configured: true,
      weeklyRanges: [],
      locationId: 'salon',
    })).toEqual([]);
  });

  test('another barber is a separate block list', () => {
    const takenByAli = [{ start: 9 * 60, end: 9 * 60 + 45 }];
    expect(isFreeStart('09:00', 45, takenByAli)).toBe(false);
    expect(isFreeStart('09:00', 45, [])).toBe(true);
  });
});
