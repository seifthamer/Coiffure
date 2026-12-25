const express = require('express');
const admin = require('../controllers/adminController');
const { requireAuth } = require('../middleware/auth');
const { requireRole } = require('../middleware/requireRole');
const { validate } = require('../middleware/validate');
const { asyncHandler } = require('../utils/asyncHandler');
const schemas = require('../validators/staff');
const { servicePhotoUpload } = require('../middleware/servicePhoto');

const router = express.Router();

router.use(requireAuth, requireRole('admin'));
router.get('/employees', validate(schemas.employeeList), asyncHandler(admin.employees));
router.post('/employees', validate(schemas.employeeCreate), asyncHandler(admin.createEmployee));
router.get('/employees/:id', validate(schemas.idParams), asyncHandler(admin.employee));
router.patch('/employees/:id', validate(schemas.employeePatch), asyncHandler(admin.updateEmployee));
router.delete('/employees/:id', validate(schemas.idParams), asyncHandler(admin.removeEmployee));
router.get('/clients', asyncHandler(admin.clients));
router.post('/clients', validate(schemas.clientCreate), asyncHandler(admin.createClient));
router.patch('/clients/:id', validate(schemas.clientUpdate), asyncHandler(admin.updateClient));
router.delete('/clients/:id', validate(schemas.idParams), asyncHandler(admin.removeClient));
router.get('/locations', asyncHandler(admin.locations));
router.get('/locations/:id', validate(schemas.idParams), asyncHandler(admin.location));
router.put('/locations/:id', validate(schemas.locationBody), asyncHandler(admin.updateLocation));
router.get('/services', asyncHandler(admin.services));
router.post('/services', validate(schemas.serviceWrite), asyncHandler(admin.createService));
router.put('/services/:id', validate(schemas.serviceUpdate), asyncHandler(admin.updateService));
router.post(
  '/services/:id/photo',
  servicePhotoUpload,
  validate(schemas.idParams),
  asyncHandler(admin.uploadServicePhoto),
);
router.delete('/services/:id', validate(schemas.idParams), asyncHandler(admin.deleteService));
router.delete('/categories/:category', validate(schemas.categoryParams), asyncHandler(admin.deleteCategory));
router.get('/bookings', validate(schemas.bookingWindow), asyncHandler(admin.bookings));
router.post('/bookings', validate(schemas.adminBookingCreate), asyncHandler(admin.createBooking));
router.patch('/bookings/:id', validate(schemas.adminBookingPatch), asyncHandler(admin.updateBooking));
router.get('/stats', validate(schemas.statsQuery), asyncHandler(admin.stats));
router.get('/wallet', validate(schemas.walletQuery), asyncHandler(admin.wallet));

module.exports = router;
