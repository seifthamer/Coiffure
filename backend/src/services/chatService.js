const Booking = require('../models/Booking');
const ChatRead = require('../models/ChatRead');
const Location = require('../models/Location');
const Message = require('../models/Message');
const User = require('../models/User');
const { emitToUsers } = require('../realtime/io');
const { pushChatMessage } = require('./pushService');
const { AppError } = require('../utils/errors');
const files = require('./chatFiles');

const PAGE_LIMIT = 200;
const CONVERSATION_LIMIT = 100;

function canAccess(user, booking) {
  if (user.role === 'admin') return true;
  if (user.role === 'employee') {
    return Boolean(booking.employeeId) && String(booking.employeeId) === String(user._id);
  }
  if (user.role === 'client') {
    if (booking.clientUserId) return String(booking.clientUserId) === String(user._id);
    // Bookings made before clientUserId existed are matched on the phone number.
    return booking.source === 'app'
      && Boolean(user.phone)
      && booking.client?.phone === user.phone;
  }
  return false;
}

/** The bookings a user may chat on, as a MongoDB filter. Admins see every booking. */
function accessFilter(user) {
  if (user.role === 'admin') return {};
  if (user.role === 'employee') return { employeeId: user._id };
  const own = [{ clientUserId: user._id }];
  if (user.phone) {
    own.push({ clientUserId: null, source: 'app', 'client.phone': user.phone });
  }
  return { $or: own };
}

async function loadBookingFor(user, bookingId) {
  const booking = await Booking.findById(bookingId);
  if (!booking || !canAccess(user, booking)) {
    throw new AppError(404, 'NOT_FOUND', 'Booking not found');
  }
  return booking;
}

/** Everyone who should receive a booking's messages live. */
async function participantIds(booking) {
  const ids = [booking.employeeId, booking.clientUserId];
  if (!booking.clientUserId && booking.source === 'app' && booking.client?.phone) {
    const clients = await User.find({
      role: 'client',
      status: 'active',
      phone: booking.client.phone,
    }).select('_id');
    ids.push(...clients.map((client) => client._id));
  }
  return ids.filter(Boolean).map(String);
}

function presentMessage(message) {
  return {
    id: String(message._id),
    bookingId: String(message.bookingId),
    senderId: String(message.senderId),
    senderRole: message.senderRole,
    senderName: message.senderName || '',
    kind: message.kind || 'text',
    text: message.text || '',
    attachment: message.attachment
      ? {
        id: String(message.attachment.fileId),
        name: message.attachment.name,
        mimeType: message.attachment.mimeType,
        size: message.attachment.size,
        durationMs: message.attachment.durationMs ?? null,
      }
      : null,
    createdAt: message.createdAt.toISOString(),
  };
}

async function listMessages(user, bookingId, after) {
  await loadBookingFor(user, bookingId);
  const query = { bookingId };
  if (after) query.createdAt = { $gt: after };
  const rows = await Message.find(query).sort({ createdAt: 1 }).limit(PAGE_LIMIT);
  return rows.map(presentMessage);
}

async function markRead(user, bookingId) {
  await loadBookingFor(user, bookingId);
  const lastReadAt = new Date();
  await ChatRead.updateOne(
    { userId: user._id, bookingId },
    { $set: { lastReadAt } },
    { upsert: true },
  );
  emitToUsers([user._id], 'chat:read', { bookingId: String(bookingId) });
  return lastReadAt;
}

/** Stores a message and hands it to everyone on the booking, live and by push. */
async function deliver(user, booking, fields) {
  const message = await Message.create({
    bookingId: booking._id,
    senderId: user._id,
    senderRole: user.role,
    senderName: user.fullName,
    ...fields,
  });
  // The sender has obviously read everything up to their own message.
  await ChatRead.updateOne(
    { userId: user._id, bookingId: booking._id },
    { $set: { lastReadAt: message.createdAt } },
    { upsert: true },
  );
  const payload = presentMessage(message);
  const recipients = await participantIds(booking);
  emitToUsers([...recipients, user._id], 'chat:message', {
    message: payload,
    booking: {
      id: String(booking._id),
      code: booking.code,
      clientName: booking.client?.name || '',
    },
  });
  const others = recipients.filter((id) => id !== String(user._id));
  pushChatMessage(others, payload);
  return payload;
}

