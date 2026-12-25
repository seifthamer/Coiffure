const bcrypt = require('bcryptjs');
const { z } = require('zod');
const env = require('../config/env');
const Location = require('../models/Location');
const User = require('../models/User');
const RefreshToken = require('../models/RefreshToken');
const { withBody } = require('../middleware/validate');
const { AppError } = require('../utils/errors');
const { ok } = require('../utils/http');
const { isMapLink } = require('../utils/maps');
const { phoneSchema } = require('../utils/phone');
const { stripControls } = require('../utils/text');
const social = require('../services/socialAuth');
const { commitAvatar, removeStoredAvatar } = require('../middleware/avatarUpload');
const {
  accessExpiresIn,
  hashToken,
  issueTokenPair,
  persistRefresh,
  signAccess,
  signRefresh,
  verifyRefresh,
} = require('../utils/tokens');

const BCRYPT_COST = 12;

const objectId = z.string().regex(/^[a-f\d]{24}$/i, 'Invalid id');

const nameSchema = z.string().trim().max(80).transform(stripControls).pipe(z.string().min(2).max(80));

const registerSchema = withBody(
  z
    .object({
      fullName: nameSchema,
      email: z.string().trim().email().max(120).transform((value) => value.toLowerCase()),
      phone: phoneSchema,
      password: z.string().min(8).max(72),
      address: z.string().trim().min(4).max(200),
      mapLink: z.string().trim().max(500).refine(isMapLink, 'Use a Google Maps or Apple Maps link'),
      locationIds: z
        .array(objectId)
        .max(4)
        .optional()
        .default([])
        .refine((ids) => new Set(ids.map((id) => id.toLowerCase())).size === ids.length, {
          message: 'Duplicate location',
        }),
    })
    .strict(),
);

const loginSchema = withBody(
  z
    .object({
      email: z.string().trim().email().max(120).transform((value) => value.toLowerCase()),
      password: z.string().min(8).max(72),
    })
    .strict(),
);

const refreshSchema = withBody(
  z
    .object({
      refreshToken: z.string().min(20).max(2000),
    })
    .strict(),
);

const googleSchema = withBody(
  z.object({ idToken: z.string().min(20).max(8000) }).strict(),
);

const clientSchema = withBody(
  z
    .object({
      fullName: nameSchema,
      email: z.string().trim().email().max(120).transform((value) => value.toLowerCase()),
      phone: phoneSchema,
      password: z.string().min(8).max(72),
    })
    .strict(),
);

const appleSchema = withBody(
  z
    .object({
      identityToken: z.string().min(20).max(8000),
      fullName: z.string().trim().max(80).optional(),
    })
    .strict(),
);

function toPublicUser(user) {
  return {
    id: String(user._id),
    fullName: user.fullName,
    email: user.email,
    phone: user.phone || '',
    address: user.address || '',
    mapLink: user.mapLink || '',
    role: user.role,
    status: user.status,
    locationIds: (user.locationIds || []).map(String),
    avatarUrl: user.avatarUrl || null,
    createdAt: user.createdAt,
  };
}

async function uploadAvatar(req, res) {
  if (!req.file) throw new AppError(400, 'VALIDATION_ERROR', 'Photo required');
  const image = commitAvatar(req.file);
  try {
    const previous = req.user.avatarUrl;
    req.user.avatarUrl = image;
    await req.user.save();
    if (previous && previous !== image) removeStoredAvatar(previous);
    res.json(ok({ user: toPublicUser(req.user) }));
  } catch (error) {
    removeStoredAvatar(image);
    throw error;
  }
}

function assertCanSignIn(user) {
  if (user.status === 'pending') {
    throw new AppError(403, 'ACCOUNT_PENDING', 'Account is waiting for admin approval');
  }
  if (user.status === 'disabled') {
    throw new AppError(403, 'ACCOUNT_DISABLED', 'Account is disabled');
  }
  if (user.status !== 'active') {
    throw new AppError(403, 'FORBIDDEN', 'Account is not active');
  }
}

async function register(req, res) {
  const { fullName, email, phone, password, address, mapLink, locationIds = [] } = req.validated.body;
  if (email === env.adminEmail) {
    throw new AppError(403, 'FORBIDDEN', 'This email cannot be registered');
  }

  if (locationIds.length > 0) {
    const locations = await Location.find({ _id: { $in: locationIds }, isActive: true });
    if (locations.length !== locationIds.length) {
      throw new AppError(400, 'INVALID_LOCATION', 'One or more locations are invalid');
    }
  }

  const passwordHash = await bcrypt.hash(password, BCRYPT_COST);
  try {
    const user = await User.create({
      fullName,
      email,
      phone,
      address,
      mapLink,
      passwordHash,
      role: 'employee',
      status: 'pending',
      locationIds,
    });
    res.status(201).json(ok({ user: toPublicUser(user) }));
  } catch (err) {
    if (err && err.code === 11000) {
      throw new AppError(409, 'EMAIL_TAKEN', 'An account with this email already exists');
    }
    throw err;
  }
}

