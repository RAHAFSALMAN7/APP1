# FieldTrack — production image (Next.js standalone + Prisma)

FROM node:20-alpine AS base
RUN apk add --no-cache libc6-compat openssl
WORKDIR /app

# --- Dependencies ---
FROM base AS deps
COPY package.json package-lock.json ./
COPY prisma ./prisma/
# npm ci fails when lockfile omits Linux-only optional deps (e.g. @emnapi/*)
RUN npm install --no-audit --no-fund

# --- Build ---
FROM base AS builder
COPY --from=deps /app/node_modules ./node_modules
COPY . .

ENV NEXT_TELEMETRY_DISABLED=1
# Prisma client generation (no DB required)
RUN npx prisma generate

# Build-time placeholder (runtime uses compose DATABASE_URL)
ENV DATABASE_URL="postgresql://postgres:postgres@postgres:5432/fieldtrack?schema=public"
RUN npm run build

# --- Production runner ---
FROM base AS runner
WORKDIR /app

ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV PORT=3000
ENV HOSTNAME=0.0.0.0

RUN addgroup --system --gid 1001 nodejs \
  && adduser --system --uid 1001 nextjs

# Next.js projects without a public/ folder still need the directory
RUN mkdir -p ./public
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

# Prisma Client is bundled in Next.js standalone output — no Prisma CLI in runner
# (db push / seed use the "setup" image: docker compose --profile setup run --rm db-setup)

COPY docker-entrypoint.sh /app/docker-entrypoint.sh
COPY scripts/runtime-db-fix.mjs /app/scripts/runtime-db-fix.mjs
RUN chmod +x /app/docker-entrypoint.sh

USER nextjs
EXPOSE 3000

ENTRYPOINT ["/app/docker-entrypoint.sh"]
CMD ["node", "server.js"]

# --- Setup target (schema + seed) ---
FROM builder AS setup
WORKDIR /app
COPY scripts ./scripts
RUN chmod +x scripts/docker-db-init.sh
CMD ["sh", "/app/scripts/docker-db-init.sh"]
