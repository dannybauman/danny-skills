#!/usr/bin/env bash
# Serves the video and HTML output locally and maps it via Tailscale for instant mobile review.
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PORT="${1:-8085}"
SERVE_DIR="${2:-"$DIR/output"}"

# Check Tailscale
TS_URL=""
if command -v tailscale >/dev/null 2>&1; then
  if tailscale status >/dev/null 2>&1; then
    TS_NAME="$(tailscale status | head -n 1 | awk '{print $2}')"
    # Ensure Tailscale HTTPS proxy is active for this port
    tailscale serve --bg --https "$PORT" "$PORT" >/dev/null 2>&1 || true
    TS_DOMAIN="$(tailscale status --json | grep -o '"DNSName": "[^"]*' | head -n 1 | cut -d'"' -f4 | sed 's/\.$//')"
    if [ -n "$TS_DOMAIN" ]; then
      TS_URL="https://$TS_DOMAIN:$PORT/"
    fi
  fi
fi

echo "=========================================================="
echo " Video Short Stream Server"
echo "=========================================================="
echo " Serving directory: $SERVE_DIR"
echo " Local URL:         http://127.0.0.1:$PORT/"
if [ -n "$TS_URL" ]; then
  echo " Tailscale Mobile:  $TS_URL"
fi
echo "=========================================================="
echo "Press Ctrl+C to stop."

exec python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$SERVE_DIR"
