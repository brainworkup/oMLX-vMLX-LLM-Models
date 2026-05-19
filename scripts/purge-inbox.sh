#!/usr/bin/env bash
# purge-inbox.sh — Delete _inbox/ files older than 30 days, warn on 90+ day experiments
set -euo pipefail
PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "🗑️  Purging _inbox/ files older than 30 days..."
find "$PROJECT_ROOT/_inbox" -type f -not -name '.gitkeep' -mtime +30 -print -delete 2>/dev/null || true
echo "   Done."

echo ""
echo "⚠️  Experiments older than 90 days (review & delete or promote):"
find "$PROJECT_ROOT/experiments" -type d -maxdepth 1 -mtime +90 -not -name 'experiments' 2>/dev/null || echo "   None found."
