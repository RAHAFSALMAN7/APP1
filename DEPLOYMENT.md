# FieldTrack — Deployment Guide

## Architecture

| Layer | Recommended | Notes |
|-------|-------------|--------|
| App (Next.js 14) | [Vercel](https://vercel.com) | Frontend + API routes |
| PostgreSQL | [Railway](https://railway.app) or [Supabase](https://supabase.com) | `DATABASE_URL` |
| NFC / public URL | Custom domain | Set `NEXT_PUBLIC_APP_URL` |

## 1. Database (Railway example)

1. Create a PostgreSQL service on Railway.
2. Copy the connection string → `DATABASE_URL` in Vercel env.
3. From your machine (with env pointing to production DB):

```bash
npm run db:push
npm run db:seed   # optional demo data — skip in production
```

For production, create real admin users instead of seed passwords.

## 2. Environment variables (Vercel)

Set these in **Project → Settings → Environment Variables**:

| Variable | Required | Example |
|----------|----------|---------|
| `DATABASE_URL` | Yes | `postgresql://...` |
| `NFC_SECRET_KEY` | Yes | 32+ random chars |
| `JWT_SECRET` | Yes | 32+ random chars |
| `JWT_EXPIRES_IN` | No | `8h` |
| `NEXT_PUBLIC_APP_URL` | Yes | `https://app.yourdomain.com` |
| `NEXT_PUBLIC_MAP_TILE_URL` | No | OpenStreetMap tiles URL |
| `GPS_MAX_ACCURACY_METERS` | No | `500` |
| `MAX_SPEED_KMH` | No | `200` |
| `FRAUD_REJECT_IMPOSSIBLE_SPEED` | No | `true` |

**Never** commit `.env` to git. Rotate `NFC_SECRET_KEY` if tokens are compromised.

### Dokploy / HTTP (sslip.io without HTTPS)

If login succeeds but you stay on `/login?redirect=/dashboard`, the session cookie was not stored.

Set in Dokploy env:

```env
NEXT_PUBLIC_APP_URL=http://fieldtrack-your-host.sslip.io
COOKIE_SECURE=false
```

Use `http://` in `NEXT_PUBLIC_APP_URL` when the site is not served over HTTPS. After enabling TLS, switch to `https://` (or remove `COOKIE_SECURE=false`).

Redeploy the app container after changing env vars.

### GPS / NFC tap requires HTTPS

Chrome, Safari, and Android **block Location on HTTP** (except `localhost`). Your sslip.io site on `http://` cannot use GPS — site settings will show Location as **“Blocked to protect your privacy”** and you cannot change it to Allow.

**Production fix (required for field employees):**

1. In **Dokploy**, open your project → **Domains** (or Traefik / reverse proxy).
2. Add your domain and enable **Let’s Encrypt / HTTPS**.
3. Update env:
   ```env
   NEXT_PUBLIC_APP_URL=https://fieldtrack-fieldtrack-l7qkjb-ec0806-72-61-84-198.sslip.io
   ```
   Remove `COOKIE_SECURE=false` (or set `COOKIE_SECURE=true`).
4. Redeploy. Open the **`https://`** URL on phones for NFC tap.

**Dev-only workaround (your PC, not for staff):** Chrome → `chrome://flags/#unsafely-treat-insecure-origin-as-secure` → add your `http://...sslip.io` URL → Relaunch. This does not apply to employee phones.

## 3. Deploy to Vercel

```bash
npm i -g vercel
vercel login
vercel --prod
```

Or connect the GitHub repo in the Vercel dashboard.

**Build settings**

- Build command: `npm run build`
- Output: Next.js (default)
- Install command: `npm install` (runs `prisma generate` via postinstall)

## 4. Post-deploy checklist

- [ ] `GET /api/health` returns `"database": "connected"`
- [ ] Manager login works
- [ ] NFC tap URL uses production `NEXT_PUBLIC_APP_URL`
- [ ] Write NFC URLs to physical NTAG213 cards (NFC Tools app)
- [ ] Test check-in outdoors on mobile data (not office Wi‑Fi only)

## 5. Estimated monthly cost (Phase 1 scale)

| Service | Cost |
|---------|------|
| Vercel Pro (optional) | $0–20 |
| Railway Postgres | $5–20 |
| Domain | ~$10/year |

~SAR 100–180/month for up to ~500 field employees (per spec).

## 6. Docker (local / self-host)

```bash
npm run db:up
cp .env.example .env
npm run db:push && npm run db:seed
npm run build && npm start
```

App listens on port 3000.
