# FieldTrack

NFC-based field sales attendance and territory control system for FMCG / F&B field teams.

**Full learning guide (what / how / why):** [FIELDTRACK_COMPLETE_GUIDE.txt](./FIELDTRACK_COMPLETE_GUIDE.txt)

## Stack

- **Next.js 14** (App Router) + TypeScript + Tailwind CSS
- **PostgreSQL** + **Prisma ORM**
- **Leaflet** + OpenStreetMap (Phases 5–6)
- **JWT** manager auth (Phase 4)
- **HMAC-SHA256** NFC tokens (`src/lib/nfc.ts`)

## Quick start

### 1. Install dependencies

```bash
npm install
```

### 2. Configure environment

```bash
cp .env.example .env
# Edit DATABASE_URL and secrets (a .env is included for local Docker)
```

### 3. Database & app

**Option A — Full stack in Docker (app + PostgreSQL)**

```bash
cp .env.docker.example .env   # if you don't have .env yet
npm run docker:up             # build & start postgres + app on :3000
npm run docker:setup          # first time: schema + demo data + NFC URL
```

See **[DOCKER.md](./DOCKER.md)** for details and troubleshooting.

**Option A2 — Docker dev (hot reload, recommended for coding)**

```bash
cp .env.docker.example .env   # if needed
npm run docker:dev            # Postgres + Next.js dev on :3000
npm run docker:dev:seed       # first time only
```

**Option B — Docker Postgres only (app on host)**

```bash
npm run db:up        # start PostgreSQL on port 5432
npm run db:push      # apply schema
npm run db:seed      # demo data + NFC tap URL
npm run dev
```

**Option C — Railway / Supabase**

Put your hosted `DATABASE_URL` in `.env`, then run `npm run db:push` and `npm run db:seed`.

### 4. Run dev server

```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000). Health check: [http://localhost:3000/api/health](http://localhost:3000/api/health).

### Troubleshooting: `Cannot find module './XX.js'`

This means the `.next` cache is stale (common after adding Leaflet or running `build` while `dev` is active).

```bash
# 1. Stop dev server (Ctrl+C)
# 2. Clean and restart:
npm run dev:clean
```

Or manually: `npm run clean && npm run dev`. Use **only one** `npm run dev` at a time.

After seeding, open the printed **`nfcTapUrl`** on your phone to test check-in/out (requires GPS permission).

### Attendance APIs (Phase 3)

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/v1/attendance/tap` | Auto check-in or check-out (NFC page) |
| POST | `/api/v1/attendance/checkin` | Force check-in |
| POST | `/api/v1/attendance/checkout` | Force check-out |

Body: `{ "token", "latitude", "longitude", "accuracy?" }`

### Auth APIs (Phase 4)

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/v1/auth/login` | Email + password → httpOnly JWT cookie |
| POST | `/api/v1/auth/logout` | Clear session |
| GET | `/api/v1/auth/me` | Current user (cookie or Bearer token) |
| POST | `/api/v1/auth/refresh` | Re-issue JWT |

Protected routes: `/dashboard/*`, `/admin/*` (admin role only).

### Location pings & heat map (Phase 6)

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/v1/attendance/ping` | GPS ping while checked in (NFC token) |
| GET | `/api/v1/dashboard/heatmap` | Ping density for map (`from`, `to`, `employee_id`) |

After check-in, keep the NFC tap page open for automatic pings every 10 minutes.
Re-run `npm run db:seed` to load 40 demo pings for the heat map.

### Alerts (Phase 7)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/alerts?acknowledged=false` | List alerts (`true`, `false`, `all`) |
| PATCH | `/api/v1/alerts/:id/acknowledge` | Mark alert acknowledged |

Alerts are created automatically for: outside territory (tap/ping), duplicate check-in, low GPS accuracy, suspected GPS spoofing.

### Attendance history & export (Phase 8)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/attendance/history` | Paginated history (`from`, `to`, `employee_id`, `status`, `type`, `page`) |
| GET | `/api/v1/attendance/export?format=csv` | Download CSV report |
| GET | `/api/v1/attendance/export?format=xlsx` | Download Excel (.xlsx) report |

Dashboard: `/dashboard/attendance`

### Admin panel (Phase 9) — admin role only

| Route | Purpose |
|-------|---------|
| `/admin/employees` | Create & manage employees |
| `/admin/territories` | Draw polygon geofences on map |
| `/admin/nfc` | Issue tap URLs, deactivate cards |

Login: `admin@fieldtrack.demo` / `admin123`

## Project status

All **10 phases** are complete. See [PHASES.md](./PHASES.md).

| Doc | Purpose |
|-----|---------|
| [DEPLOYMENT.md](./DEPLOYMENT.md) | Vercel + Railway production deploy |
| [TESTING.md](./TESTING.md) | Manual QA checklist + load test |

```bash
npm run verify:core   # Unit checks (geofence, NFC)
npm run verify:env    # Validate .env secrets
npm run load-test     # 50 concurrent taps (dev server running)
```

## Demo accounts (after seed)

| Role    | Email                     | Password    |
|---------|---------------------------|-------------|
| Manager | manager@fieldtrack.demo   | manager123  |
| Admin   | admin@fieldtrack.demo     | admin123    |

## Core libraries (Phase 2)

| Module | Purpose |
|--------|---------|
| `src/lib/geofence.ts` | Point-in-polygon, distance, speed |
| `src/lib/nfc.ts` | HMAC token generate/verify/issue |
| `src/lib/fraud.ts` | GPS accuracy, emulator, speed checks |
| `src/lib/constants.ts` | Standard reject reason strings |

```bash
npm run verify:core   # Run geofence + NFC unit checks (no DB)
```

**NFC validate API:** `GET /api/v1/nfc/validate/:token`

## Project structure

```
prisma/
  schema.prisma    # Full multi-tenant schema
  seed.ts          # Demo data + NFC tap URL
src/
  app/             # Pages & API routes
  lib/             # db, env, geofence, nfc, fraud
  types/           # GeoJSON, API, attendance types
scripts/
  verify-core-libs.ts
```
