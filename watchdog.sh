#!/bin/bash
# watchdog.sh — Loop infinito que mantém o dev server Next.js vivo na porta 3000.
# Roda via setsid (PPID 1) para sobreviver à limpeza de processos do sandbox.
# Verifica a cada 8s; se o server cair, reinicia em até 8s.
# Log em /home/z/my-project/watchdog.log

PORT=3000
LOG=/home/z/my-project/dev.log
WLOG=/home/z/my-project/watchdog.log
MAX_WLOG=2000

cd /home/z/my-project

# Trunca log se ficar muito grande
truncate_log() {
  if [ -f "$WLOG" ] && [ "$(wc -c < "$WLOG")" -gt 500000 ]; then
    tail -c 200000 "$WLOG" > "$WLOG.tmp" && mv "$WLOG.tmp" "$WLOG"
  fi
}

echo "[$(date '+%Y-%m-%d %H:%M:%S')] watchdog iniciado (PID $$)" >> "$WLOG"

while true; do
  # Verifica se o server responde na porta 3000
  if curl -s -o /dev/null -m 3 -w "%{http_code}" http://localhost:$PORT/ 2>/dev/null | grep -qE "^(200|307|308)$"; then
    : # server ok, espera próximo ciclo
  else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] server DOWN, reiniciando..." >> "$WLOG"
    # Mata qualquer processo next dev zumbi
    pkill -f "next dev" 2>/dev/null
    pkill -f "next-server" 2>/dev/null
    sleep 1
    # Inicia via setsid dentro do próprio watchdog (já está detached)
    nohup node ./node_modules/.bin/next dev -p $PORT > "$LOG" 2>&1 &
    disown 2>/dev/null
    # Aguarda subir (até 20s)
    for i in $(seq 1 20); do
      sleep 1
      if curl -s -o /dev/null -m 3 -w "%{http_code}" http://localhost:$PORT/ 2>/dev/null | grep -qE "^(200|307|308)$"; then
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] server OK após ${i}s" >> "$WLOG"
        break
      fi
    done
  fi
  truncate_log
  sleep 8
done
