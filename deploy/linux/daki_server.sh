#!/usr/bin/env bash
# Managed by systemd. No eval or shell-split environment expansion is used.
set -uo pipefail

fail() {
  printf 'IONFALL launcher: %s\n' "$*" >&2
  exit 64
}

SERVER_DIR="${IONFALL_SERVER_DIR:-/opt/ionfall/server}"
SERVER_BIN="${IONFALL_SERVER_BIN:-$SERVER_DIR/ionfall_server.x86_64}"
PORT="${IONFALL_PORT:-47710}"
MAP="${IONFALL_MAP:-station}"
MODE="${IONFALL_MODE:-ffa}"
BOTS="${IONFALL_BOTS:-0}"
BOT_DIFFICULTY="${IONFALL_BOT_DIFFICULTY:-normal}"
SERVER_NAME="${IONFALL_SERVER_NAME:-IONFALL Dedicated Server}"
STATUS_INTERVAL="${IONFALL_STATUS_INTERVAL:-10}"
STOP_FILE="${IONFALL_STOP_FILE:-${RUNTIME_DIRECTORY:-/run/ionfall}/stop-${PORT}}"

[[ "$PORT" =~ ^[0-9]+$ ]] || fail "IONFALL_PORT must be an integer"
[[ "$BOTS" =~ ^[0-9]+$ ]] || fail "IONFALL_BOTS must be an integer"
(( ${#PORT} <= 5 )) || fail "IONFALL_PORT is too long"
(( ${#BOTS} <= 2 )) || fail "IONFALL_BOTS is too long"
PORT_NUMBER=$((10#$PORT))
BOT_COUNT=$((10#$BOTS))
(( PORT_NUMBER >= 1024 && PORT_NUMBER <= 65535 )) || fail "IONFALL_PORT must be between 1024 and 65535"
(( BOT_COUNT <= 15 )) || fail "IONFALL_BOTS must not exceed 15"
[[ "$STATUS_INTERVAL" =~ ^[0-9]+([.][0-9]+)?$ ]] || fail "IONFALL_STATUS_INTERVAL must be numeric"

case "$MAP" in
  station|spire|foundry|airport) ;;
  *) fail "unsupported map: $MAP" ;;
esac
case "$MODE" in
  ffa|tdm|ctf|waves) ;;
  *) fail "unsupported mode: $MODE" ;;
esac
case "$BOT_DIFFICULTY" in
  easy|normal|hard|insane) ;;
  *) fail "unsupported bot difficulty: $BOT_DIFFICULTY" ;;
esac

[[ -x "$SERVER_BIN" ]] || fail "server executable missing or not executable: $SERVER_BIN"
SERVER_PCK="${SERVER_BIN%.*}.pck"
[[ -s "$SERVER_PCK" ]] || fail "server PCK missing: $SERVER_PCK"

mkdir -p "$(dirname "$STOP_FILE")" || fail "cannot create stop-file directory"
rm -f "$STOP_FILE" || fail "cannot remove stale stop file"

STOP_REQUESTED=0
SERVER_PID=""
request_stop() {
  if (( STOP_REQUESTED == 0 )); then
    STOP_REQUESTED=1
    if [[ -n "$SERVER_PID" ]]; then
      printf 'IONFALL launcher: requesting graceful server shutdown\n' >&2
      : > "$STOP_FILE"
    fi
  fi
}
trap request_stop TERM INT

printf 'IONFALL launcher: starting map=%s mode=%s port=%s bots=%s\n' "$MAP" "$MODE" "$PORT_NUMBER" "$BOT_COUNT" >&2
"$SERVER_BIN" --headless -- \
  --server \
  --port "$PORT_NUMBER" \
  --map "$MAP" \
  --mode "$MODE" \
  --bots "$BOT_COUNT" \
  --bot-difficulty "$BOT_DIFFICULTY" \
  --name "$SERVER_NAME" \
  --status-interval "$STATUS_INTERVAL" \
  --no-discovery \
  --stop-file "$STOP_FILE" &
SERVER_PID=$!

# A signal may arrive between trap installation and child PID assignment.
if (( STOP_REQUESTED != 0 )); then
  printf 'IONFALL launcher: applying pending graceful shutdown\n' >&2
  : > "$STOP_FILE"
fi

EXIT_STATUS=0
while true; do
  if wait "$SERVER_PID"; then
    EXIT_STATUS=0
    break
  else
    EXIT_STATUS=$?
    if kill -0 "$SERVER_PID" 2>/dev/null; then
      # wait was interrupted by a signal; let the stop-file path finish.
      sleep 0.1
      continue
    fi
    break
  fi
done

trap - TERM INT
rm -f "$STOP_FILE"
printf 'IONFALL launcher: server exited with status %d\n' "$EXIT_STATUS" >&2
exit "$EXIT_STATUS"
