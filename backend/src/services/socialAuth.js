const { OAuth2Client } = require('google-auth-library');
const appleSignin = require('apple-signin-auth');
const env = require('../config/env');
const User = require('../models/User');
const { AppError } = require('../utils/errors');
const { stripControls } = require('../utils/text');

function cleanName(value, fallback) {
  const text = stripControls(String(value || '')).replace(/\s+/g, ' ').trim();
  if (text.length < 2) return fallback;
  return text.slice(0, 80);
}

async function accountFor(provider, subject, profile) {
  let user = await User.findOne({ authProvider: provider, providerSubject: subject });
  if (!user && profile.email) {
    user = await User.findOne({ email: profile.email });
  }
  if (user && user.role !== 'client') {
    throw new AppError(409, 'EMAIL_TAKEN', 'This email belongs to a staff account');
  }
  if (user && user.providerSubject && user.providerSubject !== subject) {
    throw new AppError(409, 'EMAIL_TAKEN', 'This email is already linked to another sign-in');
  }
  if (user) {
    user.authProvider = provider;
    user.providerSubject = subject;
    if (profile.fullName && user.fullName.length < 2) user.fullName = profile.fullName;
    if (profile.avatarUrl && !user.avatarUrl) user.avatarUrl = profile.avatarUrl;
    if (user.status === 'pending') user.status = 'active';
    await user.save();
    return user;
  }
  if (!profile.email) {
    throw new AppError(400, 'EMAIL_REQUIRED', 'The sign-in did not include an email address');
  }
  try {
    return await User.create({
      fullName: profile.fullName,
      email: profile.email,
      phone: '',
      role: 'client',
      status: 'active',
      authProvider: provider,
      providerSubject: subject,
      avatarUrl: profile.avatarUrl || null,
      locationIds: [],
    });
  } catch (err) {
    if (err && err.code === 11000) {
      throw new AppError(409, 'EMAIL_TAKEN', 'An account with this email already exists');
    }
    throw err;
  }
}

async function verifyGoogle(idToken) {
  if (!env.googleClientId) {
    throw new AppError(503, 'SOCIAL_UNAVAILABLE', 'Google sign-in is not configured');
  }
  const client = new OAuth2Client(env.googleClientId);
  let payload;
  try {
    const ticket = await client.verifyIdToken({
      idToken,
      audience: env.googleClientId,
    });
    payload = ticket.getPayload();
  } catch (_) {
    throw new AppError(401, 'INVALID_CREDENTIALS', 'Google sign-in could not be verified');
  }
  if (!payload || !payload.sub || payload.email_verified === false) {
    throw new AppError(401, 'INVALID_CREDENTIALS', 'Google sign-in could not be verified');
  }
  return accountFor('google', payload.sub, {
    email: String(payload.email || '').toLowerCase(),
    fullName: cleanName(payload.name, 'Client'),
    avatarUrl: payload.picture || null,
  });
}

async function verifyApple(identityToken, fullName) {
  if (!env.appleClientId) {
    throw new AppError(503, 'SOCIAL_UNAVAILABLE', 'Apple sign-in is not configured');
  }
  let payload;
  try {
    payload = await appleSignin.verifyIdToken(identityToken, {
      audience: env.appleClientId,
      ignoreExpiration: false,
    });
  } catch (_) {
    throw new AppError(401, 'INVALID_CREDENTIALS', 'Apple sign-in could not be verified');
  }
  if (!payload || !payload.sub) {
    throw new AppError(401, 'INVALID_CREDENTIALS', 'Apple sign-in could not be verified');
  }
  return accountFor('apple', payload.sub, {
    email: String(payload.email || '').toLowerCase(),
    fullName: cleanName(fullName, 'Client'),
  });
}

module.exports = { verifyGoogle, verifyApple };
