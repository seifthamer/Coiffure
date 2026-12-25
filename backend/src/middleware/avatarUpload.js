const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const multer = require('multer');
const { AppError } = require('../utils/errors');
const { baseMime, looksLikeImage, removeUpload } = require('./chatUpload');

const avatarDir = path.join(__dirname, '../../data/avatars');
fs.mkdirSync(avatarDir, { recursive: true });

const storedName = /^avatars\/([a-f0-9]{32}\.jpg)$/;

const upload = multer({
  storage: multer.diskStorage({
    destination: avatarDir,
    filename: (_req, _file, cb) => {
      cb(null, crypto.randomBytes(16).toString('hex'));
    },
  }),
  limits: { fileSize: 4 * 1024 * 1024, files: 1 },
});

function avatarUpload(req, res, next) {
  upload.single('file')(req, res, (err) => {
    if (!err) {
      next();
      return;
    }
    if (err.code === 'LIMIT_FILE_SIZE') {
      next(new AppError(413, 'PAYLOAD_TOO_LARGE', 'File is too large'));
      return;
    }
    next(new AppError(400, 'VALIDATION_ERROR', 'This photo cannot be used'));
  });
}

function commitAvatar(file) {
  const mime = baseMime(file?.mimetype);
  if (!file?.path || mime !== 'image/jpeg' || !looksLikeImage(file.path, 'image/jpeg')) {
    removeUpload(file);
    throw new AppError(400, 'VALIDATION_ERROR', 'Use a JPEG photo');
  }
  const name = `${path.basename(file.filename)}.jpg`;
  if (!/^[a-f0-9]{32}\.jpg$/.test(name)) {
    removeUpload(file);
    throw new AppError(400, 'VALIDATION_ERROR', 'Invalid photo');
  }
  fs.renameSync(file.path, path.join(avatarDir, name));
  return `avatars/${name}`;
}

function removeStoredAvatar(image) {
  const match = storedName.exec(String(image || ''));
  if (!match) return;
  fs.unlink(path.join(avatarDir, match[1]), () => {});
}

function avatarFile(name) {
  if (!/^[a-f0-9]{32}\.jpg$/.test(name)) return null;
  const file = path.resolve(avatarDir, name);
  const root = path.resolve(avatarDir);
  if (!file.startsWith(`${root}${path.sep}`)) return null;
  if (!fs.existsSync(file)) return null;
  return file;
}

module.exports = {
  avatarUpload,
  commitAvatar,
  removeStoredAvatar,
  avatarFile,
};
