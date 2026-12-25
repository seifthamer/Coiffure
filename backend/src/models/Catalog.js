const mongoose = require('mongoose');
const { SERVICE_CATEGORIES } = require('../constants/serviceCategories');

const catalogSchema = new mongoose.Schema(
  {
    key: { type: String, required: true, default: 'catalog' },
    hiddenCategories: {
      type: [{ type: String, enum: SERVICE_CATEGORIES }],
      default: [],
    },
  },
  { timestamps: true },
);

catalogSchema.index({ key: 1 }, { unique: true });

module.exports = mongoose.model('Catalog', catalogSchema);
