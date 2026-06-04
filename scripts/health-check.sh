#!/usr/bin/env bash
# health-check.sh - Check application health and environment
# Usage: ./scripts/health-check.sh [--env|--port|--all]
#
# Verifies environment variables, available ports, and config.

set -euo pipefail

MODE="${1:---all}"
EXIT_CODE=0

echo "=== ClipStamper Health Check ==="

case "$MODE" in
  --env|-e)
    echo "Checking environment variables..."
    for var in AUTH_SECRET AUTH_URL DATABASE_URL; do
      if [ -z "${!var:-}" ]; then
        echo "  MISSING: $var"
        EXIT_CODE=1
      else
        val="${!var}"
        echo "  OK: $var=${val:0:20}..."
      fi
    done
    ;;
  --port|-p)
    echo "Checking port availability..."
    for port in 3000 3001 3002; do
      if ss -tlnp | grep -q ":$port "; then
        echo "  IN USE: port $port"
      else
        echo "  FREE: port $port"
      fi
    done
    ;;
  --config|-c)
    echo "Checking configuration..."
    if [ -f ".env.local" ]; then
      echo "  .env.local: present"
    else
      echo "  WARNING: .env.local not found"
    fi
    if [ -f "next.config.ts" ] || [ -f "next.config.js" ] || [ -f "next.config.mjs" ]; then
      echo "  next.config: present"
    fi
    if [ -f "tsconfig.json" ]; then
      echo "  tsconfig.json: present"
    fi
    echo "  Node version: $(node -v 2>/dev/null || echo 'not found')"
    echo "  NPM version: $(npm -v 2>/dev/null || echo 'not found')"
    ;;
  --all|-a)
    $0 --env || EXIT_CODE=1
    echo ""
    $0 --port || true
    echo ""
    $0 --config || EXIT_CODE=1
    ;;
  *)
    echo "Usage: $0 [--env|--port|--config|--all]"
    exit 1
    ;;
esac

echo ""
if [ "$EXIT_CODE" -eq 0 ]; then
  echo "=== All health checks passed ==="
else
  echo "=== Some health checks failed ==="
fi
exit $EXIT_CODE
