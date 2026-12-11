# claude-pulse

Claude Code skills that answer "where are we?" across several repos at once.

- `/pulse` — one dispatcher skill: fans out a read-only subagent per repo in `repos.toml`, returns a
  short digest plus a needs-attention line. `/pulse <repo>` gives one repo in full.
- `repo-pulse` — a generic single-repo skill built on `git` and `gh` only (PRs, issues, commits,
  unreleased changelog, CI, drift). Copy it per project to add project-specific checks.
- `pulse-repo` — the cheap (haiku) read-only subagent the dispatcher uses.

Design points worth stealing: read-only by contract; drift check first, because local skills and
docs are read from disk and go stale; a visibility guard so private status never leaks into public
repos; per-repo skills override the generic steps.

## Install

```bash
./install.sh            # into ./.claude of the current directory
./install.sh --user     # into ~/.claude
cp repos.toml.example repos.toml   # then edit
```

Requires `git`; `gh` is optional but recommended.

## License

MIT
