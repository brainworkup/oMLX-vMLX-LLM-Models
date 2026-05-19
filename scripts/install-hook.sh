#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ ! -f "$SCRIPT_DIR/pre-commit-hook.sh" ]; then echo "❌ pre-commit-hook.sh not found"; exit 1; fi
if [ ! -d ".git" ]; then echo "❌ No .git directory — run from repo root"; exit 1; fi
cp "$SCRIPT_DIR/pre-commit-hook.sh" .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
echo "✅ Pre-commit secret scanner installed → .git/hooks/pre-commit"
echo "   Bypass with: SKIP_SECRET_SCAN=1 git commit -m '...'"
