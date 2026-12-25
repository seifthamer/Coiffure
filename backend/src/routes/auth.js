const express = require('express');
const auth = require('../controllers/authController');
const { requireAuth } = require('../middleware/auth');
const { avatarUpload } = require('../middleware/avatarUpload');
const { authLimiter } = require('../middleware/rateLimit');
const { validate } = require('../middleware/validate');
const { asyncHandler } = require('../utils/asyncHandler');

const router = express.Router();

router.post('/register', authLimiter, validate(auth.registerSchema), asyncHandler(auth.register));
router.post('/client', authLimiter, validate(auth.clientSchema), asyncHandler(auth.registerClient));
router.post('/login', authLimiter, validate(auth.loginSchema), asyncHandler(auth.login));
router.get('/google/config', auth.googleConfig);
router.post('/google', authLimiter, validate(auth.googleSchema), asyncHandler(auth.google));
router.post('/apple', authLimiter, validate(auth.appleSchema), asyncHandler(auth.apple));
router.post('/refresh', validate(auth.refreshSchema), asyncHandler(auth.refresh));
router.post('/logout', validate(auth.refreshSchema), asyncHandler(auth.logout));
router.get('/me', requireAuth, auth.me);
router.post('/avatar', requireAuth, avatarUpload, asyncHandler(auth.uploadAvatar));

module.exports = router;
