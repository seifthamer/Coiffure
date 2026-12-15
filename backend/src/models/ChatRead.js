const mongoose = require('mongoose');

// When a user last opened a booking's conversation. Messages after it are unread.
const chatReadSchema = new mongoose.Schema(
  {
    bookingId: { type: mongoose.Schema.Types.ObjectId, ref: 'Booking', required: true },
    userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    lastReadAt: { type: Date, required: true },
  },
  { timestamps: true },
);

chatReadSchema.index({ userId: 1, bookingId: 1 }, { unique: true });

module.exports = mongoose.model('ChatRead', chatReadSchema);
