#!/usr/bin/env bash
# lint-check.sh - Unified linting and code quality check
# Usage: ./scripts/lint-check.sh [--eslint|--ts|--prettier|--all]
#
# Runs ESLint, TypeScript checks, and style checks.

set -euo pipefail

MODE="${1:---all}"
EXIT_CODE=0

echo "=== ClipStamper Lint Check ==="

case "$MODE" in
  --eslint|-e)
    echo "Running ESLint..."
    npx eslint . --ext .ts,.tsx,.js,.jsx 2>&1 || { echo "ESLint found issues"; EXIT_CODE=1; }
    ;;
  --ts|-t)
    echo "Running TypeScript check..."
    npx tsc --noEmit --pretty 2>&1 || { echo "TypeScript found errors"; EXIT_CODE=1; }
    ;;
  --prettier|-p)
    echo "Running Prettier check..."
    npx prettier --check "src/**/*.{ts,tsx,js,jsx,css}" 2>&1 || { echo "Prettier found formatting issues"; EXIT_CODE=1; }
    ;;
  --all|-a)
    echo "1. TypeScript check..."
    npx tsc --noEmit --pretty 2>&1 || { echo "TypeScript errors found"; EXIT_CODE=1; }
    echo ""
    echo "2. ESLint check..."
    npx eslint . --ext .ts,.tsx,.js,.jsx 2>&1 || { echo "ESLint issues found"; EXIT_CODE=1; }
    echo ""
    echo "3. File naming convention check..."
    bad_files=$(find src -name "*.tsx" -o -name "*.ts" | grep -E '[A-Z_]' | grep -v '\.d\.ts$' | head -10)
    if [ -n "$bad_files" ]; then
      echo "WARNING: Files with unconventional names:"
      echo "$bad_files"
    fi
    echo ""
    echo "4. Check for console.log in source..."
    console_logs=$(grep -rn "console\.\blog\b" src/ --include="*.ts" --include="*.tsx" 2>/dev/null | grep -v "//.*console" | head -10)
    if [ -n "$console_logs" ]; then
      echo "WARNING: console.log statements found:"
      echo "$console_logs"
    fi
    ;;
  *)
    echo "Usage: $0 [--eslint|--ts|--prettier|--all]"
    exit 1
    ;;
esac

echo ""
if [ "$EXIT_CODE" -eq 0 ]; then
  echo "=== All lint checks passed ==="
else
  echo "=== Some lint checks failed ==="
fi
exit $EXIT_CODE
