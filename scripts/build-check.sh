#!/usr/bin/env bash
# build-check.sh - Validate Next.js build pipeline
# Usage: ./scripts/build-check.sh [--install|--lint|--build|--all]
#
# Optional steps to run. Default: all steps.

set -euo pipefail

MODE="${1:---all}"
EXIT_CODE=0

echo "=== ClipStamper Build Check ==="

case "$MODE" in
  --install|-i)
    echo "Step 1: Checking dependencies..."
    if [ -f "node_modules/.package-lock.json" ] || [ -d "node_modules" ]; then
      echo "  node_modules exists"
    else
      echo "  Running npm install..."
      npm install
    fi
    ;;
  --lint|-l)
    echo "Step 2: Running linter..."
    npm run lint 2>&1 || { echo "  Lint found issues"; EXIT_CODE=1; }
    ;;
  --build|-b)
    echo "Step 3: Running build..."
    npm run build 2>&1 || { echo "  Build failed"; EXIT_CODE=1; }
    ;;
  --all|-a)
    echo "Step 1: Checking dependencies..."
    if [ ! -d "node_modules" ]; then
      echo "  Installing dependencies..."
      npm install
    fi
    echo "Step 2: Running linter..."
    npm run lint 2>&1 || { echo "  Lint found issues"; }
    echo "Step 3: Running build..."
    npm run build 2>&1 || { echo "  Build failed"; EXIT_CODE=1; }
    echo "Step 4: Checking TypeScript..."
    npx tsc --noEmit 2>&1 || { echo "  TypeScript errors found"; EXIT_CODE=1; }
    ;;
  *)
    echo "Usage: $0 [--install|--lint|--build|--all]"
    exit 1
    ;;
esac

if [ "$EXIT_CODE" -eq 0 ]; then
  echo "=== Build check passed ==="
else
  echo "=== Build check failed ==="
fi
exit $EXIT_CODE
