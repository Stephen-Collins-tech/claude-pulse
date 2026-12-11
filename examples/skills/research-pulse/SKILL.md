---
name: research-pulse
description: Example per-repo pulse for a research/experiments repo with long-running jobs and a generated state doc. PULSE.md threads, unsynced pushes, staleness, state gaps, running jobs, open PRs. Read-only. Rename to <name>-pulse.
---

# <name>-pulse (research repo)

Read-only. Worktrees check out different commits, so a local `PULSE.md` and any generated state doc
may be stale. Read committed docs from `origin/main`; unsynced pushes come from the shared `.git`
via `status show`.

## Steps (parallel)

```bash
git fetch origin --quiet
status check; status show
git show origin/main:PULSE.md | sed -n '1,40p'
git show origin/main:docs/STATE.md | sed -n '1,30p'      # optional generated summary of the corpus
git log --oneline -10 origin/main; gh pr list --limit 10
runlog status                                            # or your own job ledger; verify liveness externally
git worktree list; git status --short
```

## Report (under 200 words)

1. **In flight**: open threads, running jobs (verified with `runlog status`, not self-report), open PRs.
2. **Since PULSE.md**: unsynced pushes and commits newer than `updated_at`.
3. **Next step**: the next concrete step of the most recently updated thread.
4. **Gaps**: top items from the generated state doc, one line.
5. **This worktree**: branch, behind origin/main?, uncommitted changes.

Flag anything `status check` marks STALE, and any open thread whose claim `gh`/`git` contradicts
(e.g. it says a PR is open but gh shows it merged). Long history lives under PULSE.md `## Notes`;
read it only for the thread you are resuming.
