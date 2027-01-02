#!/usr/bin/env bash
# Set the Claude bridge token (CLAUDE_ROUTINE_TOKEN) on enrolled repos.
# Run locally from a clone of claude-workflow (needs `gh auth login`).
# The token is read without echoing and is never written to disk or shell history.
#
#   scripts/set-secrets.sh                      # every repo in repos.md
#   scripts/set-secrets.sh OWNER/REPO [...]     # just these repos
#
# Use it when enrolling a repo, or after regenerating the scheduled task's API
# token (which invalidates the old one everywhere).
set -euo pipefail

cd "$(dirname "$0")/.."

if [ $# -gt 0 ]; then
  repos=("$@")
else
  repos=()
  while IFS= read -r r; do repos+=("$r"); done < <(grep -oE '^\| `[^`]+/[^`]+`' repos.md | tr -d '|` ')
fi

if [ ${#repos[@]} -eq 0 ]; then
  echo "No repos found in repos.md" >&2
  exit 1
fi

echo "Setting CLAUDE_ROUTINE_TOKEN on: ${repos[*]}"
read -rsp "Token (hidden): " TOKEN; echo
[ -n "$TOKEN" ] || { echo "No token entered" >&2; exit 1; }

for repo in "${repos[@]}"; do
  printf '%s' "$TOKEN" | gh secret set CLAUDE_ROUTINE_TOKEN --repo "$repo"
  echo "✓ $repo"
done
