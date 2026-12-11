---
name: pipeline-pulse
description: Example per-repo pulse for a pipeline-first repo (scheduled crawl/build/deploy workflows, mostly automated chore commits). PULSE.md threads, unsynced pushes, staleness, workflow run health, failure writeups, open PRs. Read-only. Rename to <name>-pulse.
---

# <name>-pulse (pipeline repo)

Read-only. Use `git -C <repo>` / `status -C <repo>` and absolute paths when run via `/pulse`.
Most commits here are automated `chore:` entries, so pulse surfaces pipeline health next to
in-flight work instead of just reading the log.

## Steps (parallel)

```bash
git fetch origin --quiet
status check; status show
git show origin/main:PULSE.md | sed -n '1,40p'
git log --oneline -10 origin/main
git log --oneline --invert-grep --grep='^chore' -5 origin/main   # human commits, chore noise removed
gh run list --workflow=<crawl>.yml --limit 5                     # one line per scheduled workflow
gh run list --workflow=<watchdog>.yml --limit 5
git ls-tree --name-only origin/main docs/ | grep RUN-FAILURE     # your convention for filing breakage
gh pr list --limit 10; git worktree list; git status --short
```

If a step fails (no `gh` auth, no `status`), say so and continue.

## Report (under 200 words)

1. **In flight**: open PULSE.md threads plus open PRs.
2. **Pipeline health**: latest run status per workflow; flag failures or a failure writeup newer
   than the last successful run.
3. **Since PULSE.md**: unsynced pushes and non-chore commits newer than `updated_at`.
4. **This worktree**: behind origin/main? uncommitted changes?

Flag anything `status check` marks STALE. Keep the live priority list in GitHub issues, not a
hand-maintained doc that goes stale.
