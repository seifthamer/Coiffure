const mongoose = require('mongoose');
const { HHMM } = require('../utils/time');

const openingHourSchema = new mongoose.Schema(
  {
    day: { type: Number, required: true, min: 0, max: 6 },
    open: { type: String, required: true, match: HHMM },
    close: { type: String, required: true, match: HHMM },
    closed: { type: Boolean, default: false },
  },
  { _id: false },
);

const locationSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, trim: true, maxlength: 120 },
    address: { type: String, required: true, trim: true, maxlength: 200 },
    city: { type: String, required: true, trim: true, maxlength: 80 },
    phone: { type: String, required: true, trim: true, maxlength: 20 },
    whatsapp: { type: String, trim: true, maxlength: 20, default: '' },
    mapLink: { type: String, trim: true, maxlength: 500, default: '' },
    facebook: { type: String, trim: true, maxlength: 120, default: '' },
    instagram: { type: String, trim: true, maxlength: 120, default: '' },
    tiktok: { type: String, trim: true, maxlength: 200, default: '' },
    openingHours: {
      type: [openingHourSchema],
      required: true,
      validate: {
        validator(hours) {
          if (!Array.isArray(hours) || hours.length !== 7) return false;
          const days = new Set(hours.map((hour) => hour.day));
          if (days.size !== 7) return false;
          return hours.every((hour) => {
            if (hour.closed) return true;
            if (hour.close === '00:00') return hour.open !== '00:00';
            return hour.open < hour.close;
          });
        },
        message: 'openingHours must include each weekday once, with open before close',
      },
    },
    isActive: { type: Boolean, default: true },
  },
  { timestamps: true },
);

locationSchema.index({ name: 1 }, { unique: true });

module.exports = mongoose.model('Location', locationSchema);
