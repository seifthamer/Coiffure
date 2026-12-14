const { z } = require('zod');

const phoneSchema = z
  .string()
  .trim()
  .regex(/^(\+216)?\d{8}$/, 'Use 8 digits, with an optional +216 prefix')
  .transform((value) => (value.startsWith('+216') ? value : `+216${value}`));

module.exports = { phoneSchema };
