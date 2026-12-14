const rateLimit = require('express-rate-limit');
const { fail } = require('../utils/http');

function buildLimiter(limit) {
  return rateLimit({
    windowMs: 15 * 60 * 1000,
    limit,
    standardHeaders: true,
    legacyHeaders: false,
    handler(req, res) {
      res.status(429).json(fail('RATE_LIMITED', 'Too many requests. Try again later.'));
    },
  });
}

const globalLimiter = buildLimiter(100);
const authLimiter = buildLimiter(10);
const publicBookingLimiter = buildLimiter(10);

module.exports = { globalLimiter, authLimiter, publicBookingLimiter };
