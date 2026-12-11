# claude-pulse

Claude Code skills that answer "where are we?" across several repos at once.

- `/pulse` — one dispatcher skill: fans out a read-only subagent per repo in `repos.toml`, returns a
  short digest plus a needs-attention line. `/pulse <repo>` gives one repo in full.
- `repo-pulse` — a generic single-repo skill built on `git` and `gh` only (PRs, issues, commits,
  unreleased changelog, CI, drift). Copy it per project to add project-specific checks.
- `bin/status` — push-model status: sessions `status push` short entries, `status sync` renders a
  committed `PULSE.md` (threads, next steps, caveats), `status check` flags staleness. Python via `uv`.
- `bin/repos` + `.githooks/` — optional multi-repo workspace manifest (`repos.toml`): bootstrap,
  verify origins and public/private visibility, hooks that stop private repos leaking into the parent.
- `bin/drift-check`, `bin/runlog` — warn when a checkout is behind origin (pre-push hook), and wrap
  long jobs so liveness is verified externally (pid, heartbeat, log tail) instead of self-reported.
- `examples/` — per-repo pulse skills to copy (pipeline repo, cron/data repo, research repo, public
  repo hosted in a private parent) and a per-repo agent template.
- `docs/PRACTICES.md` — how it's used day to day and why each rule exists;
  `docs/CLAUDE.parent.md.template` — the workspace-level CLAUDE.md to adapt.
- `pulse-repo` — the read-only subagent (sonnet by default; set `model: haiku` for cheaper, less reliable runs) the dispatcher uses.

Design points worth stealing: read-only by contract; drift check first, because local skills and
docs are read from disk and go stale; a visibility guard so private status never leaks into public
repos; per-repo skills override the generic steps.

## Install

See [docs/SETUP.md](docs/SETUP.md) for the full setup, checklist and CLAUDE.md snippet.

```bash
./install.sh --user     # skills + agent into ~/.claude (or ./install.sh DIR)
./install.sh --tools    # link status and repos into ~/.local/bin
```

Requires `git` and `uv`; `gh` is optional but recommended.

## License

MIT
