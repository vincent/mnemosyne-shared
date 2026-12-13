#!/bin/sh
# MODE=server : sync hub (mnemosyne sync-serve)
# MODE=client : loop `mnemosyne sync` against $REMOTE every $INTERVAL seconds
# Secrets are read from files (Docker secrets): API_KEY_FILE, SYNC_KEY_FILE.
# Syncs a DEDICATED shared-surface DB (/data/shared.db), never a private bank.
set -eu
: "${MODE:?set MODE=server or MODE=client}"
: "${API_KEY_FILE:?set API_KEY_FILE}"
DB="${DB_PATH:-/data/shared.db}"

[ -e "$DB" ] || mnemosyne sync-init --db-path "$DB"

case "$MODE" in
  server)
    exec mnemosyne sync-serve --host "${HOST:-0.0.0.0}" --port "${PORT:-8765}" \
         --db-path "$DB" --api-key-file "$API_KEY_FILE" ${BEHIND_TLS_PROXY:+--behind-tls-proxy}
    ;;
  client)
    : "${REMOTE:?set REMOTE=http://nas:8765}"
    : "${SYNC_KEY_FILE:?set SYNC_KEY_FILE (shared encryption key)}"
    exec mnemosyne sync --remote "$REMOTE" --db-path "$DB" --mode "${SYNC_MODE:-bidirectional}" \
         --api-key-file "$API_KEY_FILE" --encrypt-key-file "$SYNC_KEY_FILE" --interval "${INTERVAL:-900}"
    ;;
  *) echo "MODE must be server or client" >&2; exit 2 ;;
esac
