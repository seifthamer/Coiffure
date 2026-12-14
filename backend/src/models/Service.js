const mongoose = require('mongoose');
const { SERVICE_CATEGORIES } = require('../constants/serviceCategories');

const localizedNameSchema = new mongoose.Schema(
  {
    fr: { type: String, required: true, trim: true, maxlength: 80 },
    ar: { type: String, required: true, trim: true, maxlength: 80 },
    en: { type: String, required: true, trim: true, maxlength: 80 },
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
    price: { type: Number, required: true, min: 0 },
    durationMin: { type: Number, required: true, min: 5, max: 240 },
    isActive: { type: Boolean, default: true },
  },
  { timestamps: true },
);

serviceSchema.index({ 'name.fr': 1 }, { unique: true });

module.exports = mongoose.model('Service', serviceSchema);
