const path = require('path');
const { Readable } = require('stream');
const mongoose = require('mongoose');

/** Largest attachment accepted, voice notes included. */
const MAX_FILE_BYTES = 10 * 1024 * 1024;

// The type is decided from the extension on the server, never from the
// client's Content-Type, and anything not listed here is refused.
const AUDIO_TYPES = {
  m4a: 'audio/mp4',
  aac: 'audio/aac',
  mp3: 'audio/mpeg',
  ogg: 'audio/ogg',
  opus: 'audio/ogg',
  wav: 'audio/wav',
  // Browsers without AAC recording (Firefox, older Chrome) record Opus in WebM.
  webm: 'audio/webm',
};

const DOCUMENT_TYPES = {
  pdf: 'application/pdf',
  doc: 'application/msword',
  docx: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  xls: 'application/vnd.ms-excel',
  xlsx: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  ppt: 'application/vnd.ms-powerpoint',
  pptx: 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
  odt: 'application/vnd.oasis.opendocument.text',
  txt: 'text/plain',
  csv: 'text/csv',
  jpg: 'image/jpeg',
  jpeg: 'image/jpeg',
  png: 'image/png',
  webp: 'image/webp',
  heic: 'image/heic',
  gif: 'image/gif',
  ...AUDIO_TYPES,
};

function extensionOf(name) {
  return path.extname(String(name || '')).slice(1).toLowerCase();
}

/** The MIME type to store for an upload, or null when the kind does not allow it. */
function mimeTypeFor(kind, name) {
  const table = kind === 'audio' ? AUDIO_TYPES : DOCUMENT_TYPES;
  return table[extensionOf(name)] || null;
}

/** Keeps a display name safe for headers and the UI. */
function cleanName(name) {
  const base = path.basename(String(name || '')).replace(/[\u0000-\u001f\u007f"\\/]/g, '').trim();
  return (base || 'file').slice(0, 200);
}

function bucket() {
  return new mongoose.mongo.GridFSBucket(mongoose.connection.db, { bucketName: 'chatFiles' });
}

function saveFile(buffer, { name, mimeType, bookingId, uploaderId }) {
  return new Promise((resolve, reject) => {
    const upload = bucket().openUploadStream(name, {
      metadata: { mimeType, bookingId, uploaderId },
    });
    Readable.from([buffer])
      .pipe(upload)
      .on('error', reject)
      .on('finish', () => resolve(upload.id));
  });
}

function openFile(fileId) {
  return bucket().openDownloadStream(new mongoose.Types.ObjectId(String(fileId)));
}

async function deleteFile(fileId) {
  try {
    await bucket().delete(new mongoose.Types.ObjectId(String(fileId)));
  } catch {
    // Already gone.
  }
}

module.exports = {
  MAX_FILE_BYTES,
  mimeTypeFor,
  cleanName,
  saveFile,
  openFile,
  deleteFile,
};
