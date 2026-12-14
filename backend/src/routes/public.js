const express = require('express');
const {
  cancelBooking,
  createBooking,
  listEmployees,
  listLocations,
  listServices,
  listSlots,
  lookupBooking,
} = require('../controllers/publicController');
const { requireAuth } = require('../middleware/auth');
const { requireRole } = require('../middleware/requireRole');
const { publicBookingLimiter } = require('../middleware/rateLimit');
const { validate } = require('../middleware/validate');
const { asyncHandler } = require('../utils/asyncHandler');
const {
  cancelBooking: cancelSchema,
  createBookingBody,
  locationParams,
  lookupQuery,
  slotsQuery,
} = require('../validators/publicBooking');

const router = express.Router();

router.get('/locations', asyncHandler(listLocations));
router.get('/locations/:id/employees', validate(locationParams), asyncHandler(listEmployees));
router.get('/services', asyncHandler(listServices));
router.get('/slots', validate(slotsQuery), asyncHandler(listSlots));
router.post(
  '/bookings',
  requireAuth,
  requireRole('client'),
  publicBookingLimiter,
  validate(createBookingBody),
  asyncHandler(createBooking),
);
router.get('/bookings/lookup', validate(lookupQuery), asyncHandler(lookupBooking));
router.post(
  '/bookings/:code/cancel',
  publicBookingLimiter,
  validate(cancelSchema),
  asyncHandler(cancelBooking),
);

module.exports = router;
