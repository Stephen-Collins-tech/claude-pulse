---
name: public-repo-pulse
description: Example pulse for a PUBLIC repo. Lives in the private workspace parent, not in the public repo, because it may reference private siblings. Derived entirely from git and gh. Read-only. Rename to <name>-pulse.
---

# <name>-pulse (public repo, hosted in the private parent)

Public repos must not carry status trackers or private references, so this skill lives in the
parent's `.claude/skills/` and the `/pulse` dispatcher points at it for that repo.

## Steps (parallel)

```bash
git -C ./<name> fetch origin --quiet
gh pr list --repo <owner>/<name> --limit 10; gh issue list --repo <owner>/<name> --limit 10
git -C ./<name> log --oneline -10 origin/main
git -C ./<name> show origin/main:CHANGELOG.md | sed -n '/\[Unreleased\]/,/^## \[/p' | head -30
gh release list --repo <owner>/<name> --limit 3; gh run list --repo <owner>/<name> --branch main --limit 5
git -C ./<name> worktree list; git -C ./<name> status -sb | head -5
```

## Report (under 200 words)
In flight (PRs/issues), Recent (skip automated chores), Unreleased, CI, This worktree.

## Maintainer layer
Internal status for this repo (release decisions, merge caveats) lives in a **private sibling's**
`PULSE.md` under a `<name>/*` thread. If the sibling and `status` exist, also run
`status -C ../<private-sibling> show` and grep its committed PULSE.md for that thread, and fold
caveats like "do not merge" into In flight. Contributors without the sibling ignore this section.
