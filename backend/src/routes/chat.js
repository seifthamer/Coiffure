const express = require('express');
const chat = require('../controllers/chatController');
const { requireAuth } = require('../middleware/auth');
const { requireRole } = require('../middleware/requireRole');
const { chatLimiter } = require('../middleware/rateLimit');
const { validate } = require('../middleware/validate');
const { asyncHandler } = require('../utils/asyncHandler');
const schemas = require('../validators/chat');

const router = express.Router();

router.use(chatLimiter, requireAuth, requireRole('client', 'employee', 'admin'));
router.post('/devices', validate(schemas.deviceBody), asyncHandler(chat.registerDevice));
router.delete('/devices', validate(schemas.deviceRemoveBody), asyncHandler(chat.unregisterDevice));
router.get('/conversations', asyncHandler(chat.conversations));
router.get('/bookings/:id/messages', validate(schemas.listMessages), asyncHandler(chat.messages));
router.post('/bookings/:id/messages', validate(schemas.sendMessage), asyncHandler(chat.send));
router.post('/bookings/:id/read', validate(schemas.bookingParams), asyncHandler(chat.read));

module.exports = router;
