const mongoose = require('mongoose');

const attachmentSchema = new mongoose.Schema(
  {
    // GridFS file id in the `chatFiles` bucket.
    fileId: { type: mongoose.Schema.Types.ObjectId, required: true },
    name: { type: String, trim: true, maxlength: 200, required: true },
    mimeType: { type: String, trim: true, maxlength: 120, required: true },
    size: { type: Number, min: 0, required: true },
    // Voice notes only.
    durationMs: { type: Number, min: 0, default: null },
  },
  { _id: false },
);

const messageSchema = new mongoose.Schema(
  {
    bookingId: { type: mongoose.Schema.Types.ObjectId, ref: 'Booking', required: true },
    senderId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    senderRole: { type: String, enum: ['client', 'employee', 'admin'], required: true },
    senderName: { type: String, trim: true, maxlength: 80, default: '' },
    kind: { type: String, enum: ['text', 'audio', 'file', 'image', 'voice'], default: 'text' },
    // Required for text messages; an optional caption for files.
    text: {
      type: String,
      trim: true,
      maxlength: 1000,
      default: '',
      validate: {
        validator(value) {
          return this.kind !== 'text' || Boolean(value && value.length);
        },
        message: 'A text message cannot be empty',
      },
    },
    attachment: { type: attachmentSchema, default: null },
    mediaName: { type: String, trim: true, maxlength: 80, default: '' },
    mediaMime: { type: String, trim: true, maxlength: 80, default: '' },
    durationMs: { type: Number, min: 0, max: 60000, default: 0 },
  },
  { timestamps: true },
);

messageSchema.index({ bookingId: 1, createdAt: 1 });
messageSchema.index({ 'attachment.fileId': 1 }, { sparse: true });

module.exports = mongoose.model('Message', messageSchema);
