---
name: pulse
description: State of all your repos from one place. `/pulse` (or `/pulse all`) gives a one-or-two-line digest per repo plus a needs-attention line; `/pulse <repo>` gives one repo's full pulse. Repos come from repos.toml. Read-only. Use at the start of a day or when asked "where are we" or "what's in flight".
---

# pulse (multi-repo dispatcher)

Read-only. Do not edit files, commit, or push. This skill holds no per-project logic: it fans out
to one subagent per repo and condenses the answers.

## Repo map

Read `repos.toml` in the working directory. Each `[[repo]]` has `name` (also the subdirectory
`./<name>/`), `remote` (`owner/name` for `gh --repo`), optional `visibility` (`public` or
`private`) and optional `aliases`. An unknown argument: list valid names and stop. No argument
means `all`.

## Running one repo

Dispatch to the `pulse-repo` subagent (Agent tool, `subagent_type: "pulse-repo"`) with the repo
directory, gh repo and visibility in the prompt. If the repo has its own
`.claude/skills/*-pulse/SKILL.md`, the agent follows that; otherwise it uses the generic steps.

## Running `all`

Launch one `pulse-repo` agent per repo in parallel (all in the same message). Per repo, at most
two lines: the most important in-flight item and any staleness/health flag. Then one
"needs attention" line for broken or stale things only (failing CI, a checkout behind origin,
a PR marked do-not-merge, stalled scheduled jobs). Under 200 words total.

## Visibility guard

Never copy text from a private repo's pulse into a public repo (file, PR, issue or commit). If the
user asks to write pulse output into a public repo, strip private details and confirm first.

## Failures

If a repo is missing, `gh` is unauthenticated, or a step fails, say which and continue.
