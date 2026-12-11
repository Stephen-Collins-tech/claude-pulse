---
name: repo-pulse
description: Summarize one git repo from a cold start: open PRs and issues, recent commits, unreleased changelog entries, CI, worktrees. Derived entirely from git and gh. Read-only. Use when starting a session or when asked "where are we" for this repo. Copy and rename per project to add project-specific checks.
---

# repo-pulse

Read-only orientation. Needs only `git` and, optionally, an authenticated `gh`.

## Steps (run in parallel where possible)

```bash
git fetch origin --quiet
gh pr list --limit 10
gh issue list --limit 10
git log --oneline -10 origin/main
git show origin/main:CHANGELOG.md 2>/dev/null | sed -n '/Unreleased/,/^## \[/p' | head -30
gh release list --limit 3
gh run list --branch main --limit 5
git worktree list
git rev-list --count HEAD..origin/main   # drift: commits this checkout is behind
git status -sb | head -5
```

If a step fails (no `gh` auth, no network, no changelog), say so and continue.

## Report (under 200 words)

1. **In flight**: open PRs (title, branch, age); cluster issues when obvious.
2. **Recent**: last few commits on `origin/main`, ignoring automated chore commits.
3. **Unreleased**: changelog entries not yet released.
4. **CI**: is `main` green?
5. **This checkout**: branch, behind origin?, uncommitted changes.

Local docs are read from disk and can be stale; prefer `git show origin/main:<path>` when drift
is non-zero.
