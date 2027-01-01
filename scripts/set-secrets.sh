#!/usr/bin/env bash
# Set the two secrets the Claude bridge needs on one or more repos.
# Run locally (needs `gh auth login`). The token is read without echoing and
# is never written to disk or shell history.
#
#   scripts/set-secrets.sh snowmonkeylab/silly-point snowmonkeylab/gallery-wall-designer
set -euo pipefail

if [ $# -eq 0 ]; then
  echo "usage: $0 OWNER/REPO [OWNER/REPO ...]" >&2
  exit 1
fi

read -rp "Fire URL: " FIRE_URL
read -rsp "Token (hidden): " TOKEN; echo

for repo in "$@"; do
  printf '%s' "$FIRE_URL" | gh secret set CLAUDE_ROUTINE_FIRE_URL --repo "$repo"
  printf '%s' "$TOKEN"    | gh secret set CLAUDE_ROUTINE_TOKEN    --repo "$repo"
  echo "✓ $repo"
done
