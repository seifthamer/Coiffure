const User = require('../models/User');
const { AppError } = require('../utils/errors');
const { verifyAccess } = require('../utils/tokens');

async function requireAuth(req, res, next) {
  try {
    const header = req.headers.authorization || '';
    const space = header.indexOf(' ');
    const scheme = space === -1 ? '' : header.slice(0, space);
    const token = space === -1 ? '' : header.slice(space + 1).trim();
    if (scheme !== 'Bearer' || !token) {
      throw new AppError(401, 'UNAUTHORIZED', 'Missing access token');
    }

    const payload = verifyAccess(token);
    const user = await User.findById(payload.sub);
    if (!user) {
      throw new AppError(401, 'UNAUTHORIZED', 'Account not found');
    }
    if (user.status === 'pending') {
      throw new AppError(403, 'ACCOUNT_PENDING', 'Account is waiting for admin approval');
    }
    if (user.status === 'disabled') {
      throw new AppError(403, 'ACCOUNT_DISABLED', 'Account is disabled');
    }
    if (user.status !== 'active') {
      throw new AppError(403, 'FORBIDDEN', 'Account is not active');
    }
    if (user.role !== payload.role) {
      throw new AppError(401, 'UNAUTHORIZED', 'Access token is out of date');
    }

    req.user = user;
    next();
  } catch (err) {
    next(err);
  }
}

module.exports = { requireAuth };