async function registerClient(req, res) {
  const { fullName, email, phone, password } = req.validated.body;
  if (email === env.adminEmail) {
    throw new AppError(403, 'FORBIDDEN', 'This email cannot be registered');
  }

  const passwordHash = await bcrypt.hash(password, BCRYPT_COST);
  let user = await User.findOne({ email }).select('+passwordHash');
  if (user && user.role !== 'client') {
    throw new AppError(409, 'EMAIL_TAKEN', 'An account with this email already exists');
  }
  if (user) {
    if (user.status === 'disabled') {
      throw new AppError(403, 'ACCOUNT_DISABLED', 'Account is disabled');
    }
    const passwordOk = user.passwordHash
      ? await bcrypt.compare(password, user.passwordHash)
      : false;
    if (!passwordOk) {
      throw new AppError(409, 'EMAIL_TAKEN', 'An account with this email already exists');
    }
    const phoneOwner = await User.findOne({ phone, _id: { $ne: user._id } }).select('_id');
    if (phoneOwner) {
      throw new AppError(409, 'PHONE_TAKEN', 'This phone belongs to another account');
    }
    user.fullName = fullName;
    user.phone = phone;
    user.status = 'active';
    await user.save();
  } else {
    const phoneOwner = await User.findOne({ phone }).select('_id');
    if (phoneOwner) {
      throw new AppError(409, 'PHONE_TAKEN', 'This phone belongs to another account');
    }
    try {
      user = await User.create({
        fullName,
        email,
        phone,
        passwordHash,
        role: 'client',
        status: 'active',
        authProvider: 'password',
        locationIds: [],
      });
    } catch (err) {
      if (err && err.code === 11000) {
        throw new AppError(409, 'EMAIL_TAKEN', 'An account with this email already exists');
      }
      throw err;
    }
  }

  const tokens = await issueTokenPair(user);
  res.json(ok({ user: toPublicUser(user), ...tokens }));
}

async function login(req, res) {
  const { email, password } = req.validated.body;
  const user = await User.findOne({ email }).select('+passwordHash');
  const passwordOk = user && user.passwordHash
    ? await bcrypt.compare(password, user.passwordHash)
    : false;
  if (!user || !passwordOk) {
    throw new AppError(401, 'INVALID_CREDENTIALS', 'Email or password is incorrect');
  }
  assertCanSignIn(user);
  const tokens = await issueTokenPair(user);
  res.json(ok({ user: toPublicUser(user), ...tokens }));
}

function googleConfig(req, res) {
  res.json(ok({ clientId: env.googleClientId || '' }));
}

async function google(req, res) {
  const user = await social.verifyGoogle(req.validated.body.idToken);
  assertCanSignIn(user);
  const tokens = await issueTokenPair(user);
  res.json(ok({ user: toPublicUser(user), ...tokens }));
}

async function apple(req, res) {
  const user = await social.verifyApple(
    req.validated.body.identityToken,
    req.validated.body.fullName,
  );
  assertCanSignIn(user);
  const tokens = await issueTokenPair(user);
  res.json(ok({ user: toPublicUser(user), ...tokens }));
}

async function refresh(req, res) {
  const { refreshToken } = req.validated.body;
  const payload = verifyRefresh(refreshToken);
  const stored = await RefreshToken.findOne({ tokenHash: hashToken(refreshToken) });

  if (!stored || stored.jti !== payload.jti || String(stored.userId) !== payload.sub) {
    throw new AppError(401, 'INVALID_TOKEN', 'Refresh token is not recognized');
  }

  // A token that was already rotated is a replay. Kill the rest of the session family.
  if (stored.revokedAt) {
    await RefreshToken.updateMany(
      { userId: stored.userId, revokedAt: null },
      { revokedAt: new Date() },
    );
    throw new AppError(401, 'REFRESH_REUSED', 'Refresh token reuse detected. Sign in again.');
  }

  const user = await User.findById(stored.userId);
  if (!user) {
    throw new AppError(401, 'UNAUTHORIZED', 'Account not found');
  }
  assertCanSignIn(user);

  const accessToken = signAccess(user);
  const next = signRefresh(user);
  const claimed = await RefreshToken.findOneAndUpdate(
    { _id: stored._id, revokedAt: null },
    { revokedAt: new Date(), replacedBy: next.jti },
  );
  if (!claimed) {
    throw new AppError(401, 'INVALID_TOKEN', 'Refresh token is no longer valid');
  }

  try {
    await persistRefresh(user, next.token, next.jti);
  } catch (err) {
    await RefreshToken.updateOne({ _id: stored._id }, { revokedAt: null, replacedBy: null });
    throw err;
  }
  res.json(ok({
    user: toPublicUser(user),
    accessToken,
    refreshToken: next.token,
    expiresIn: accessExpiresIn(accessToken),
  }));
}

async function logout(req, res) {
  const { refreshToken } = req.validated.body;
  try {
    const payload = verifyRefresh(refreshToken);
    const stored = await RefreshToken.findOne({ tokenHash: hashToken(refreshToken) });
    if (stored && !stored.revokedAt && stored.jti === payload.jti) {
      stored.revokedAt = new Date();
      await stored.save();
    }
  } catch (err) {
    if (!(err instanceof AppError)) throw err;
  }
  res.json(ok({ loggedOut: true }));
}

function me(req, res) {
  res.json(ok({ user: toPublicUser(req.user) }));
}

module.exports = {
  registerSchema,
  clientSchema,
  loginSchema,
  refreshSchema,
  googleSchema,
  appleSchema,
  register,
  registerClient,
  login,
  googleConfig,
  google,
  apple,
  refresh,
  logout,
  me,
  uploadAvatar,
};
