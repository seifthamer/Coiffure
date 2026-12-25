const express = require('express');
const multer = require('multer');
const chat = require('../controllers/chatController');
const { requireAuth } = require('../middleware/auth');
const { requireRole } = require('../middleware/requireRole');
const { chatLimiter } = require('../middleware/rateLimit');
const { validate } = require('../middleware/validate');
const { asyncHandler } = require('../utils/asyncHandler');
const { mediaUpload } = require('../middleware/chatUpload');
const schemas = require('../validators/chat');
const { MAX_FILE_BYTES } = require('../services/chatFiles');
const { AppError } = require('../utils/errors');

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: MAX_FILE_BYTES, files: 1, fields: 5 },
});

/** One file in the `file` field, with multer's errors turned into API errors. */
function singleFile(req, res, next) {
  upload.single('file')(req, res, (err) => {
    if (!err) {
      next();
      return;
    }
    if (err instanceof multer.MulterError && err.code === 'LIMIT_FILE_SIZE') {
      next(new AppError(413, 'FILE_TOO_LARGE', 'The file is larger than 10 MB'));
      return;
    }
    if (err instanceof multer.MulterError) {
      next(new AppError(400, 'INVALID_UPLOAD', err.message));
      return;
    }
    next(err);
  });
}

const router = express.Router();

router.use(chatLimiter, requireAuth, requireRole('client', 'employee', 'admin'));
router.post('/devices', validate(schemas.deviceBody), asyncHandler(chat.registerDevice));
router.delete('/devices', validate(schemas.deviceRemoveBody), asyncHandler(chat.unregisterDevice));
router.get('/conversations', asyncHandler(chat.conversations));
router.get('/bookings/:id/messages', validate(schemas.listMessages), asyncHandler(chat.messages));
router.post('/bookings/:id/messages', validate(schemas.sendMessage), asyncHandler(chat.send));
router.post(
  '/bookings/:id/attachments',
  singleFile,
  validate(schemas.sendAttachment),
  asyncHandler(chat.sendAttachment),
);
router.get('/files/:fileId', validate(schemas.fileParams), asyncHandler(chat.download));
router.post('/bookings/:id/messages/media', mediaUpload, asyncHandler(chat.sendMedia));
router.get('/bookings/:id/messages/:messageId/file', asyncHandler(chat.media));
router.post('/bookings/:id/read', validate(schemas.bookingParams), asyncHandler(chat.read));

module.exports = router;
