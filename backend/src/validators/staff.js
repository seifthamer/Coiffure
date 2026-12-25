const { z } = require('zod');
const { SERVICE_CATEGORIES, SERVICE_SECTIONS } = require('../constants/serviceCategories');
const { isMapLink } = require('../utils/maps');
const { phoneSchema } = require('../utils/phone');
const { isValidTunisDate, HHMM, ISO_DATE } = require('../utils/time');

const objectId = z.string().regex(/^[a-fA-F0-9]{24}$/, 'Invalid id');
const isoDate = z
  .string()
  .regex(ISO_DATE)
  .refine(isValidTunisDate, 'Invalid date');
const range = z.object({
  start: z.string().regex(HHMM),
  end: z.string().regex(HHMM),
}).strict();
const empty = z.object({}).strip();

const availabilityBody = z.object({
  body: z.object({
    locationId: objectId,
    days: z.array(z.object({
      weekday: z.number().int().min(0).max(6),
      ranges: z.array(range).max(3),
    }).strict()).max(7),
  }).strict(),
  query: empty,
  params: empty,
});

const timeOffBody = z.object({
  body: z.object({
    date: isoDate,
    note: z.string().trim().max(200).optional(),
    locationId: objectId.nullable().optional(),
  }).strict(),
  query: empty,
  params: empty,
});

const categoryParams = z.object({
  body: empty,
  query: empty,
  params: z.object({ category: z.enum(SERVICE_CATEGORIES) }).strip(),
});

const idParams = z.object({
  body: empty,
  query: empty,
  params: z.object({ id: objectId }).strip(),
});

const bookingWindow = z.object({
  body: empty,
  params: empty,
  query: z.object({
    from: isoDate,
    to: isoDate,
    locationId: objectId.optional(),
    employeeId: objectId.optional(),
    status: z.enum(['confirmed', 'completed', 'cancelled', 'no_show']).optional(),
  }).strip(),
});

const adminBookingCreate = z.object({
  body: z.object({
    locationId: objectId,
    employeeId: objectId,
    serviceIds: z.array(objectId).min(1).max(8),
    date: isoDate,
    startTime: z.string().regex(HHMM),
    client: z.object({
      name: z.string().trim().min(2).max(80),
      phone: phoneSchema,
    }).strict(),
    note: z.string().trim().max(300).optional(),
  }).strict().refine(
    (value) => new Set(value.serviceIds).size === value.serviceIds.length,
    'Choose each service once',
  ),
  query: empty,
  params: empty,
});

const walkInBody = z.object({
  body: z.object({
    locationId: objectId,
    serviceIds: z.array(objectId).min(1).max(8),
    date: isoDate,
    startTime: z.string().regex(HHMM),
    client: z.object({
      name: z.string().trim().min(2).max(80),
      phone: phoneSchema.optional(),
    }).strict(),
    note: z.string().trim().max(300).optional(),
  }).strict(),
  query: empty,
  params: empty,
});

const statusBody = z.object({
  body: z.object({
    status: z.enum(['confirmed', 'completed', 'cancelled', 'no_show']),
  }).strict(),
  query: empty,
  params: z.object({ id: objectId }).strip(),
});

const profileBody = z.object({
  body: z.object({
    fullName: z.string().trim().min(2).max(80),
    phone: phoneSchema,
  }).strict(),
  query: empty,
  params: empty,
});

const employeePatch = z.object({
  body: z.object({
    status: z.enum(['pending', 'active', 'disabled']).optional(),
    locationIds: z.array(objectId).max(8).optional(),
    fullName: z.string().trim().min(2).max(80).optional(),
    email: z.string().trim().email().max(120).transform((value) => value.toLowerCase()).optional(),
    phone: phoneSchema.optional(),
    password: z.string().min(8).max(72).optional(),
  }).strict().refine(
    (value) => value.status || value.locationIds || value.fullName || value.email || value.phone || value.password,
    'Nothing to update',
  ),
  query: empty,
  params: z.object({ id: objectId }).strip(),
});

const employeeCreate = z.object({
  body: z.object({
    fullName: z.string().trim().min(2).max(80),
    email: z.string().trim().email().max(120).transform((value) => value.toLowerCase()),
    phone: phoneSchema,
    password: z.string().min(8).max(72),
  }).strict(),
  query: empty,
  params: empty,
});

