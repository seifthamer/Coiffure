const { ok } = require('../utils/http');
const me = require('../services/meService');

async function availability(req, res) {
  res.json(ok({ availability: await me.readAvailability(req.user._id) }));
}

async function saveAvailability(req, res) {
  const availability = await me.saveAvailability(req.user, req.validated.body);
  res.json(ok({ availability }));
}

async function timeOff(req, res) {
  res.json(ok({ timeOff: await me.readTimeOff(req.user._id) }));
}

async function addTimeOff(req, res) {
  const row = await me.addDayOff(req.user, req.validated.body);
  res.status(201).json(ok({ timeOff: row }));
}

async function deleteTimeOff(req, res) {
  await me.removeTimeOff(req.user, req.validated.params.id);
  res.json(ok({ deleted: true }));
}

async function bookings(req, res) {
  res.json(ok({ bookings: await me.myBookings(req.user, req.validated.query) }));
}

async function accept(req, res) {
  const booking = await me.acceptBooking(req.user, req.validated.params.id);
  res.json(ok({ booking }));
}

async function createBooking(req, res) {
  const booking = await me.walkIn(req.user, req.validated.body);
  res.status(201).json(ok({ booking }));
}

async function bookingStatus(req, res) {
  const booking = await me.changeMyBooking(
    req.user,
    req.validated.params.id,
    req.validated.body.status,
  );
  res.json(ok({ booking }));
}

async function profile(req, res) {
  const user = await me.updateProfile(req.user, req.validated.body);
  res.json(ok({ user }));
}

module.exports = {
  availability,
  saveAvailability,
  timeOff,
  addTimeOff,
  deleteTimeOff,
  bookings,
  accept,
  createBooking,
  bookingStatus,
  profile,
};
