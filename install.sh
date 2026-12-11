#!/usr/bin/env bash
# Copy the skills and agent into a project (default) or ~/.claude with --user.
set -euo pipefail
src="$(cd "$(dirname "$0")" && pwd)/.claude"
dest="${1:-.}/.claude"; [ "${1:-}" = "--user" ] && dest="$HOME/.claude"
mkdir -p "$dest"; cp -R "$src/skills" "$src/agents" "$dest/"
echo "Installed to $dest. Copy repos.toml.example to repos.toml and edit it."
