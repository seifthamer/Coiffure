const fs = require('fs');
const path = require('path');
const DeviceToken = require('../models/DeviceToken');

// Push is optional. Without a Firebase service account the API runs as
// before and only live (Socket.IO) delivery happens.
let messaging = null;
let initialised = false;

function loadServiceAccount() {
  const inline = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
  if (inline && inline.trim()) return JSON.parse(inline);
  const file = process.env.FIREBASE_SERVICE_ACCOUNT_PATH;
  if (file && file.trim()) {
    const resolved = path.resolve(__dirname, '../..', file.trim());
    return JSON.parse(fs.readFileSync(resolved, 'utf8'));
  }
  return null;
}

function getMessaging() {
  if (initialised) return messaging;
  initialised = true;
  try {
    const account = loadServiceAccount();
    if (!account) {
      console.log('Push notifications off: no Firebase service account configured.');
      return null;
    }
    // Loaded lazily so the API starts even when firebase-admin is unused.
    const { initializeApp, cert, getApps } = require('firebase-admin/app');
    const { getMessaging: messagingFor } = require('firebase-admin/messaging');
    const app = getApps()[0] || initializeApp({ credential: cert(account) });
    messaging = messagingFor(app);
    console.log('Push notifications on (Firebase Cloud Messaging).');
  } catch (err) {
    console.error(`Push notifications off: ${err.message}`);
    messaging = null;
  }
  return messaging;
}

async function registerDevice(user, token, platform) {
  await DeviceToken.updateOne(
    { token },
    { $set: { userId: user._id, platform } },
    { upsert: true },
  );
}

async function unregisterDevice(user, token) {
  await DeviceToken.deleteOne({ token, userId: user._id });
}

const STALE_TOKEN_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
  'messaging/invalid-argument',
]);

function truncate(text, max) {
  return text.length > max ? `${text.slice(0, max - 1)}…` : text;
}

function formatDuration(ms) {
  const seconds = Math.max(0, Math.round((ms || 0) / 1000));
  return `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, '0')}`;
}

/** Notification text. Attachments get an icon so it reads in any language. */
function previewText(message) {
  if (message.kind === 'audio' || message.kind === 'voice') {
    const duration = message.attachment?.durationMs ?? message.media?.durationMs;
    const length = duration ? ` ${formatDuration(duration)}` : '';
    return `🎤${length}`;
  }
  if (message.kind === 'file') {
    const name = message.attachment?.name || '';
    return message.text ? `📎 ${name} · ${message.text}` : `📎 ${name}`;
  }
  if (message.kind === 'image') {
    return message.text || 'Photo';
  }
  return message.text;
}

/**
 * Sends a chat message as a push notification to the given users' devices.
 * Never throws: a failed push must not fail the chat message itself.
 */
async function pushChatMessage(userIds, message) {
  try {
    const client = getMessaging();
    if (!client || !userIds.length) return;
    const devices = await DeviceToken.find({ userId: { $in: userIds } }).select('token');
    const tokens = devices.map((device) => device.token);
    if (!tokens.length) return;
    const response = await client.sendEachForMulticast({
      tokens,
      notification: {
        title: message.senderName || 'Message',
        body: truncate(previewText(message), 180),
      },
      data: {
        type: 'chat',
        bookingId: message.bookingId,
        messageId: message.id,
      },
      android: {
        priority: 'high',
        notification: {
          channelId: 'chat_messages',
          tag: `chat-${message.bookingId}`,
        },
      },
      apns: {
        payload: { aps: { sound: 'default', threadId: `chat-${message.bookingId}` } },
      },
    });
    const stale = [];
    response.responses.forEach((result, index) => {
      if (!result.success && STALE_TOKEN_CODES.has(result.error?.code)) {
        stale.push(tokens[index]);
      }
    });
    if (stale.length) await DeviceToken.deleteMany({ token: { $in: stale } });
  } catch (err) {
    console.error(`Push failed: ${err.message}`);
  }
}

/** Tests swap in a fake FCM client. */
function setMessagingForTests(client) {
  messaging = client;
  initialised = true;
}

module.exports = {
  registerDevice,
  unregisterDevice,
  pushChatMessage,
  previewText,
  getMessaging,
  setMessagingForTests,
};
