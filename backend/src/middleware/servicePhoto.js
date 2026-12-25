const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const multer = require('multer');
const { AppError } = require('../utils/errors');
const { baseMime, looksLikeImage, removeUpload } = require('./chatUpload');

const photoDir = path.join(__dirname, '../../data/service-photos');
fs.mkdirSync(photoDir, { recursive: true });

const uploadName = /^uploads\/([a-f0-9]{32}\.jpg)$/;

const upload = multer({
  storage: multer.diskStorage({
    destination: photoDir,
    filename: (_req, _file, cb) => {
      cb(null, crypto.randomBytes(16).toString('hex'));
    },
  }),
  limits: { fileSize: 4 * 1024 * 1024, files: 1 },
});

function servicePhotoUpload(req, res, next) {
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

function commitPhoto(file) {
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
  const dest = path.join(photoDir, name);
  fs.renameSync(file.path, dest);
  return `uploads/${name}`;
}

function removeStoredPhoto(image) {
  const match = uploadName.exec(String(image || ''));
  if (!match) return;
  fs.unlink(path.join(photoDir, match[1]), () => {});
}

function photoFile(name) {
  if (!/^[a-f0-9]{32}\.jpg$/.test(name)) return null;
  const file = path.resolve(photoDir, name);
  const root = path.resolve(photoDir);
  if (!file.startsWith(`${root}${path.sep}`)) return null;
  if (!fs.existsSync(file)) return null;
  return file;
}

module.exports = {
  servicePhotoUpload,
  commitPhoto,
  removeStoredPhoto,
  photoFile,
};
