# Practices

How this setup is actually used day to day, and why each rule exists.

## The loop
1. Start of session or day: `/pulse` (digest of every repo) or `/pulse <repo>` (full pulse).
2. During work: `status push "what changed" --thread <name> --next "next step"` at the end of each
   meaningful piece of work (`--state closed` when a thread is done). No commit needed.
3. Before opening a PR or ending a long session: `status sync`, then commit `PULSE.md`.
4. If `/pulse` shows a STALE flag, fixing it (sync or archive) is part of the current session.

## Why these rules
- **Push model, not hand-edited status.** Concurrent sessions in several worktrees would conflict
  on a shared doc. Entries go to `<git-common-dir>/STATUS_LIVE.jsonl`, shared by every worktree
  of the repo and visible instantly; `sync` merges them into the committed record. A checked-out
  `PULSE.md` is frozen at that worktree's commit, which is why pulse reads `origin/main:PULSE.md`
  plus unsynced pushes.
- **PULSE.md holds only what git/gh cannot answer.** Intent, next steps, caveats. Never PR lists,
  release state, CI or pipeline results: pulse derives them live, and recorded copies go stale.
- **`PULSE.md` and `PULSE-ARCHIVE.md` are written by `status`, never by hand** (except the
  `## Notes` section, which sync preserves). The archive is append-only; the live log is cleared
  by `sync`. Do not edit `STATUS_LIVE.jsonl` directly.
- **Keep it small.** `status archive` moves closed threads older than 14 days out; `status check`
  warns at 8+ closed. Long narrative history belongs in `docs/`, not Notes.
- **Drift check first.** `CLAUDE.md` and `.claude/skills/*` are read off local disk, not
  `origin/main`. A stale checkout can make a session conclude something is broken that is already
  fixed. `bin/repos verify` prints DRIFT per repo; `drift-check` in each repo's pre-push hook warns
  without blocking. When DRIFT is non-zero, pull or diff against origin before trusting local docs.
- **Verify liveness externally.** A background job that says "still running, waiting on a monitor"
  can be silently stalled. Wrap long jobs in `runlog run` and check `runlog status` (pid alive,
  heartbeat fresh, last log lines) instead of trusting self-report.
- **Visibility is a hard rule.** Public stays public, private stays private. Never copy a private
  repo's pulse into a public repo (file, PR, issue, commit). Public repos carry no `PULSE.md` or
  `*-pulse` skill; theirs lives in the private parent. `bin/repos verify` plus the pre-commit and
  pre-push hooks enforce that the parent tracks nothing inside a child repo.
- **Commit scope.** `status push` across repos is fine. Only commit `PULSE.md` in the repo
  currently in focus.
- **Chore noise.** Filter automated `chore:` commits (`git log --invert-grep --grep='^chore'`) so
  pulse shows human work.
- **Pulse is read-only.** No edits, commits or pushes (the one optional exception is a
  fast-forward-only pull on a bot-only checkout).

## Not included
An atomic ID allocator (`nextid`) used for numbering findings across worktrees is specific to that
workflow and was left out; the lesson is the same as above: derive shared counters from the repo
under a lock, never from one checkout.
