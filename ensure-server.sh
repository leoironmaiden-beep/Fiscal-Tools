#!/bin/bash
# ensure-server.sh — Garante que o Fiscal Tocmix está respondendo na porta 3000
# Estratégia: tenta produção (standalone) primeiro, depois dev server como fallback.
# Usa setsid para persistência (sobrevive à limpeza do sandbox entre comandos bash).

PROJECT=/home/z/my-project
PORT=3000
DEV_LOG="$PROJECT/dev.log"
SERVER_LOG="$PROJECT/server.log"

check_alive() {
  curl -s -o /dev/null -m 3 "http://localhost:$PORT/" 2>/dev/null
}

if check_alive; then
  echo "[$(date)] Server already running (HTTP 200)" >> /tmp/server-watchdog.log
  exit 0
fi

echo "[$(date)] Server not running, starting..." >> /tmp/server-watchdog.log
cd "$PROJECT"

# Prefer production standalone if it exists
if [ -f "$PROJECT/.next/standalone/server.js" ]; then
  echo "[$(date)] Starting production standalone server..." >> /tmp/server-watchdog.log
  setsid bash -c "NODE_ENV=production node $PROJECT/.next/standalone/server.js -p $PORT > $SERVER_LOG 2>&1 &" < /dev/null > /dev/null 2>&1
  disown 2>/dev/null
  sleep 4
  if check_alive; then
    echo "[$(date)] Production server started OK" >> /tmp/server-watchdog.log
    exit 0
  fi
  echo "[$(date)] Production server failed, trying dev..." >> /tmp/server-watchdog.log
fi

# Fallback: dev server
echo "[$(date)] Starting dev server..." >> /tmp/server-watchdog.log
setsid bash -c "node $PROJECT/node_modules/.bin/next dev -p $PORT > $DEV_LOG 2>&1 &" < /dev/null > /dev/null 2>&1
disown 2>/dev/null
sleep 8
if check_alive; then
  echo "[$(date)] Dev server started OK" >> /tmp/server-watchdog.log
  exit 0
fi

echo "[$(date)] ❌ Both production and dev failed to start" >> /tmp/server-watchdog.log
exit 1
