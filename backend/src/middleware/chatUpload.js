const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const multer = require('multer');
const { AppError } = require('../utils/errors');

const mediaDir = path.join(__dirname, '../../data/chat-media');
fs.mkdirSync(mediaDir, { recursive: true });

const imageTypes = {
  'image/jpeg': '.jpg',
  'image/png': '.png',
  'image/webp': '.webp',
};

const voiceTypes = {
  'audio/webm': '.webm',
  'audio/mp4': '.m4a',
  'audio/aac': '.aac',
  'audio/mpeg': '.mp3',
  'audio/wav': '.wav',
  'audio/x-wav': '.wav',
  'audio/ogg': '.ogg',
  'video/webm': '.webm',
};

function baseMime(mime) {
  return String(mime || '').split(';')[0].trim().toLowerCase();
}

function extensionFor(kind, mime) {
  const table = kind === 'image' ? imageTypes : voiceTypes;
  return table[baseMime(mime)] || '';
}

function looksLikeImage(filePath, mime) {
  const header = Buffer.alloc(12);
  const fd = fs.openSync(filePath, 'r');
  try {
    fs.readSync(fd, header, 0, 12, 0);
  } finally {
    fs.closeSync(fd);
  }
  if (mime === 'image/jpeg') return header[0] === 0xff && header[1] === 0xd8;
  if (mime === 'image/png') return header.subarray(0, 4).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47]));
  if (mime === 'image/webp') {
    return header.subarray(0, 4).toString() === 'RIFF' && header.subarray(8, 12).toString() === 'WEBP';
  }
  return false;
}

const upload = multer({
  storage: multer.diskStorage({
    destination: mediaDir,
    filename: (_req, _file, cb) => {
      cb(null, crypto.randomBytes(16).toString('hex'));
    },
  }),
  limits: { fileSize: 4 * 1024 * 1024, files: 1 },
});

function mediaUpload(req, res, next) {
  upload.single('file')(req, res, (err) => {
    if (!err) {
      next();
      return;
    }
    if (err.code === 'LIMIT_FILE_SIZE') {
      next(new AppError(413, 'PAYLOAD_TOO_LARGE', 'File is too large'));
      return;
    }
    next(new AppError(400, 'VALIDATION_ERROR', 'This file cannot be sent'));
  });
}

function removeUpload(file) {
  if (!file?.path) return;
  fs.unlink(file.path, () => {});
}

module.exports = {
  mediaDir,
  baseMime,
  extensionFor,
  looksLikeImage,
  mediaUpload,
  removeUpload,
};
