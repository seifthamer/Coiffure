const { z } = require('zod');

const objectId = z.string().regex(/^[a-fA-F0-9]{24}$/, 'Invalid id');

const listMessages = z.object({
  body: z.object({}).strip(),
  params: z.object({ id: objectId }).strip(),
  query: z
    .object({
      after: z
        .string()
        .datetime({ offset: true })
        .transform((value) => new Date(value))
        .optional(),
    })
    .strip(),
});

const sendMessage = z.object({
  body: z.object({ text: z.string().trim().min(1).max(1000) }).strict(),
  params: z.object({ id: objectId }).strip(),
  query: z.object({}).strip(),
});

// Multipart fields arrive as strings; the file itself is checked by the service.
const sendAttachment = z.object({
  body: z
    .object({
      kind: z.enum(['audio', 'file']),
      text: z.string().trim().max(1000).optional(),
      durationMs: z.coerce.number().int().min(0).max(60 * 60 * 1000).optional(),
    })
    .strip(),
  params: z.object({ id: objectId }).strip(),
  query: z.object({}).strip(),
});

const fileParams = z.object({
  body: z.object({}).strip(),
  params: z.object({ fileId: objectId }).strip(),
  query: z.object({}).strip(),
});

const bookingParams = z.object({
  body: z.object({}).strip(),
  params: z.object({ id: objectId }).strip(),
  query: z.object({}).strip(),
});

const deviceBody = z.object({
  body: z
    .object({
      token: z.string().trim().min(10).max(4096),
      platform: z.enum(['android', 'ios', 'web']),
    })
    .strict(),
  params: z.object({}).strip(),
  query: z.object({}).strip(),
});

const deviceRemoveBody = z.object({
  body: z.object({ token: z.string().trim().min(10).max(4096) }).strict(),
  params: z.object({}).strip(),
  query: z.object({}).strip(),
});

module.exports = {
  listMessages,
  sendMessage,
  sendAttachment,
  fileParams,
  bookingParams,
  deviceBody,
  deviceRemoveBody,
};
