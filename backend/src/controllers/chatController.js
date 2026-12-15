const { ok } = require('../utils/http');
const chat = require('../services/chatService');
const push = require('../services/pushService');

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
  read,
  registerDevice,
  unregisterDevice,
};
