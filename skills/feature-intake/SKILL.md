---
name: feature-intake
description: Turn a feature description for one of the owner's side projects into a spec'd GitHub Issue and queue it for the Claude worker. Use when the user says add feature, /feature, queue this, or describes a change they want built in one of their repos.
---

# Feature intake

Turns a plain-language feature description into a GitHub Issue that the cloud worker can
build without further questions, then queues it by adding `claude:ready`. That label
fires the repo's Claude bridge Action, which starts the Claude Code scheduled task; it
builds the feature and opens a PR.

The shared workflow lives in `snowmonkeylab/claude-workflow`. Its `repos.md` lists the
enrolled repos. The master copy of this skill is `skills/feature-intake/SKILL.md` there.

GitHub access: in Claude Code use `gh`. In a chat session, attach repos with add_repo
(push access) and clone shallowly to read code. GitHub's GraphQL API is blocked in
cloud sessions, so use the REST API via `gh api`, e.g.
`gh api repos/OWNER/REPO/issues -f title=... -F body=@issue.md`, then
`gh api -X POST repos/OWNER/REPO/issues/N/labels -f 'labels[]=claude:ready'`.

## Steps

1. **Pick the repo.** Read `repos.md` from `snowmonkeylab/claude-workflow` (e.g.
   `gh api repos/snowmonkeylab/claude-workflow/contents/repos.md -H 'Accept: application/vnd.github.raw'`).
   - In Claude Code inside an enrolled repo, default to that repo unless the user names
     another.
   - Otherwise match the user's words to a repo's name or "Also called". If it's ambiguous or
     matches none, ask, offering the enrolled repos as choices.
   - If they mean a repo that isn't enrolled, say so and offer to run `onboard-repo`.
2. **Understand the ask.** Read the repo's `CLAUDE.md`. If something essential is
   missing (what the user sees, which part of the app), ask at most two short
   questions. Otherwise decide sensibly and list the decision under Notes.
3. **Look at the code** enough to write realistic acceptance criteria: which files are
   likely involved, existing patterns to follow. Don't design the implementation.
4. **Check for overlap.** List open issues and open PRs from `claude/` branches in that
   repo. If this touches the same area as one of them, add `Depends on #N` and tell
   the user. If it duplicates one, say so and stop.
5. **Write the issue** in this format:

   ```markdown
   ## User story
   As a <who>, I want <what>, so that <why>.

   ## Acceptance criteria
   - [ ] <observable, testable outcome>

   ## Notes
   - Likely areas: <files/components>
   - Decisions made at intake: <any>
   - Depends on #N   <!-- only if needed -->

   ## Out of scope
   - <anything explicitly not included>
   ```

   Title: short and imperative, e.g. "Add sort by year to the collection view".
6. **Show the user the draft**, naming the repo, and file it once they're happy. If they said
   "just file it", file it straight away.
7. **File and queue:** create the issue, then add the `claude:ready` label.
8. **Reply** with the repo, issue number and link, plus any dependency you added. Two
   lines. If the repo's `repos.md` row says merging deploys, mention it.

## Rules

- One feature per issue. Split large asks into several issues linked with `Depends on`.
- Acceptance criteria describe behaviour, not code.
- Never add `claude:ready` to an issue labelled `claude:hands-off`.
- Don't add the `<!-- claude-worker -->` marker: intake is the owner's own action.
