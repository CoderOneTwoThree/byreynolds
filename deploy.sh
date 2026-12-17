#!/usr/bin/env bash
# Deploy byreynolds.uk.
#
#   ./deploy.sh            deploy GitHub main, if the server is behind it
#   ./deploy.sh redeploy   copy main to the server again even if it is on it
#
# It deploys GitHub main, so merge and push first. The deploy runs on GitHub
# (.github/workflows/deploy.yml), which can also be started from the Actions
# tab, on a phone, and waits for the owner's approval there. GitHub's key can
# only ask the server's deploy gate to deploy main; the server then runs
# scripts/server-deploy.sh from that commit, which mirrors the site into
# /opt/Byreynolds. The byreynolds.uk route and its origin certificate live in
# the server's Caddyfile, so a deploy changes no Caddy settings.
set -euo pipefail

REPO="CoderOneTwoThree/byreynolds"
case "${1:-deploy}" in
  deploy) REDEPLOY=false ;;
  redeploy) REDEPLOY=true ;;
  *) echo "Usage: ./deploy.sh [redeploy]" >&2; exit 2 ;;
esac

COMMIT="$(gh api "repos/$REPO/commits/main" -q .sha)"
echo "Asking GitHub to deploy main at ${COMMIT:0:8}."
newest_run() {
  gh run list --repo "$REPO" --workflow deploy.yml --limit 1 --json databaseId -q '.[0].databaseId // 0'
}
BEFORE="$(newest_run)"
gh workflow run deploy.yml --repo "$REPO" --ref main -f redeploy="$REDEPLOY"

RUN=""
for _ in $(seq 20); do
  sleep 3
  NEWEST="$(newest_run)"
  if (( NEWEST > BEFORE )); then RUN="$NEWEST"; break; fi
done
[[ -n "$RUN" ]] || { echo "The deploy did not start on GitHub. See its Actions tab." >&2; exit 1; }
URL="$(gh run view "$RUN" --repo "$REPO" --json url -q .url)"
echo "Watching $URL"
echo "It waits for your approval there (Review deployments) before it runs."

gh run watch "$RUN" --repo "$REPO" --exit-status --interval 5
