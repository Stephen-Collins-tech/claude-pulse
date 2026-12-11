---
name: cron-freshness-pulse
description: Example per-repo pulse for a repo that is mostly one daily cron job committing data. Freshness check first, little else in flight. Optional two-tier report on request. Read-only. Rename to <name>-pulse.
---

# <name>-pulse (cron/data repo)

Read-only. Pulse here is mainly a freshness check.

## Steps (parallel)

```bash
git fetch origin --quiet
status check; status show
git show origin/main:PULSE.md | sed -n '1,40p'
git log origin/main --format='%h %ad %s' --date=short --grep='^chore: daily' -3   # your cron commit prefix
date -u +%Y-%m-%d
gh run list --workflow=<collect>.yml --limit 5
git log origin/main --oneline --invert-grep --grep='^chore' -3
gh pr list --limit 10; git worktree list; git status -sb | head -3
```

## Report (under 150 words)

1. **Freshness**: date of the last cron commit. Flag if over 1 day old, and any failed run since
   (a failed run means a missing day).
2. **In flight**: open threads, non-chore commits, open PRs.
3. **Since PULSE.md**: unsynced pushes, commits newer than `updated_at`.
4. **This worktree**: behind origin/main? A checkout that is only touched by a bot can silently
   fall weeks behind while the Action keeps running; say so if it has.

## Reporting on request (not default)

If the repo has report scripts, use tiers: a quick cheap summary first (seconds, no heavy fetch),
and a slower detailed pull only if the quick one flags something or more is asked for. Mention the
detailed tier is available rather than running it unprompted. Both read-only.
