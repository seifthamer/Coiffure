const { ZodError } = require('zod');
const { AppError } = require('../utils/errors');
const { fail } = require('../utils/http');

function formatZodError(error) {
  const fields = {};
  for (const issue of error.issues) {
    const path = issue.path.filter((part) => part !== 'body' && part !== 'query' && part !== 'params');
    const key = path.join('.') || 'form';
    if (!fields[key]) fields[key] = [];
    fields[key].push(issue.message);
  }
  return { fields };
}

function errorHandler(err, req, res, next) {
  if (res.headersSent) {
    next(err);
    return;
  }

  if (err instanceof ZodError) {
    res.status(400).json(fail('VALIDATION_ERROR', 'Invalid input', formatZodError(err)));
    return;
  }

  if (err instanceof AppError) {
    res.status(err.status).json(fail(err.code, err.message, err.details));
    return;
  }

  if (err instanceof SyntaxError && err.status === 400 && Object.prototype.hasOwnProperty.call(err, 'body')) {
    res.status(400).json(fail('INVALID_JSON', 'Malformed JSON body'));
    return;
  }

  if (err.status === 413) {
    res.status(413).json(fail('PAYLOAD_TOO_LARGE', 'Request body is too large'));
    return;
  }

  if (err && err.code === 11000) {
    const field = Object.keys(err.keyPattern || {})[0] || 'value';
    res.status(409).json(fail('DUPLICATE', `This ${field} is already in use`));
    return;
  }

  if (err && err.name === 'CastError') {
    res.status(400).json(fail('INVALID_ID', 'Invalid identifier'));
    return;
  }

  console.error(err);
  res.status(500).json(fail('INTERNAL', 'Something went wrong'));
}

module.exports = { errorHandler };
