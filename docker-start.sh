#!/usr/bin/env bash
# Fail closed: never serve the UI (which can spend API keys) without a login.
set -euo pipefail
if [ -z "${CAESAR_PASSWORD:-${DEMO_PASSWORD:-}}" ]; then
  echo "Refusing to start: set CAESAR_PASSWORD in the service variables." >&2
  exit 1
fi
cd /app/web_server
export UI_PORT="${PORT:-3000}"
exec ./launch.sh
