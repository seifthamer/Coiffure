# Super Barber API

Phase 1: config, models, auth, role middleware, seed, and the JSON error envelope.
Public booking (services, barbers, slots, create, lookup, cancel) is mounted.
Employee and admin routes are not mounted yet.

## Run

MongoDB listening on `127.0.0.1:27017` (local) or a MongoDB Atlas URI.

```bash
cd backend
cp .env.example .env
# Put real JWT secrets and ADMIN_PASSWORD in .env
npm install
npm run seed
npm run dev
```

`npm run dev` starts `http://localhost:4000`. `GET /health` returns `{ ok: true, ... }`.

Seed prints the four location ids. Copy one into `backend/api.http` (`@locationId`) and set `@adminPassword` from your `.env`. The file is a REST Client / Thunder Client collection.

## Auth

| Method | Path | Notes |
|---|---|---|
| POST | `/api/auth/register` | Employee only. `status: pending`. No tokens. |
| POST | `/api/auth/login` | `ACCOUNT_PENDING` or `ACCOUNT_DISABLED` when the password is correct. |
| POST | `/api/auth/refresh` | Rotates the refresh token. |
| POST | `/api/auth/logout` | Body: `{ refreshToken }`. Idempotent. |
| GET | `/api/auth/me` | `Authorization: Bearer <accessToken>` |

Every response is `{ ok, data, error }`. Branch on `error.code`.

Login and register are limited to 10 requests / 15 minutes. Creating or cancelling a public booking is also 10 / 15 minutes. Everything else is 100 / 15 minutes.

## Public booking

| Method | Path | Notes |
|---|---|---|
| GET | `/api/public/locations` | Active salons. |
| GET | `/api/public/services` | Active services. `name` is `{ fr, ar, en }`. |
| GET | `/api/public/locations/:id/employees` | Active barbers at that salon. |
| GET | `/api/public/slots` | Query: `locationId`, `employeeId`, `date`, `serviceIds` (comma-separated). Data is `{ slots: ["10:00"] }`. |
| POST | `/api/public/bookings` | Creates a confirmed app booking. `409 SLOT_TAKEN` when the time is no longer free. |
| GET | `/api/public/bookings/lookup` | Query: `code`, `phone`. Phone must match. |
| POST | `/api/public/bookings/:code/cancel` | Body `{ phone }`. Allowed only when the start is more than 3 hours away (`403 CANCEL_TOO_LATE`). |

Seed creates one active demo barber only when `barber@superbarber.tn` does not already exist: Yassine Trabelsi, password `Barber_2026` (or `DEMO_BARBER_PASSWORD`), first location by name, Monday–Saturday 09:00–13:00 and 14:00–19:00. It does not reset that password or an existing admin password.

Employee and admin routes in Phase 2 will use `requireAuth` and then `requireRole('employee', 'admin')` or `requireRole('admin')`. The API never trusts a `role` or `locationId` sent by the client.

## Manual checks for this phase

1. `npm run seed` prints 4 locations, 10 services, and the admin email.
2. Run it again. It should leave locations and services as they are, and it should not reset the admin password.
3. Register an employee with a seeded location id. Response `201`, `status: "pending"`, no `passwordHash`, no tokens.
4. Login as that employee. `403` and `ACCOUNT_PENDING`.
5. Login as admin. `200` with `accessToken` and `refreshToken`.
6. `GET /api/auth/me` with the access token returns the admin. Without a token: `401`.
7. `POST /api/auth/refresh` returns a new pair. Calling refresh again with the old token returns `REFRESH_REUSED`.
8. Register with `"role": "admin"` returns `400 VALIDATION_ERROR`.
9. A bad JSON body returns `400 INVALID_JSON`.
10. `GET /api/public/locations` returns the active salons. `GET /api/public/services` returns the catalogue.
