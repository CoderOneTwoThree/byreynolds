#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd -- "$(dirname -- "$0")" && pwd)"
REMOTE="new-workout-tracker-prod"
TARGET="/opt/Byreynolds"
OPS_TARGET="/opt/Byreynolds-deploy"

# Sync only the public site into the document root.
rsync -a \
  --exclude='.git/' \
  --exclude='.DS_Store' \
  --exclude='ops/' \
  --exclude='README.md' \
  --exclude='deploy.sh' \
  "$PROJECT_ROOT/" "$REMOTE:$TARGET/"

# Keep deployment helpers outside the public document root.
ssh "$REMOTE" "mkdir -p '$OPS_TARGET'"
rsync -a "$PROJECT_ROOT/ops/caddy-live-config.py" "$REMOTE:$OPS_TARGET/caddy-live-config.py"
ssh "$REMOTE" "python3 '$OPS_TARGET/caddy-live-config.py'"

echo "Deployed landing page to https://byreynolds.uk/"
