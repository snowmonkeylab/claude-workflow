---
name: onboard-repo
description: Enrol an existing GitHub repo in the Claude feature-to-PR workflow (snowmonkeylab/claude-workflow). Use when the user asks to onboard, enrol or add a repo to the workflow, or files a feature for a repo that isn't enrolled yet.
---

# Onboard a repo

Enrols an existing repo so features for it can be built by the Claude worker. Produces
one setup PR in the repo, one PR in `snowmonkeylab/claude-workflow` adding it to
`repos.md`, and a short list of manual steps for the user.

GitHub access: in Claude Code use `gh`. In a chat session, attach the repo and
`snowmonkeylab/claude-workflow` with add_repo (push access) and clone shallowly.
GraphQL is blocked in cloud sessions, so use the REST API via `gh api`. You can't
create repos or set secrets from a cloud session.

## Steps

1. **Survey the repo.** Read the README, file layout, CI workflows, package files and
   any tests. Note: language and stack, how to run it locally, how to test or check
   it, whether merging to `main` deploys anything (GitHub Pages, a release workflow,
   a hosting integration), and anything the README says not to do.
2. **Verify the checks.** Actually run the test or check commands in this environment.
   - If tests exist and pass, record the exact command.
   - If there are no tests, add the lightest check that would catch a broken build
     (e.g. a headless-browser smoke test for a static page that fails on page errors)
     and run it. Keep it in `tests/`.
   - If a check needs a host the cloud blocks (a CDN, an API), make the check work
     without it (e.g. fetch the same asset from a package registry) or document the
     limitation. Don't change the app itself to suit the test.
3. **Write `CLAUDE.md`** (or extend an existing one; never drop what's there):
   - **Project:** what it is, the key files and what each holds.
   - **Commands:** how to run it and the verified check commands.
   - **Conventions:** what you can infer from the code (style, no build step, where
     config lives). Keep it short; only what a newcomer would get wrong.
   - **Deploys:** if merging deploys, say so in bold near the top.
   - Then append `templates/CLAUDE-workflow.md` from `claude-workflow` verbatim.
4. **Add the workflow files:**
   - `.github/workflows/claude-bridge.yml` from `templates/claude-bridge.yml`.
   - `.github/ISSUE_TEMPLATE/claude-feature.md` from `templates/claude-feature.md`.
5. **Create the labels** (skip any that exist):
   `claude:ready` 0E8A16, `claude:in-progress` FBCA04, `claude:in-review` 1D76DB,
   `claude:needs-info` D93F0B, `claude:blocked` B60205, `claude:fix` 5319E7,
   `claude:hands-off` 000000.
6. **Open the setup PR** in the repo from branch `claude/onboard-workflow`: what was
   added, the verified check command and its result, and anything you couldn't verify.
   The owner's own onboarding work carries no `<!-- claude-worker -->` marker or
   `Claude-Worker` trailer unless the worker itself is doing it.
7. **Register it:** PR to `claude-workflow` adding a row to `repos.md` (repo, one-line
   description, the names the owner uses for it, whether merging deploys).
8. **Tell the user the manual steps:**
   - Give the Claude GitHub App access to the repo, if it doesn't have it.
   - Attach the repo to the scheduled task at claude.ai/code/routines (Edit →
     repositories).
   - Set the secrets: `scripts/set-secrets.sh OWNER/REPO` from a local clone of
     `claude-workflow` (asks for the scheduled task's API token; input is hidden).
   - Merge both PRs.
