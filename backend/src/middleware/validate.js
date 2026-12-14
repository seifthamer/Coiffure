const { z } = require('zod');

function validate(schema) {
  return (req, res, next) => {
    const result = schema.safeParse({
      body: req.body ?? {},
      query: req.query ?? {},
      params: req.params ?? {},
    });
    if (!result.success) {
      next(result.error);
      return;
    }
    req.validated = result.data;
    next();
  };
}

function withBody(bodySchema) {
  return z.object({
    body: bodySchema,
    query: z.object({}).strip(),
    params: z.object({}).strip(),
  });
}

module.exports = { validate, withBody };
