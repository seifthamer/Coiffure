const crypto = require('crypto');
const jwt = require('jsonwebtoken');
const env = require('../config/env');
const RefreshToken = require('../models/RefreshToken');
const { AppError } = require('./errors');

function hashToken(token) {
  return crypto.createHash('sha256').update(token).digest('hex');
}

function signAccess(user) {
  return jwt.sign(
    { sub: String(user._id), role: user.role, type: 'access' },
    env.jwtAccessSecret,
    { expiresIn: env.accessTtl },
  );
}

function signRefresh(user) {
  const jti = crypto.randomUUID();
  const token = jwt.sign(
    { sub: String(user._id), type: 'refresh', jti },
    env.jwtRefreshSecret,
    { expiresIn: env.refreshTtl },
  );
  return { token, jti };
}

async function persistRefresh(user, token, jti) {
  const decoded = jwt.decode(token);
  await RefreshToken.create({
    userId: user._id,
    jti,
    tokenHash: hashToken(token),
    expiresAt: new Date(decoded.exp * 1000),
  });
}

function accessExpiresIn(accessToken) {
  const decoded = jwt.decode(accessToken);
  return decoded.exp - decoded.iat;
}

async function issueTokenPair(user) {
  const accessToken = signAccess(user);
  const refresh = signRefresh(user);
  await persistRefresh(user, refresh.token, refresh.jti);
  return {
    accessToken,
    refreshToken: refresh.token,
    expiresIn: accessExpiresIn(accessToken),
  };
}

function verifyAccess(token) {
  try {
    const payload = jwt.verify(token, env.jwtAccessSecret);
    if (payload.type !== 'access' || !payload.sub) {
      throw new AppError(401, 'INVALID_TOKEN', 'Invalid access token');
    }
    return payload;
  } catch (err) {
    if (err instanceof AppError) throw err;
    throw new AppError(401, 'INVALID_TOKEN', 'Invalid or expired access token');
  }
}

function verifyRefresh(token) {
  try {
    const payload = jwt.verify(token, env.jwtRefreshSecret);
    if (payload.type !== 'refresh' || !payload.sub || !payload.jti) {
      throw new AppError(401, 'INVALID_TOKEN', 'Invalid refresh token');
    }
    return payload;
  } catch (err) {
    if (err instanceof AppError) throw err;
    throw new AppError(401, 'INVALID_TOKEN', 'Invalid or expired refresh token');
  }
}

module.exports = {
  hashToken,
  signAccess,
  signRefresh,
  persistRefresh,
  accessExpiresIn,
  issueTokenPair,
  verifyAccess,
  verifyRefresh,
};
