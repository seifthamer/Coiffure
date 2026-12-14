const mongoose = require('mongoose');
const { HHMM } = require('../utils/time');

const rangeSchema = new mongoose.Schema(
  {
    start: { type: String, required: true, match: HHMM },
    end: { type: String, required: true, match: HHMM },
  },
  { _id: false },
);

rangeSchema.pre('validate', function rejectInvertedRange(next) {
  if (this.start >= this.end) {
    next(new Error('range start must be before end'));
    return;
  }
  next();
});

const availabilitySchema = new mongoose.Schema(
  {
    employeeId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    locationId: { type: mongoose.Schema.Types.ObjectId, ref: 'Location', required: true },
    weekday: { type: Number, required: true, min: 0, max: 6 },
    ranges: { type: [rangeSchema], default: [] },
    slotStepMin: { type: Number, default: 15, min: 5, max: 60 },
  },
  { timestamps: true },
);

availabilitySchema.index({ employeeId: 1, locationId: 1, weekday: 1 }, { unique: true });

module.exports = mongoose.model('Availability', availabilitySchema);
