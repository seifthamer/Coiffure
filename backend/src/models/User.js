const mongoose = require('mongoose');

const userSchema = new mongoose.Schema(
  {
    fullName: { type: String, required: true, trim: true, maxlength: 80 },
    email: {
      type: String,
      required: true,
      unique: true,
      lowercase: true,
      trim: true,
      maxlength: 120,
    },
    phone: { type: String, trim: true, maxlength: 20, default: '' },
    address: { type: String, trim: true, maxlength: 200, default: '' },
    mapLink: { type: String, trim: true, maxlength: 500, default: '' },
    passwordHash: { type: String, select: false, default: null },
    role: { type: String, enum: ['admin', 'employee', 'client'], required: true },
    authProvider: {
      type: String,
      enum: ['password', 'google', 'apple', 'phone'],
      default: 'password',
    },
    providerSubject: { type: String, default: null },
    status: {
      type: String,
      enum: ['pending', 'active', 'disabled'],
      default: 'pending',
    },
    locationIds: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Location' }],
    avatarUrl: { type: String, default: null },
  },
  { timestamps: true },
);

userSchema.index(
  { authProvider: 1, providerSubject: 1 },
  {
    unique: true,
    partialFilterExpression: { providerSubject: { $type: 'string' } },
  },
);

module.exports = mongoose.model('User', userSchema);
