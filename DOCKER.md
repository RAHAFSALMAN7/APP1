# FieldTrack — Docker Guide

Run the full stack (PostgreSQL + Next.js app) with Docker Compose.

## Quick start (production containers)

### 1. Environment file

```bash
cp .env.docker.example .env
# Edit secrets if needed (NFC_SECRET_KEY, JWT_SECRET — min 32 chars)
```

### 2. Build and start

```bash
docker compose up -d --build
```

Or:

```bash
npm run docker:up
```

On every start, the **`db-init`** service runs `prisma db push` and creates/updates tables **before** the app container starts. You should not see `table public.users does not exist` after this.

### 3. Demo users + NFC URL (first time only)

Tables exist after step 2, but you still need seed data to log in:

```bash
docker compose --profile setup run --rm db-setup
```

Or:

```bash
npm run docker:setup
```

This loads demo manager/admin accounts (from `.env`) and prints the NFC tap URL.

### 4. Open the app

- App: http://localhost:3000
- Health: http://localhost:3000/api/health
- Login: `manager@fieldtrack.demo` / `manager123`

### 5. View logs

```bash
docker compose logs -f app
# or
npm run docker:logs
```

### 6. Stop

```bash
docker compose down
```

## Files explained

| File | Purpose |
|------|---------|
| `Dockerfile` | Multi-stage build: deps → build Next.js → small production image |
| `docker-entrypoint.sh` | Waits for DB, runs `prisma db push`, starts Node server |
| `docker-compose.postgres.yml` | Shared PostgreSQL (included by other files) |
| `docker-compose.yml` | Production: `postgres` + `app` |
| `docker-compose.dev.yml` | Development: `postgres` + `app-dev` (hot reload) |
| `.dockerignore` | Keeps image small (no node_modules from host) |
| `.env.docker.example` | Template env vars for Compose |

## Architecture

```
┌─────────────────────────────────────────┐
│  docker compose                          │
│  ┌──────────────┐    ┌─────────────────┐ │
│  │  postgres    │◄───│  app (Next.js)  │ │
│  │  :5432       │    │  :3000          │ │
│  └──────────────┘    └─────────────────┘ │
└─────────────────────────────────────────┘
```

Inside Docker, `DATABASE_URL` uses host `postgres` (service name), not `localhost`.

## Development with Docker (database only)

Many developers run only Postgres in Docker and the app on the host:

```bash
npm run db:up
npm run db:push
npm run db:seed
npm run dev
```

## Development app inside Docker (hot reload)

Use **one command** — Postgres is included automatically via `docker-compose.dev.yml`:

```bash
npm run docker:dev
```

Equivalent:

```bash
docker compose -f docker-compose.dev.yml up --build
```

Other dev commands:

```bash
npm run docker:dev:down    # stop dev stack
npm run docker:dev:logs    # follow app-dev logs
npm run docker:dev:seed    # first time: schema + demo data
```

The dev app connects to Postgres at hostname `postgres` on the Docker network.

**Avoid** the old two-file command unless you know you need it:

```bash
# not required anymore
docker compose -f docker-compose.yml -f docker-compose.dev.yml up --build
```

## Rebuild after code changes

```bash
docker compose up -d --build app
```

## Troubleshooting

**App exits / unhealthy**
- Check logs: `docker compose logs app`
- Ensure `.env` exists with `NFC_SECRET_KEY` and `JWT_SECRET`

**Database connection refused**
- Wait for postgres healthy: `docker compose ps`
- Run setup profile: `npm run docker:setup`

**`The table public.users does not exist`**
- Run: `docker compose up -d --build` (runs **db-init** automatically)

**`Invalid email or password` (admin@fieldtrack.demo / admin123)**
- Tables exist but **no users were seeded**. Redeploy or run:
  ```bash
  docker compose up -d --build
  ```
  **db-init** now seeds demo accounts automatically when the `users` table is empty.
- Or force re-seed: `npm run docker:setup`

**Postgres logs: `password authentication failed for user "postgres"`**

Compose now runs **`db-credential-sync`** before the app — it resets the Postgres user password to match `POSTGRES_PASSWORD` in your env.

```bash
npm run docker:fix-db
# or
docker compose up -d postgres
docker compose up db-credential-sync
docker compose up -d --build
```

In **Dokploy**, set these env vars (same password everywhere):

```env
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres
POSTGRES_DB=fieldtrack
```

Do **not** set `DATABASE_URL` to `localhost` in Dokploy — compose injects `postgresql://...@postgres:5432/...` for containers.

If sync still fails, reset the volume:

```bash
npm run docker:reset-db
```

**Port 3000 already in use**
- Stop local `npm run dev` or change ports in `docker-compose.yml`:
  `"3001:3000"`

**Prisma errors on Alpine**
- Dockerfile installs `openssl` for Prisma engines

**App container `restarting` / `Cannot find module 'effect'`**
- The production app image does **not** run Prisma CLI on startup (too many deps). Pull latest `Dockerfile` + `docker-entrypoint.sh`, redeploy — app should stay **running**.

**`The table public.users does not exist` (Dokploy / production)**
- After app is **running**, seed once on the server (SSH):

```bash
cd /etc/dokploy/compose/fieldtrack-fieldtrack-l7qkjb/code
docker compose -p fieldtrack-fieldtrack-l7qkjb -f docker-compose.yml --profile setup run --rm db-setup
```

Or: `sh scripts/dokploy-db-setup.sh fieldtrack-fieldtrack-l7qkjb`

## Production notes

- Change all secrets in `.env` before deploying
- Set `NEXT_PUBLIC_APP_URL` to your real domain (for NFC card URLs)
- Use managed PostgreSQL in production; point `DATABASE_URL` to it
- Consider `prisma migrate deploy` instead of `db push` for production schema changes
