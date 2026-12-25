const mongoose = require('mongoose');
const { SERVICE_CATEGORIES, SERVICE_SECTIONS } = require('../constants/serviceCategories');

const localizedNameSchema = new mongoose.Schema(
  {
    fr: { type: String, required: true, trim: true, maxlength: 80 },
    ar: { type: String, required: true, trim: true, maxlength: 80 },
    en: { type: String, required: true, trim: true, maxlength: 80 },
  },
  { _id: false },
);

const localizedTextSchema = new mongoose.Schema(
  {
    fr: { type: String, trim: true, maxlength: 180, default: '' },
    ar: { type: String, trim: true, maxlength: 180, default: '' },
    en: { type: String, trim: true, maxlength: 180, default: '' },
  },
  { _id: false },
);

const serviceSchema = new mongoose.Schema(
  {
    name: { type: localizedNameSchema, required: true },
    category: {
      type: String,
      enum: SERVICE_CATEGORIES,
      required: true,
    },
    description: { type: localizedTextSchema, default: () => ({}) },
    section: {
      type: String,
      enum: SERVICE_SECTIONS,
      default: '',
    },
    sortOrder: { type: Number, default: 0, min: 0, max: 999 },
    price: { type: Number, required: true, min: 0 },
    priceFrom: { type: Boolean, default: false },
    unit: { type: String, enum: ['', 'piece'], default: '' },
    image: { type: String, trim: true, maxlength: 80, default: '' },
    durationMin: { type: Number, required: true, min: 5, max: 240 },
    isActive: { type: Boolean, default: true },
  },
  { timestamps: true },
);

serviceSchema.index({ 'name.fr': 1 }, { unique: true });

module.exports = mongoose.model('Service', serviceSchema);
