const { z } = require('zod');
const { phoneSchema } = require('../utils/phone');
const { isValidTunisDate, HHMM, ISO_DATE } = require('../utils/time');

const objectId = z.string().regex(/^[a-fA-F0-9]{24}$/, 'Invalid id');

const serviceIdList = z
  .union([z.string(), z.array(z.string())])
  .transform((value) => {
    const raw = Array.isArray(value) ? value : value.split(',');
    return raw.map((item) => item.trim()).filter(Boolean);
  })
  .pipe(z.array(objectId).min(1).max(8));

const isoDate = z
  .string()
  .regex(ISO_DATE)
  .refine(isValidTunisDate, 'Invalid date');

const slotsQuery = z.object({
  body: z.object({}).strip(),
  params: z.object({}).strip(),
  query: z
    .object({
      locationId: objectId,
      employeeId: objectId.optional(),
      date: isoDate,
      serviceIds: serviceIdList,
    })
    .strip(),
});

const locationParams = z.object({
  body: z.object({}).strip(),
  query: z.object({}).strip(),
  params: z.object({ id: objectId }).strip(),
});

const createBookingBody = z.object({
  body: z
    .object({
      locationId: objectId,
      employeeId: objectId,
      serviceIds: z.array(objectId).min(1).max(8),
      date: isoDate,
      startTime: z.string().regex(HHMM),
      note: z.string().trim().max(300).optional(),
    })
    .strict()
    .refine((value) => new Set(value.serviceIds).size === value.serviceIds.length, {
      message: 'Duplicate service',
      path: ['serviceIds'],
    }),
  query: z.object({}).strip(),
  params: z.object({}).strip(),
});

const lookupQuery = z.object({
  body: z.object({}).strip(),
  params: z.object({}).strip(),
  query: z
    .object({
      code: z.string().trim().length(6).transform((value) => value.toUpperCase()),
      phone: phoneSchema,
    })
    .strip(),
});

const cancelBooking = z.object({
  body: z.object({ phone: phoneSchema }).strict(),
  query: z.object({}).strip(),
  params: z
    .object({
      code: z.string().trim().length(6).transform((value) => value.toUpperCase()),
    })
    .strip(),
});

const avatarParams = z.object({
  body: z.object({}).strip(),
  query: z.object({}).strip(),
  params: z.object({
    name: z.string().regex(/^[a-f0-9]{32}\.jpg$/),
  }).strip(),
});

const servicePhotoParams = z.object({
  body: z.object({}).strip(),
  query: z.object({}).strip(),
  params: z.object({
    name: z.string().regex(/^[a-f0-9]{32}\.jpg$/),
  }).strip(),
});

module.exports = {
  slotsQuery,
  locationParams,
  createBookingBody,
  lookupQuery,
  cancelBooking,
  servicePhotoParams,
  avatarParams,
};
