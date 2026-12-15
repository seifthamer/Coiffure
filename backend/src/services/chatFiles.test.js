const { mimeTypeFor, cleanName } = require('./chatFiles');
const { previewText } = require('./pushService');

describe('chat attachments', () => {
  test('voice notes accept audio only', () => {
    expect(mimeTypeFor('audio', 'note.m4a')).toBe('audio/mp4');
    expect(mimeTypeFor('audio', 'voice.webm')).toBe('audio/webm');
    expect(mimeTypeFor('audio', 'scan.pdf')).toBeNull();
  });

  test('documents use an allowlist decided by extension', () => {
    expect(mimeTypeFor('file', 'Devis.PDF')).toBe('application/pdf');
    expect(mimeTypeFor('file', 'photo.jpeg')).toBe('image/jpeg');
    expect(mimeTypeFor('file', 'virus.exe')).toBeNull();
    expect(mimeTypeFor('file', 'page.html')).toBeNull();
    expect(mimeTypeFor('file', 'noextension')).toBeNull();
  });

  test('names are stripped of paths and header-breaking characters', () => {
    expect(cleanName('../../etc/"pass\nwd".txt')).toBe('passwd.txt');
    expect(cleanName('')).toBe('file');
  });

  test('push previews describe attachments', () => {
    expect(previewText({ kind: 'text', text: 'Bonjour' })).toBe('Bonjour');
    expect(previewText({ kind: 'audio', attachment: { durationMs: 72000 } })).toBe('🎤 1:12');
    expect(previewText({ kind: 'file', text: '', attachment: { name: 'devis.pdf' } })).toBe('📎 devis.pdf');
  });
});
