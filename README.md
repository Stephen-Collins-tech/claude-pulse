# claude-pulse

Claude Code skills and small tools that answer "where are we, what's in flight?" across several
git repos at once, from a cold start, in one command.

## How it works

```
/pulse
  │  reads repos.toml
  ├─► pulse-repo agent (repo A) ─┐   each agent, read-only, in parallel:
  ├─► pulse-repo agent (repo B) ─┤    1. drift check (is this checkout behind origin?)
  └─► pulse-repo agent (repo C) ─┘    2. follow the repo's own *-pulse skill, else generic git/gh steps
                                      3. if PULSE.md exists: status check + status show
  │
  └─► digest: 1-2 lines per repo + one "needs attention" line (<200 words)
```

Two kinds of information, kept separate on purpose:

- **Derived live** from `git` and `gh`: open PRs and issues, recent commits, CI, releases, worktrees,
  drift. Never written down, so it can't go stale.
- **Recorded in `PULSE.md`**: only what git can't tell you: intent, next steps, caveats. Sessions
  `status push` a short entry as they work (instantly visible from every worktree, no commit
  needed); `status sync` merges them into the committed `PULSE.md`; `status check` flags a stale doc
  or old unsynced entries, and `status archive` keeps it small.

Everything pulse does is read-only. A visibility guard keeps private status out of public repos.

## What's in the box

- `/pulse` — dispatcher skill: fans out a read-only subagent per repo in `repos.toml`.
  `/pulse <repo>` gives one repo in full.
- `pulse-repo` — the read-only subagent (sonnet by default; set `model: haiku` for cheaper, less
  reliable runs).
- `repo-pulse` — generic single-repo skill built on `git` and `gh` only. Copy it per project to add
  project-specific checks; the dispatcher prefers a repo's own `*-pulse` skill.
- `bin/status` — the push-model status tool (Python via `uv`).
- `bin/repos` + `.githooks/` — optional multi-repo workspace: a `repos.toml` manifest, bootstrap,
  verification of origins and public/private visibility, and hooks that stop private repos leaking
  into the parent.
- `bin/drift-check`, `bin/runlog` — warn when a checkout is behind origin (pre-push hook), and wrap
  long jobs so liveness is verified externally (pid, heartbeat, log tail) instead of self-reported.
- `examples/` — per-repo pulse skills to copy (pipeline repo, cron/data repo, research repo, public
  repo hosted in a private parent) and a per-repo agent template.
- `docs/PRACTICES.md` — how it's used day to day and why each rule exists;
  `docs/CLAUDE.parent.md.template` — the workspace-level CLAUDE.md to adapt.

## Install

See [docs/SETUP.md](docs/SETUP.md) for the full setup, checklist and CLAUDE.md snippet.

```bash
./install.sh --user     # skills + agent into ~/.claude (or ./install.sh DIR)
./install.sh --tools    # link status, repos, drift-check and runlog into ~/.local/bin
cp repos.toml.example repos.toml   # then edit
```

Requires `git` and `uv`; `gh` is optional but recommended.

## License

MIT
