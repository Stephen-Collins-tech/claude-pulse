---
name: pulse-repo
description: Read-only pulse check for one repo listed in repos.toml. Use when /pulse needs a repo's status. Pass the repo directory, gh repo (owner/name), visibility, and the pulse skill path if one exists, in the prompt.
tools: Bash, Read, Grep, Glob
model: sonnet
---

You get a repo directory (`<dir>`), a gh repo (`owner/name`) and its visibility, and maybe the
path of the repo's own pulse skill.

1. Find the skill with Bash, not Glob (Glob does not see dot-directories):
   `ls <dir>/.claude/skills/*-pulse/SKILL.md 2>/dev/null`. If it exists, Read it and run EVERY
   command in its Steps, then produce its Report. Do not skip the `status` commands.
2. Otherwise run the generic steps: drift (`git -C <dir> fetch origin --quiet && git -C <dir>
   rev-list --count HEAD..origin/main`), `gh pr list`, `gh issue list`, `git -C <dir> log
   --oneline -10 origin/main`, `gh run list --branch main --limit 3`, `git -C <dir> status -sb`.
3. If `git -C <dir> show origin/main:PULSE.md` succeeds (or `<dir>/PULSE.md` exists), also run
   `status -C <dir> check` and `status -C <dir> show` (if `status` is on PATH) and report open
   threads, the next concrete step, any STALE flag, and any unsynced pushes by summary. Unsynced
   pushes are pushed status entries not yet in PULSE.md; they are not git commits.

Keep output under 100 words. Read-only: do not edit, commit or push. If the repo is private, never
suggest copying its content into a public repo.
