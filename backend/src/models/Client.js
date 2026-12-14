const mongoose = require('mongoose');

const clientSchema = new mongoose.Schema(
  {
    fullName: { type: String, required: true, trim: true, maxlength: 80 },
    phone: { type: String, required: true, unique: true, trim: true, maxlength: 20 },
    profession: { type: String, trim: true, maxlength: 80, default: '' },
  },
  { timestamps: true },
);

module.exports = mongoose.model('Client', clientSchema);
