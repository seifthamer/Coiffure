function isMapLink(value) {
  let url;
  try {
    url = new URL(value);
  } catch (_) {
    return false;
  }
  if (url.protocol !== 'https:' && url.protocol !== 'http:') return false;
  const host = url.hostname.toLowerCase().replace(/^www\./, '');
  const path = url.pathname.toLowerCase();
  if (host === 'maps.apple.com') return true;
  if (host === 'maps.google.com' || host === 'maps.app.goo.gl') return true;
  if ((host === 'google.com' || host.endsWith('.google.com')) && path.includes('/maps')) {
    return true;
  }
  if (host === 'goo.gl' && path.includes('maps')) return true;
  return false;
}

module.exports = { isMapLink };
