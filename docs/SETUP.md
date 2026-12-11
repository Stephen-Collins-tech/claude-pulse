# Setup

Sessions **push** status entries with `status`; `status sync` renders them into a committed
`PULSE.md`; a per-repo pulse skill reads it plus live git/gh facts; the `/pulse` dispatcher runs
that skill across all repos. PULSE.md holds only what git/gh cannot tell you (intent, next steps,
caveats); PRs, releases, CI and commit history are derived live and never written down.

## One-time machine setup

Needs `git`, `uv`, and (recommended) an authenticated `gh`.

```bash
./install.sh --tools    # symlinks bin/status and bin/repos into ~/.local/bin
./install.sh --user     # skills and agent into ~/.claude (or ./install.sh DIR for one project)
```

## Multi-repo workspace (optional)

For one directory holding several repos:

1. Copy `repos.toml.example` to `repos.toml` and `.gitignore.example` to `.gitignore`; edit both.
2. `git config core.hooksPath .githooks` and copy `bin/` there (hooks call `bin/repos`).
3. `bin/repos bootstrap` clones missing repos and verifies. `bin/repos verify` checks that the
   parent tracks nothing inside a repo directory, each origin matches the manifest, and each
   repo's real GitHub visibility equals the declared one. The hooks run it on commit and push so
   a private repo can't be committed into the parent. `bin/repos list`, `bin/repos move --from DIR`
   (adopt existing clones) also exist.

## Per-project checklist

1. Seed PULSE.md: `git mv` any legacy status doc to `PULSE.md` (kept under `## Notes`), then
   `status push "adopted push-model status" --thread meta && status sync`; commit PULSE.md.
2. Add the CLAUDE.md rule below.
3. Copy `.claude/skills/repo-pulse` to `.claude/skills/<name>-pulse` and add repo-specific live
   sources (workflow runs, cron freshness, changelog delta). The dispatcher prefers it.
4. Verify: `status check` shows no STALE lines; `/pulse <name>` runs.

Public repos: don't commit PULSE.md there if status could reveal private detail; record it in a
private sibling's PULSE.md instead.

## CLAUDE.md snippet

```markdown
## Status (push model)

`PULSE.md` is the committed status record; do not hand-edit above its notes marker.
- During/after meaningful work: `status push "what changed" --thread <name> --next "next step"`
  (`--state closed` when a thread is done). Live and visible from every worktree, no commit needed.
- Before opening a PR or ending a long session: `status sync`, then commit PULSE.md.
  Persistent caveats ("do not merge X until Y") go under `## Notes`, which sync preserves.
- Never record PR lists, release state or CI results; the pulse derives them live.
- Keep it small: `status archive` moves closed threads older than 14 days to `PULSE-ARCHIVE.md`.
- Start of session: `/pulse` (or `status check` and `status show`).
```

## `status` commands

`push "summary" [--thread T] [--next S] [--state open|closed]`, `show`, `sync`, `check [--json]`,
`archive [--days N]`, and `-C PATH` to target another repo. The live log is
`<git-common-dir>/STATUS_LIVE.jsonl`, shared by all worktrees and never committed. `check` flags
a doc older than 14 days, 30+ commits on origin/main since it, 8+ closed threads, or unsynced
entries older than 3 days.
