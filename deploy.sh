#!/bin/bash
# deploy.sh — Build de produção + start standalone server
# Uso: bash deploy.sh
# O servidor de produção sobrevive entre comandos bash (setsid detach).

set -euo pipefail
PROJECT=/home/z/my-project
PORT=3000
LOG="$PROJECT/server.log"

echo "[deploy] ─── Fiscal Tocmix Production Deploy ───"
echo "[deploy] $(date)"

# 1. Kill existing servers (dev or prod) on the port
if ss -tlnp 2>/dev/null | grep -q ":$PORT "; then
  echo "[deploy] Killing existing server on port $PORT..."
  pkill -f "next.*-p $PORT" 2>/dev/null || true
  fuser -k $PORT/tcp 2>/dev/null || true
  sleep 2
fi

# 2. Generate Prisma client (if possible)
echo "[deploy] Generating Prisma client..."
cd "$PROJECT"
timeout 60 npx prisma generate 2>&1 | tail -5 || echo "[deploy] WARNING: prisma generate failed (non-critical, db.ts handles gracefully)"

# 3. Build
echo "[deploy] Building production bundle..."
node ./node_modules/.bin/next build 2>&1 | tail -30
BUILD_EXIT=$?
if [ $BUILD_EXIT -ne 0 ]; then
  echo "[deploy] ❌ BUILD FAILED (exit $BUILD_EXIT)"
  exit 1
fi
echo "[deploy] ✓ Build successful"

# 4. Copy static assets to standalone
echo "[deploy] Copying static assets..."
cp -r "$PROJECT/.next/static" "$PROJECT/.next/standalone/.next/"
cp -r "$PROJECT/public" "$PROJECT/.next/standalone/"
echo "[deploy] ✓ Assets copied"

# 5. Start standalone server (setsid = persistent, survives sandbox cleanup)
echo "[deploy] Starting production server on port $PORT..."
setsid bash -c "NODE_ENV=production node $PROJECT/.next/standalone/server.js -p $PORT > $LOG 2>&1 &" < /dev/null > /dev/null 2>&1
disown 2>/dev/null

# 6. Wait and health check
sleep 4
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -m 5 "http://localhost:$PORT/" 2>/dev/null || echo "000")
if [ "$HTTP_CODE" = "200" ]; then
  echo "[deploy] ✓ Server up — HTTP $HTTP_CODE"
  echo "[deploy] ─── Deploy Complete ───"
else
  echo "[deploy] ❌ Server not responding (HTTP $HTTP_CODE)"
  echo "[deploy] Last log lines:"
  tail -10 "$LOG"
  exit 1
fi
