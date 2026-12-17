#!/usr/bin/env bash
# Runs on the server, as deploy, when the deploy gate deploys GitHub main (see
# deploy.sh). The gate passes the commit and runs this file as it is in that
# commit. It moves the server's checkout to the commit and mirrors the site
# into /opt/Byreynolds, which Caddy serves.
set -euo pipefail
COMMIT="$1"
cd /home/deploy/sites/byreynolds

PREVIOUS="$(git rev-parse HEAD)"
git checkout -q --detach "$COMMIT"
echo "Checkout moved from ${PREVIOUS:0:8} to ${COMMIT:0:8}."

# Everything in this public repository may be served, except the files that
# run or describe the site. --delete keeps the folder an exact copy.
rsync -a --delete --delete-excluded --chmod=D755,F644 \
  --exclude='/.git/' --exclude='/.github/' --exclude='/scripts/' \
  --exclude='/README.md' --exclude='/deploy.sh' --exclude='/.gitignore' \
  --exclude='.DS_Store' \
  ./ /opt/Byreynolds/
echo "Site at ${COMMIT:0:8} is in /opt/Byreynolds."
