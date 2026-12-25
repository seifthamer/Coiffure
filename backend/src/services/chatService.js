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

/** Participants plus every admin, so the dashboard can follow the thread. */
async function watchIds(booking) {
  const ids = new Set(await participantIds(booking));
  const admins = await User.find({ role: 'admin', status: 'active' }).select('_id');
  for (const admin of admins) ids.add(String(admin._id));
  return [...ids];
}

function presentMessage(message) {
  const kind = message.kind || 'text';
  const mediaName = message.mediaName || '';
  return {
    id: String(message._id),
    bookingId: String(message.bookingId),
    senderId: String(message.senderId),
    senderRole: message.senderRole,
    senderName: message.senderName || '',
    kind,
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
    media: mediaName
      ? {
          url: `/api/chat/bookings/${message.bookingId}/messages/${message._id}/file`,
          mime: message.mediaMime || '',
          durationMs: message.durationMs || 0,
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
  await publishMessage(user, booking, payload);
  return payload;
}

async function publishMessage(user, booking, payload) {
  const participants = await participantIds(booking);
  const watchers = new Set(await watchIds(booking));
  watchers.add(String(user._id));
  emitToUsers([...watchers], 'chat:message', {
    message: payload,
    booking: {
      id: String(booking._id),
      code: booking.code,
      clientName: booking.client?.name || '',
    },
  });
  const others = participants.filter((id) => id !== String(user._id));
  pushChatMessage(others, payload);
}

async function sendMedia(user, bookingId, { kind, file, durationMs }) {
  const booking = await loadBookingFor(user, bookingId);
  const message = await Message.create({
    bookingId,
    senderId: user._id,
    senderRole: user.role,
    senderName: user.fullName,
    kind,
    text: '',
    mediaName: file.filename,
    mediaMime: file.mime,
    durationMs: kind === 'voice' ? durationMs : 0,
  });
  await ChatRead.updateOne(
    { userId: user._id, bookingId },
    { $set: { lastReadAt: message.createdAt } },
    { upsert: true },
  );
  const payload = presentMessage(message);
  await publishMessage(user, booking, payload);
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

async function openMedia(user, bookingId, messageId) {
  await loadBookingFor(user, bookingId);
  const message = await Message.findOne({ _id: messageId, bookingId });
  if (!message || !message.mediaName) {
    throw new AppError(404, 'NOT_FOUND', 'Message not found');
  }
  return {
    name: message.mediaName,
    mime: message.mediaMime || 'application/octet-stream',
  };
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
  const phones = rows.map((row) => row.client?.phone).filter(Boolean);
  const [employees, locations, clients] = await Promise.all([
    User.find({ _id: { $in: employeeIds } }).select('fullName avatarUrl'),
    Location.find({ _id: { $in: locationIds } }).select('name'),
    phones.length
      ? User.find({ role: 'client', phone: { $in: phones } }).select('phone avatarUrl')
      : [],
  ]);
  const employeeName = new Map(employees.map((row) => [String(row._id), row.fullName]));
  const employeeAvatar = new Map(employees.map((row) => [String(row._id), row.avatarUrl || '']));
  const locationName = new Map(locations.map((row) => [String(row._id), row.name]));
  const clientAvatar = new Map(clients.map((row) => [row.phone, row.avatarUrl || '']));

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
        clientAvatarUrl: clientAvatar.get(booking.client?.phone) || '',
        employeeName: employeeName.get(String(booking.employeeId)) || '',
        employeeAvatarUrl: employeeAvatar.get(String(booking.employeeId)) || '',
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
  sendMedia,
  openMedia,
  markRead,
  listConversations,
};
