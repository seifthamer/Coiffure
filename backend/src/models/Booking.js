const mongoose = require('mongoose');
const { HHMM, ISO_DATE } = require('../utils/time');

const localizedNameSchema = new mongoose.Schema(
  {
    fr: { type: String, required: true },
    ar: { type: String, required: true },
    en: { type: String, required: true },
  },
  { _id: false },
);

const snapshotSchema = new mongoose.Schema(
  {
    name: { type: localizedNameSchema, required: true },
    price: { type: Number, required: true, min: 0 },
    durationMin: { type: Number, required: true, min: 1 },
  },
  { _id: false },
);

const bookingSchema = new mongoose.Schema(
  {
    code: {
      type: String,
      required: true,
      unique: true,
      uppercase: true,
      trim: true,
      minlength: 6,
      maxlength: 6,
    },
    locationId: { type: mongoose.Schema.Types.ObjectId, ref: 'Location', required: true },
    employeeId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', default: null },
    clientUserId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', default: null },
    serviceIds: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Service', required: true }],
    servicesSnapshot: { type: [snapshotSchema], required: true },
    date: { type: String, required: true, match: ISO_DATE },
    startTime: { type: String, required: true, match: HHMM },
    endTime: { type: String, required: true, match: HHMM },
    startAt: { type: Date, required: true },
    endAt: { type: Date, required: true },
    totalPrice: { type: Number, required: true, min: 0 },
    totalDurationMin: { type: Number, required: true, min: 1 },
    client: {
      name: { type: String, trim: true, maxlength: 80, default: '' },
      phone: { type: String, required: true, trim: true, maxlength: 20 },
      whatsapp: { type: String, trim: true, maxlength: 20, default: '' },
      address: { type: String, trim: true, maxlength: 200, default: '' },
      mapLink: { type: String, trim: true, maxlength: 500, default: '' },
      facebook: { type: String, trim: true, maxlength: 120, default: '' },
      instagram: { type: String, trim: true, maxlength: 120, default: '' },
    },
    source: { type: String, enum: ['app', 'walk_in'], required: true },
    status: {
      type: String,
      enum: ['confirmed', 'completed', 'cancelled', 'no_show'],
      default: 'confirmed',
    },
    cancelledBy: { type: String, enum: ['client', 'employee', 'admin'] },
    note: { type: String, trim: true, maxlength: 300, default: '' },
  },
  { timestamps: true },
);

bookingSchema.index({ employeeId: 1, startAt: 1 });
bookingSchema.index({ locationId: 1, date: 1 });
bookingSchema.index({ 'client.phone': 1 });

module.exports = mongoose.model('Booking', bookingSchema);
