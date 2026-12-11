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

Entries with a `path` field are tooling, not project work: skip them in `all` unless asked by name.
A repo's pulse skill is `./<name>/.claude/skills/*-pulse/SKILL.md`. Exception: a **public** repo
must not carry status trackers or private references, so its pulse skill lives in this parent at
`.claude/skills/<name>-pulse/SKILL.md` (see `examples/skills/public-repo-pulse`), and it has no
`PULSE.md`; its internal status goes in a private sibling's `PULSE.md`. A repo with neither skill
nor `PULSE.md` uses the generic steps below.

## Running one repo

Dispatch to the `pulse-repo` subagent (Agent tool, `subagent_type: "pulse-repo"`) with the repo
directory (absolute), gh repo and visibility in the prompt, and the path of its pulse skill if
`ls ./<name>/.claude/skills/*-pulse/SKILL.md` finds one (use Bash, not Glob: Glob misses dot-directories). If the repo has its own
pulse skill, the agent follows that; otherwise it uses the generic steps. Optionally keep one
dedicated agent per repo (`examples/agents/`) when a repo needs special rules; the generic
`pulse-repo` agent is the fallback. If no agent can be launched, do it inline: check drift
(`git -C ./<name> fetch origin --quiet && git -C ./<name> rev-list --count HEAD..origin/main`),
follow the repo's pulse skill or the generic steps, and prefer committed docs from `origin/main`
(`git show origin/main:PULSE.md`) over a possibly-stale checkout.

## Running `all`

Launch one `pulse-repo` agent per repo in parallel (all in the same message). Per repo, at most
two lines: the most important in-flight item and any staleness/health flag. Then one
"needs attention" line for broken or stale things only (failing CI, a checkout behind origin,
a PR marked do-not-merge, a STALE flag from `status check`, stalled scheduled jobs). Under 200 words total.

## Visibility guard

Never copy text from a private repo's pulse into a public repo (file, PR, issue or commit). If the
user asks to write pulse output into a public repo, strip private details and confirm first.

## Failures

If a repo is missing, `gh` is unauthenticated, or a step fails, say which and continue.
