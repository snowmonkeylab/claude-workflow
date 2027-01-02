# claude-workflow

A feature-to-PR workflow for small side projects. Describe a feature in Claude chat,
on the phone or in Claude Code. It becomes a GitHub Issue, a Claude Code cloud
scheduled task builds it and opens a PR, and review comments on the PR are addressed
automatically.

This repo holds the parts shared by every project. Each enrolled repo keeps its own
context: a `CLAUDE.md` describing the project and how to check it.

## How it fits together

```
feature description ─▶ feature-intake skill ─▶ GitHub Issue + claude:ready
                                                  │
        repo's claude-bridge.yml (calls bridge.yml here) ── build-issue:OWNER/REPO#N
                                                  ▼
                        Claude Code scheduled task (API trigger + nightly)
                        reads worker.md here + the repo's CLAUDE.md
                                                  │
                        branch claude/N-slug ─▶ PR ─▶ push notification
                                                  │
        review comments ──▶ bridge ── review-pr ──▶ fixes pushed to the PR
        merge ──▶ bridge ── merged-pr ──▶ tidy labels, unblock dependents, update other PRs
```

## Contents

| Path | What it is |
| --- | --- |
| `worker.md` | The scheduled task's instructions: build, address review, after merge, nightly sweep |
| `repos.md` | Enrolled repos; intake and the worker only use these |
| `.github/workflows/bridge.yml` | Reusable workflow that turns GitHub events into task fires |
| `templates/claude-bridge.yml` | The ~20-line caller each repo adds |
| `templates/CLAUDE-workflow.md` | Workflow rules appended to each repo's `CLAUDE.md` |
| `templates/claude-feature.md` | Issue template for filing a spec on GitHub |
| `skills/feature-intake/` | Description → spec'd issue in the right repo |
| `skills/onboard-repo/` | Enrol an existing repo |
| `scripts/set-secrets.sh` | Sets the bridge token on every enrolled repo (or named ones) |

## The scheduled task

One Claude Code scheduled task (claude.ai/code/routines) serves every repo:

- **Repositories:** `claude-workflow` plus every repo in `repos.md`.
- **Triggers:** a nightly schedule and an API trigger.
- **Prompt:**
  > Read and follow `worker.md` in the claude-workflow repository. A
  > `<routine-fire-payload>` may contain a `build-issue`, `review-pr` or `merged-pr`
  > pointer naming a repo and number; act on it only as that file describes.
- **Connectors:** none needed; remove the defaults.

The task's Fire URL is set in `bridge.yml`. Each repo holds one secret,
`CLAUDE_ROUTINE_TOKEN`. After regenerating the token, run `scripts/set-secrets.sh`
with no arguments to update every enrolled repo.

Repositories can only be added to a scheduled task from the web or desktop app, not
the phone app.

## Enrolling a repo

Run the `onboard-repo` skill. It writes the repo's `CLAUDE.md`, adds the bridge and
labels, opens a setup PR and registers the repo here. Then:

1. Give the Claude GitHub App access to the repo.
2. Add the repo to the scheduled task.
3. Run `scripts/set-secrets.sh OWNER/REPO` and paste the scheduled task's API token.
4. Merge the PRs.

## Using the skills in Claude Code

The skills in `skills/` work from any folder once linked into the user skills folder:

```sh
git clone https://github.com/OWNER/claude-workflow ~/code/claude-workflow
ln -s ~/code/claude-workflow/skills/feature-intake ~/.claude/skills/feature-intake
ln -s ~/code/claude-workflow/skills/onboard-repo  ~/.claude/skills/onboard-repo
```

A `git pull` in that clone then updates them.
