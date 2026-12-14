const mongoose = require('mongoose');
const { HHMM, ISO_DATE } = require('../utils/time');

const rangeSchema = new mongoose.Schema(
  {
    start: { type: String, required: true, match: HHMM },
    end: { type: String, required: true, match: HHMM },
  },
  { _id: false },
);

const timeOffSchema = new mongoose.Schema(
  {
    employeeId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    locationId: { type: mongoose.Schema.Types.ObjectId, ref: 'Location', default: null },
    date: { type: String, required: true, match: ISO_DATE },
    type: { type: String, enum: ['off', 'custom'], required: true },
    ranges: { type: [rangeSchema], default: undefined },
    note: { type: String, trim: true, maxlength: 200, default: '' },
  },
  { timestamps: true },
);

timeOffSchema.pre('validate', function checkRanges(next) {
  if (this.type === 'off') {
    this.ranges = [];
    next();
    return;
  }
  if (!this.ranges || this.ranges.length === 0) {
    next(new Error('custom time off needs at least one range'));
    return;
  }
  next();
});

timeOffSchema.index({ employeeId: 1, date: 1 });

module.exports = mongoose.model('TimeOff', timeOffSchema);
