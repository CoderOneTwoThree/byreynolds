#!/usr/bin/env bash
set -euo pipefail

# Sync the public site to the server. The byreynolds.uk route and its origin
# certificate live permanently in the server's Caddyfile (since 26 October
# 2026), so no Caddy changes are needed on deploy.

PROJECT_ROOT="$(cd -- "$(dirname -- "$0")" && pwd)"
REMOTE="new-workout-tracker-prod"
TARGET="/opt/Byreynolds"

rsync -a \
  --exclude='.git/' \
  --exclude='.DS_Store' \
  --exclude='README.md' \
  --exclude='deploy.sh' \
  "$PROJECT_ROOT/" "$REMOTE:$TARGET/"

echo "Deployed landing page to https://byreynolds.uk/"
