const fs = require('fs');
const path = require('path');
const { z } = require('zod');
const { ok } = require('../utils/http');
const chat = require('../services/chatService');
const push = require('../services/pushService');
const { AppError } = require('../utils/errors');
const {
  mediaDir,
  baseMime,
  extensionFor,
  looksLikeImage,
  removeUpload,
} = require('../middleware/chatUpload');

const objectId = z.string().regex(/^[a-fA-F0-9]{24}$/);
const mediaFields = z.object({
  kind: z.enum(['image', 'voice']),
  durationMs: z.coerce.number().int().min(0).max(60000).optional(),
}).strip();

async function conversations(req, res) {
  res.json(ok({ conversations: await chat.listConversations(req.user) }));
}

async function messages(req, res) {
  const { params, query } = req.validated;
  res.json(ok({ messages: await chat.listMessages(req.user, params.id, query.after) }));
}

async function send(req, res) {
  const { params, body } = req.validated;
  const message = await chat.sendMessage(req.user, params.id, body.text);
  res.status(201).json(ok({ message }));
}

async function sendAttachment(req, res) {
  const { params, body } = req.validated;
  const message = await chat.sendAttachment(req.user, params.id, {
    kind: body.kind,
    text: body.text,
    durationMs: body.durationMs,
    upload: req.file,
  });
  res.status(201).json(ok({ message }));
}

async function download(req, res, next) {
  const { attachment, stream } = await chat.openAttachment(req.user, req.validated.params.fileId);
  res.setHeader('Content-Type', attachment.mimeType);
  res.setHeader('Content-Length', String(attachment.size));
  res.setHeader(
    'Content-Disposition',
    `attachment; filename*=UTF-8''${encodeURIComponent(attachment.name)}`,
  );
  res.setHeader('Cache-Control', 'private, max-age=86400');
  stream.on('error', (err) => {
    if (res.headersSent) res.destroy(err);
    else next(err);
  });
  stream.pipe(res);
}

async function sendMedia(req, res) {
  const file = req.file;
  try {
    const bookingId = objectId.parse(req.params.id);
    const body = mediaFields.parse(req.body || {});
    if (!file) throw new AppError(400, 'VALIDATION_ERROR', 'File is required');
    const mime = baseMime(file.mimetype);
    const ext = extensionFor(body.kind, mime);
    if (!ext) throw new AppError(400, 'VALIDATION_ERROR', 'This file cannot be sent');
    if (body.kind === 'voice' && file.size > 2 * 1024 * 1024) {
      throw new AppError(413, 'PAYLOAD_TOO_LARGE', 'Voice message is too large');
    }
    if (body.kind === 'image' && !looksLikeImage(file.path, mime)) {
      throw new AppError(400, 'VALIDATION_ERROR', 'This photo cannot be sent');
    }
    const stored = `${file.filename}${ext}`;
    fs.renameSync(file.path, path.join(mediaDir, stored));
    file.filename = stored;
    file.path = path.join(mediaDir, stored);
    file.mime = mime;
    const message = await chat.sendMedia(req.user, bookingId, {
      kind: body.kind,
      file,
      durationMs: body.durationMs || 0,
    });
    res.status(201).json(ok({ message }));
  } catch (err) {
    removeUpload(file);
    throw err;
  }
}

async function media(req, res) {
  const bookingId = objectId.parse(req.params.id);
  const messageId = objectId.parse(req.params.messageId);
  const file = await chat.openMedia(req.user, bookingId, messageId);
  const full = path.join(mediaDir, path.basename(file.name));
  if (!fs.existsSync(full)) throw new AppError(404, 'NOT_FOUND', 'Message not found');
  res.set('Content-Type', file.mime);
  res.set('Cache-Control', 'private, max-age=86400');
  res.sendFile(full);
}

async function read(req, res) {
  const lastReadAt = await chat.markRead(req.user, req.validated.params.id);
  res.json(ok({ lastReadAt: lastReadAt.toISOString() }));
}

async function registerDevice(req, res) {
  const { token, platform } = req.validated.body;
  await push.registerDevice(req.user, token, platform);
  res.json(ok({ registered: true }));
}

async function unregisterDevice(req, res) {
  await push.unregisterDevice(req.user, req.validated.body.token);
  res.json(ok({ removed: true }));
}

module.exports = {
  conversations,
  messages,
  send,
  sendAttachment,
  download,
  sendMedia,
  media,
  read,
  registerDevice,
  unregisterDevice,
};