const clientBody = z.object({
  fullName: z.string().trim().min(2).max(80),
  phone: phoneSchema,
  profession: z.string().trim().max(80).optional(),
}).strict();

const clientCreate = z.object({
  body: clientBody,
  query: empty,
  params: empty,
});

const clientUpdate = z.object({
  body: clientBody,
  query: empty,
  params: z.object({ id: objectId }).strip(),
});

const employeeList = z.object({
  body: empty,
  params: empty,
  query: z.object({
    status: z.enum(['pending', 'active', 'disabled']).optional(),
  }).strip(),
});

const locationBody = z.object({
  body: z.object({
    name: z.string().trim().min(2).max(120),
    address: z.string().trim().min(2).max(200),
    city: z.string().trim().min(2).max(80),
    phone: z.string().trim().min(6).max(20),
    whatsapp: z.union([z.literal(''), phoneSchema]).optional().default(''),
    mapLink: z
      .string()
      .trim()
      .max(500)
      .optional()
      .default('')
      .refine((value) => value === '' || isMapLink(value), 'Use a Google Maps or Apple Maps link'),
    facebook: z.string().trim().max(120).optional().default(''),
    instagram: z.string().trim().max(120).optional().default(''),
    tiktok: z.string().trim().max(200).optional().default(''),
    openingHours: z.array(z.object({
      day: z.number().int().min(0).max(6),
      open: z.string().regex(HHMM),
      close: z.string().regex(HHMM),
      closed: z.boolean(),
    }).strict()).length(7),
  }).strict(),
  query: empty,
  params: z.object({ id: objectId }).strip(),
});

const serviceBody = z.object({
  name: z.object({
    fr: z.string().trim().min(2).max(80),
    ar: z.string().trim().min(2).max(80),
    en: z.string().trim().min(2).max(80).optional(),
  }).strict(),
  category: z.enum(SERVICE_CATEGORIES),
  description: z.object({
    fr: z.string().trim().max(180).optional().default(''),
    ar: z.string().trim().max(180).optional().default(''),
    en: z.string().trim().max(180).optional().default(''),
  }).strict().optional(),
  section: z.enum(SERVICE_SECTIONS).optional(),
  sortOrder: z.number().int().min(0).max(999).optional(),
  price: z.number().min(0).max(1000),
  priceFrom: z.boolean().optional(),
  unit: z.enum(['', 'piece']).optional(),
  image: z.string().trim().max(80).regex(/^(?:[a-z0-9_]*\.(?:jpg|jpeg|png|webp)|uploads\/[a-f0-9]{32}\.jpg)?$/).optional(),
  durationMin: z.number().int().min(5).max(240),
  isActive: z.boolean(),
}).strict();

const serviceWrite = z.object({
  body: serviceBody,
  query: empty,
  params: empty,
});

const serviceUpdate = z.object({
  body: serviceBody,
  query: empty,
  params: z.object({ id: objectId }).strip(),
});

const adminBookingPatch = z.object({
  body: z.object({
    employeeId: objectId.optional(),
    date: isoDate.optional(),
    startTime: z.string().regex(HHMM).optional(),
    status: z.enum(['confirmed', 'completed', 'cancelled', 'no_show']).optional(),
  }).strict().refine(
    (value) => value.employeeId || value.date || value.startTime || value.status,
    'Nothing to update',
  ),
  query: empty,
  params: z.object({ id: objectId }).strip(),
});

const statsQuery = z.object({
  body: empty,
  params: empty,
  query: z.object({
    from: isoDate.optional(),
    to: isoDate.optional(),
  }).strip(),
});

const walletQuery = z.object({
  body: empty,
  params: empty,
  query: z.object({
    range: z.enum(['today', 'week', 'month', 'day']),
    date: isoDate.optional(),
  }).strip().refine(
    (value) => value.range !== 'day' || value.date,
    'Date is required',
  ),
});

module.exports = {
  availabilityBody,
  timeOffBody,
  idParams,
  categoryParams,
  bookingWindow,
  adminBookingCreate,
  walkInBody,
  statusBody,
  profileBody,
  employeePatch,
  employeeCreate,
  clientCreate,
  clientUpdate,
  employeeList,
  locationBody,
  serviceWrite,
  serviceUpdate,
  adminBookingPatch,
  statsQuery,
  walletQuery,
};
