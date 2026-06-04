#!/usr/bin/env bash
# deps-audit.sh - Audit project dependencies for issues
# Usage: ./scripts/deps-audit.sh [--security|--outdated|--duplicates|--all]
#
# Audits npm dependencies for security, outdated packages, and duplicates.

set -euo pipefail

MODE="${1:---all}"

if [ ! -f "package.json" ]; then
  echo "ERROR: No package.json found"
  exit 1
fi

if [ ! -d "node_modules" ]; then
  echo "Installing dependencies first..."
  npm install --silent
fi

echo "=== Dependency Audit ==="

case "$MODE" in
  --security|-s)
    echo "Running security audit..."
    npm audit 2>&1 || true
    ;;
  --outdated|-o)
    echo "Checking outdated packages..."
    npm outdated 2>&1 || true
    ;;
  --duplicates|-d)
    echo "Checking package duplicates..."
    npm dedupe --dry-run 2>&1 || true
    ;;
  --all|-a)
    echo "1. Security audit:"
    npm audit 2>&1 || true
    echo ""
    echo "2. Outdated packages:"
    npm outdated 2>&1 || true
    echo ""
    echo "3. Dependency count:"
    echo "  Production deps: $(jq '.dependencies | length' package.json)"
    echo "  Dev deps: $(jq '.devDependencies | length' package.json)"
    echo "  Total node_modules: $(find node_modules -maxdepth 1 -type d | wc -l)"
    echo ""
    echo "4. Package size (top 10 by disk usage):"
    du -sh node_modules/*/ 2>/dev/null | sort -rh | head -10
    ;;
  *)
    echo "Usage: $0 [--security|--outdated|--duplicates|--all]"
    exit 1
    ;;
esac

echo "=== Audit complete ==="
