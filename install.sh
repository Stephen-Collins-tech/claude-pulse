#!/usr/bin/env bash
# Install the skills + agent into a project (default) or ~/.claude (--user); link `status` and
# `repos` into ~/.local/bin with --tools.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
mode="${1:-.}"
if [ "$mode" = "--tools" ]; then
  mkdir -p "$HOME/.local/bin"
  for t in status repos drift-check runlog; do ln -sf "$here/bin/$t" "$HOME/.local/bin/$t"; done
  echo "Linked status, repos, drift-check and runlog into ~/.local/bin (needs uv; keep it on PATH)."; exit 0
fi
dest="$mode/.claude"; [ "$mode" = "--user" ] && dest="$HOME/.claude"
mkdir -p "$dest"; cp -R "$here/.claude/skills" "$here/.claude/agents" "$dest/"
echo "Installed to $dest. Copy repos.toml.example to repos.toml and edit it."
