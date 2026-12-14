const path = require('path');
const dotenv = require('dotenv');
const { z } = require('zod');

dotenv.config({ path: path.resolve(__dirname, '../../.env') });

if (!String(process.env.MONGODB_URI || '').trim()) {
  console.error('MONGODB_URI is missing. Set it in backend/.env (see .env.example).');
  console.error('Use a mongodb:// or mongodb+srv:// connection string.');
  process.exit(1);
}

const schema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().int().positive().default(4000),
  MONGODB_URI: z.string().min(1),
  JWT_ACCESS_SECRET: z.string().min(16),
  JWT_REFRESH_SECRET: z.string().min(16),
  ACCESS_TTL: z.string().regex(/^\d+(ms|s|m|h|d)$/).default('15m'),
  REFRESH_TTL: z.string().regex(/^\d+(ms|s|m|h|d)$/).default('30d'),
  CORS_ORIGINS: z.string().default(''),
  ADMIN_EMAIL: z.string().trim().email().default('admin@superbarber.tn'),
});

const parsed = schema.safeParse(process.env);

if (!parsed.success) {
  console.error('Invalid environment. Check backend/.env against .env.example.');
  console.error(parsed.error.flatten().fieldErrors);
  process.exit(1);
}

const data = parsed.data;

function parseCorsOrigins(value) {
  const items = String(value || '')
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean);
  if (items.includes('*')) return '*';
  return items;
}

module.exports = {
  nodeEnv: data.NODE_ENV,
  port: data.PORT,
  mongoUri: data.MONGODB_URI,
  jwtAccessSecret: data.JWT_ACCESS_SECRET,
  jwtRefreshSecret: data.JWT_REFRESH_SECRET,
  accessTtl: data.ACCESS_TTL,
  refreshTtl: data.REFRESH_TTL,
  corsOrigins: parseCorsOrigins(data.CORS_ORIGINS),
  adminEmail: data.ADMIN_EMAIL.toLowerCase(),
  googleClientId: String(process.env.GOOGLE_CLIENT_ID || '').trim(),
  appleClientId: String(process.env.APPLE_CLIENT_ID || 'tn.superbarber.superBarber').trim(),
  isProd: data.NODE_ENV === 'production',
};
