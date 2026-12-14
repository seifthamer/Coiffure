function stripControls(value) {
  return value.replace(/[\u0000-\u001F\u007F]/g, '').trim();
}

module.exports = { stripControls };