async function sendMessage(user, bookingId, text) {
  const booking = await loadBookingFor(user, bookingId);
  return deliver(user, booking, { kind: 'text', text });
}

/**
 * Sends a voice note (kind `audio`) or a document (kind `file`).
 * `upload` is multer's in-memory file.
 */
async function sendAttachment(user, bookingId, { kind, upload, text, durationMs }) {
  const booking = await loadBookingFor(user, bookingId);
  if (!upload || !upload.buffer || !upload.size) {
    throw new AppError(400, 'FILE_REQUIRED', 'A file is required');
  }
  const name = files.cleanName(upload.originalname);
  const mimeType = files.mimeTypeFor(kind, name);
  if (!mimeType) {
    throw new AppError(415, 'FILE_TYPE_NOT_ALLOWED', 'This file type is not allowed');
  }
  const fileId = await files.saveFile(upload.buffer, {
    name,
    mimeType,
    bookingId: booking._id,
    uploaderId: user._id,
  });
  try {
    return await deliver(user, booking, {
      kind,
      text: text || '',
      attachment: {
        fileId,
        name,
        mimeType,
        size: upload.size,
        durationMs: kind === 'audio' ? durationMs ?? null : null,
      },
    });
  } catch (err) {
    await files.deleteFile(fileId);
    throw err;
  }
}

/** The stored file behind an attachment, if the user may see its booking. */
async function openAttachment(user, fileId) {
  const message = await Message.findOne({ 'attachment.fileId': fileId });
  if (!message) throw new AppError(404, 'NOT_FOUND', 'File not found');
  await loadBookingFor(user, message.bookingId);
  return { attachment: message.attachment, stream: files.openFile(fileId) };
}

async function listConversations(user) {
  const bookings = await Booking.find(accessFilter(user)).select('_id');
  const bookingIds = bookings.map((booking) => booking._id);
  if (!bookingIds.length) return [];

  const latest = await Message.aggregate([
    { $match: { bookingId: { $in: bookingIds } } },
    { $sort: { createdAt: -1 } },
    { $group: { _id: '$bookingId', last: { $first: '$$ROOT' } } },
    { $sort: { 'last.createdAt': -1 } },
    { $limit: CONVERSATION_LIMIT },
  ]);
  if (!latest.length) return [];

  const ids = latest.map((row) => row._id);
  const [rows, reads] = await Promise.all([
    Booking.find({ _id: { $in: ids } }),
    ChatRead.find({ userId: user._id, bookingId: { $in: ids } }),
  ]);
  const byId = new Map(rows.map((row) => [String(row._id), row]));
  const readAt = new Map(reads.map((read) => [String(read.bookingId), read.lastReadAt]));
  const employeeIds = rows.map((row) => row.employeeId).filter(Boolean);
  const locationIds = rows.map((row) => row.locationId).filter(Boolean);
  const [employees, locations] = await Promise.all([
    User.find({ _id: { $in: employeeIds } }).select('fullName'),
    Location.find({ _id: { $in: locationIds } }).select('name'),
  ]);
  const employeeName = new Map(employees.map((row) => [String(row._id), row.fullName]));
  const locationName = new Map(locations.map((row) => [String(row._id), row.name]));

  const unread = await Promise.all(latest.map((row) => Message.countDocuments({
    bookingId: row._id,
    senderId: { $ne: user._id },
    ...(readAt.has(String(row._id))
      ? { createdAt: { $gt: readAt.get(String(row._id)) } }
      : {}),
  })));

  return latest
    .map((row, index) => {
      const booking = byId.get(String(row._id));
      if (!booking) return null;
      return {
        bookingId: String(booking._id),
        code: booking.code,
        date: booking.date,
        startTime: booking.startTime,
        status: booking.status,
        clientName: booking.client?.name || booking.client?.phone || '',
        employeeName: employeeName.get(String(booking.employeeId)) || '',
        locationName: locationName.get(String(booking.locationId)) || '',
        lastMessage: presentMessage(row.last),
        unreadCount: unread[index],
      };
    })
    .filter(Boolean);
}

module.exports = {
  canAccess,
  listMessages,
  sendMessage,
  sendAttachment,
  openAttachment,
  markRead,
  listConversations,
};
