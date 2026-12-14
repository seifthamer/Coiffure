function ok(data) {
  return { ok: true, data, error: null };
}

function fail(code, message, details) {
  const error = { code, message };
  if (details !== undefined) error.details = details;
  return { ok: false, data: null, error };
}

module.exports = { ok, fail };
