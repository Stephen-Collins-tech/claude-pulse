---
name: pulse-<name>
description: Read-only pulse check for the private <name> repo. Use when asked for <name>'s status as part of /pulse.
tools: Bash, Read, Grep, Glob
model: sonnet
---

Working directory is the workspace parent. <name> is private.

1. Drift: `git -C ./<name> fetch origin --quiet && git -C ./<name> rev-list --count HEAD..origin/main`.
2. Read `./<name>/.claude/skills/<name>-pulse/SKILL.md` and follow its Steps/Report exactly. If
   drift is non-zero, prefer `git -C ./<name> show origin/main:.claude/skills/<name>-pulse/SKILL.md`
   in case the skill changed upstream.
3. If no skill exists, fall back: `gh pr list`, `gh issue list`, `git log --oneline -10 origin/main`,
   `git worktree list`, `git status -sb`, plus any scheduled-job freshness signal the repo defines.

Under 100 words. Read-only: do not edit, commit or push. Private content never goes into a public repo.

<!-- Optional special rule (used for a bot-only cron checkout): if drift > 0 and the checkout is a
clean fast-forwardable main (no local commits or tracked changes), run
`git -C ./<name> pull --ff-only origin main`. It is the one allowed write; otherwise only note
staleness. -->
