#!/usr/bin/env bash
# Let friends open share links from anywhere, without putting the whole app online.
#   localhost:8501  your normal screen, reachable only from this computer
#   localhost:8502  friends-only screen (SHARE_ONLY=1), the only thing ngrok makes public
# Usage (from bill-splitter/, backend already running on :8000):  scripts/share.sh
# Stop with Ctrl-C; everything it started closes too. Needs ngrok with an account configured.
set -euo pipefail
cd "$(dirname "$0")/.."

PIDS=()
cleanup() { for pid in ${PIDS[@]+"${PIDS[@]}"}; do kill "$pid" 2>/dev/null || true; done; }
trap cleanup EXIT
trap 'exit 130' INT TERM

for port in 8501 8502; do
  if curl -s -o /dev/null "http://localhost:$port"; then
    echo "Port $port is already in use. Stop that screen first, then run this again."; exit 1
  fi
done

SHARE_ONLY=1 .venv/bin/streamlit run frontend/app.py --server.port 8502 --server.address localhost \
  --server.headless true > /tmp/bill-splitter-friends.log 2>&1 &
FRIENDS=$!; PIDS+=("$FRIENDS")
READY=""
for _ in $(seq 1 30); do
  kill -0 "$FRIENDS" 2>/dev/null || break
  curl -sf -o /dev/null http://localhost:8502/_stcore/health && { READY=1; break; }
  sleep 1
done
[ -n "$READY" ] || { echo "The friends-only screen did not start; see /tmp/bill-splitter-friends.log"; exit 1; }

ngrok http 8502 --log=stdout > /tmp/bill-splitter-ngrok.log 2>&1 &
PIDS+=("$!")
URL=""
for _ in $(seq 1 20); do
  URL=$(curl -s localhost:4040/api/tunnels | .venv/bin/python -c "import json,sys; t=json.load(sys.stdin)['tunnels']; print(next(x['public_url'] for x in t if x['public_url'].startswith('https') and x['config']['addr'].endswith(':8502')))" 2>/dev/null || true)
  [ -n "$URL" ] && break
  sleep 1
done
[ -n "$URL" ] || { echo "ngrok did not start; see /tmp/bill-splitter-ngrok.log"; exit 1; }

echo "Your screen:     http://localhost:8501"
echo "Public address:  $URL   (friends-only; share links and QR codes use it)"
APP_URL="$URL" SHARE_ONLY=0 .venv/bin/streamlit run frontend/app.py --server.port 8501 --server.address localhost
