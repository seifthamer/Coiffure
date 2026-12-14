const express = require('express');
const me = require('../controllers/meController');
const { requireAuth } = require('../middleware/auth');
const { requireRole } = require('../middleware/requireRole');
const { validate } = require('../middleware/validate');
const { asyncHandler } = require('../utils/asyncHandler');
const schemas = require('../validators/staff');

const router = express.Router();

router.use(requireAuth, requireRole('employee', 'admin'));
router.get('/availability', asyncHandler(me.availability));
router.put('/availability', validate(schemas.availabilityBody), asyncHandler(me.saveAvailability));
router.get('/time-off', asyncHandler(me.timeOff));
router.post('/time-off', validate(schemas.timeOffBody), asyncHandler(me.addTimeOff));
router.delete('/time-off/:id', validate(schemas.idParams), asyncHandler(me.deleteTimeOff));
router.get('/bookings', validate(schemas.bookingWindow), asyncHandler(me.bookings));
router.post('/bookings', validate(schemas.walkInBody), asyncHandler(me.createBooking));
router.post('/bookings/:id/accept', validate(schemas.idParams), asyncHandler(me.accept));
router.patch('/bookings/:id/status', validate(schemas.statusBody), asyncHandler(me.bookingStatus));
router.patch('/profile', validate(schemas.profileBody), asyncHandler(me.profile));

module.exports = router;
