#!/bin/sh
set -e

echo "FieldTrack: applying runtime database fixes (if needed)..."
if [ -f /app/scripts/runtime-db-fix.mjs ]; then
  node /app/scripts/runtime-db-fix.mjs || echo "FieldTrack: runtime-db-fix skipped or failed"
fi

echo "FieldTrack: starting application on port ${PORT:-3000}"
exec "$@"
