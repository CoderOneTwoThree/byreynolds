# byreynolds.uk

Jacob Reynolds's public profile page, a static site served from /opt/Byreynolds on the Hetzner host. The README covers the site and how it is deployed.

## Deploys need the owner's yes

Never push to `main`, merge a pull request into it, or start a deploy (`./deploy.sh`, `gh workflow run`, or re-running a deploy) without the owner's yes in this conversation, even in a cloud session where nothing asks. Whatever reaches `main` goes live on the next deploy. This repository's `.claude/settings.json` makes Claude Code ask before each of these; the rule holds where it does not.
