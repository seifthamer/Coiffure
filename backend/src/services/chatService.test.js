const { canAccess } = require('./chatService');

const client = { _id: 'c1', role: 'client', phone: '+21612345678' };
const employee = { _id: 'e1', role: 'employee' };
const admin = { _id: 'a1', role: 'admin' };

describe('chat access', () => {
  const booking = {
    employeeId: 'e1',
    clientUserId: 'c1',
    source: 'app',
    client: { phone: '+21612345678' },
  };

  test('the booked client, the assigned employee and admins can chat', () => {
    expect(canAccess(client, booking)).toBe(true);
    expect(canAccess(employee, booking)).toBe(true);
    expect(canAccess(admin, booking)).toBe(true);
  });

  test('other clients and employees cannot', () => {
    expect(canAccess({ ...client, _id: 'c2' }, booking)).toBe(false);
    expect(canAccess({ ...employee, _id: 'e2' }, booking)).toBe(false);
  });

  test('older bookings without clientUserId match on the phone number', () => {
    const legacy = { ...booking, clientUserId: null };
    expect(canAccess(client, legacy)).toBe(true);
    expect(canAccess({ ...client, phone: '+21600000000' }, legacy)).toBe(false);
    expect(canAccess({ ...client, phone: '' }, { ...legacy, client: { phone: '' } })).toBe(false);
    expect(canAccess(client, { ...legacy, source: 'walk_in' })).toBe(false);
  });
});
