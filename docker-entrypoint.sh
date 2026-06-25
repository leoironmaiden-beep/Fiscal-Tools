#!/bin/sh
set -eu

: "${DATABASE_URL:=file:/app/db/custom.db}"
export DATABASE_URL

# Garante que o banco SQLite persistente exista no volume antes do Next subir.
# --skip-generate é seguro porque o Prisma Client já foi gerado no build.
if [ "${SKIP_DB_PUSH:-0}" != "1" ]; then
  ./node_modules/.bin/prisma db push --skip-generate
fi

exec "$@"
