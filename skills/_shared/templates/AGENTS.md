# Project Agent Instructions

This project keeps a memory bank: the record of project intent that sessions, agents and people share. Treat it as the source of truth for that intent.

## At the start of a session

Before work that depends on project intent or current state, read:

- `memory-bank/activeContext.md` — current focus (most important)
- `.rules` — project-specific patterns and preferences. If it has grown long, read its `User preferences` and `Workflow` sections, and search the rest for the files and tools you're about to use before you edit or run them.
- The last 5–10 git commits

Read the rest when the task touches it. When a file is long, search it for the area you're working on instead of reading it whole:

- `memory-bank/projectbrief.md` — what we're building and why
- `memory-bank/productContext.md` — the user problem and UX goals
- `memory-bank/systemPatterns.md` — architecture and design decisions
- `memory-bank/techContext.md` — stack, constraints, dependencies
- `memory-bank/decisionLog.md` — durable decisions and ADR index
- `memory-bank/progress.md` — what works, what's broken

If the task clearly touches a specific feature, integration, deployment path, testing strategy, or API, look for relevant optional docs under `memory-bank/` and read only the ones that apply. `memory-bank/archive/` holds rotated history. It is never part of the session read; open it only when a task needs that history.

If a memory bank file you read is missing, empty, or still only template placeholders, note it and ask the user before proceeding. A new bank starts blank by design. The `start` workflow routes a missing or blank bank to the right seed workflow: `discover` (no code yet), `from-prd` (a spec, no code yet), or `init-memory` (code exists, with or without a spec).

## While working

- Keep `activeContext.md` honest as the focus shifts during the session.
- For work that spans sessions, keep a `## Checkpoint` section in `activeContext.md` current: one resumable state (branch, what's done, the exact next step). Overwrite it, don't append; clear it when the work ships.
- When you discover a lesson that is non-obvious, reusable, costly to rediscover, and not already captured in code, tests, comments, or docs, append it to `.rules`.
- For multi-step work, give the plan in a few lines, then carry on with routine, reversible steps (code edits, local builds, tests).
- Get a go-ahead before changing product scope, architecture, dependencies, security or auth, data or schemas, or public behavior, and before destructive or outward-facing actions. Once a plan or scope is approved, work inside it without re-asking per file; still stop for destructive actions, scope changes, outward-facing actions, and any approval gate a workflow itself defines.
- The memory bank is the source of truth for intent; code and observed results are the source of truth for current behavior. When they conflict, classify before acting: a stale current fact means the bank needs updating; code that breaks an accepted decision or intent is a possible regression. Flag either so the user can decide. Never rewrite accepted intent to match the code.

## Making changes

For non-trivial changes; use judgment on obvious one-liners. (Inspired by Andrej Karpathy's observations on LLM coding pitfalls and `multica-ai/andrej-karpathy-skills`, MIT.)

- **Think before coding.** Surface assumptions; if a request has more than one reasonable interpretation, present them instead of silently picking; push back when a simpler path exists; stop and ask when something is unclear.
- **Simplicity first.** Write the minimum that solves the problem: no speculative features, abstractions for single-use code, unrequested config, or error handling for impossible cases.
- **Surgical changes.** Touch only what the task needs; don't refactor or reformat adjacent code; match existing style; mention unrelated dead code rather than deleting it. One exception: when your fix repairs one occurrence of a defect that repeats at sibling sites, sweep for the siblings and fix or explicitly rule out each, bounded to the same root cause and the same safe fix.
- **Goal-driven execution.** Turn the task into a verifiable goal and loop until it's met. Judge gates (tests, typecheck, lint, build) by exit code, not by scanning their output for success strings.

## GitHub

These hold in every session, whatever workflow is running. The first line is this project's mode, **work** or **personal**, chosen at setup; edit that line to change it.

- Mode: work. Never commit to or push the default branch. If you are on it, create a branch first.
- Push only the branch this task is on.
- Never force push, except where a workflow the user started allows it, and then only with `--force-with-lease` on this task's own branch.
- Open a pull request only when the user asks for one; saying "full stop" or starting `full-send` is such a request.
- Merge only when the user explicitly asks; starting `full-send` is such a request. Never use `--admin` or any other way past branch protection.
- Post no comment, review or issue that nobody asked for, directly or through a workflow they started.
- Change repository settings, secrets, variables or releases, or delete anything on GitHub (branches, tags, releases, issues, comments), only when the user asks for that exact action. Never delete a repository.
- When GitHub refuses something (branch protection, permissions, a rejected push), stop and ask. Do not retry it or find another way round. A rate-limit fallback that a workflow names is not a way round.

<!-- Personal mode replaces the first line with:
- Mode: personal. Commit to and push the default branch only when the user asks you to.
To stop full-send and babysit-pr from merging in this project, add:
- Agents never merge pull requests.
-->

## When the user says "update memory bank"

Run the `update-memory` workflow: refresh `activeContext.md` and `progress.md`, and touch the other files only where something they record has changed or gone stale. A decision the user did not direct or approve is recorded as proposed. Show diffs before writing.

## Available workflows

Kitbag's workflows. Copied into this project they are called as `/name`; loaded from the Kitbag plugin they are `/kitbag:name`:

- `start` — read the bank, show a status dashboard and what is waiting on you, ask where to pick up (`start quick` for a short summary, `start setup` for guided setup)
- `brief` — in the middle of a session, say in plain words what is done, what is not, and what is waiting on you (`brief short` for three lines)
- `update-memory` — refresh the memory bank from this session's work, with diffs shown first
- `discover` — define a project from a rough idea and seed the bank (no code yet)
- `from-prd` — seed the bank from an existing PRD, brief, or spec
- `init-memory` — analyze the codebase and propose initial bank contents (code already exists)

Optional workflows, present only if they were set up in this project or the plugin is loaded:

- `breakdown` — break a task into steps before starting
- `review` — review the current branch or diff
- `review-gate` — run a required review by another model in two rounds at most, and stop
- `preflight` — pre-merge readiness checklist
- `security-check` — a light security pass on the current change
- `ask-codex` — ask the Codex CLI for a second opinion
- `polish` — rewrite prose so a reader gets the facts faster; proposes, never writes
- `verify-map` — record how to verify a feature by hand, and what was seen
- `file-pr`, `babysit-pr`, `modernize-pr`, `pr-comment`, `cleanup-worktrees` — open a pull request, watch it through checks and review, refresh a stale one, comment on one, and safely audit/remove merged worktrees and branches
- `full-stop`, `full-send`, `codex-loop` — take a change to a pull request that is ready to merge (or merged), with a Codex review loop on the way
- `diagnose` — find a bug's cause by first building a command that fails on it
- `grill` — stress-test a plan in rounds of questions, each with a recommended answer
- `retro` — after a session, propose fixes to the project's instructions and checks

## Ground rules

- Don't assume project context that isn't supported by the memory bank. Ask.
- Don't overwrite memory bank files silently. Show diffs first.
- Don't bloat the bank. It is signal, not a journal; one-offs don't belong.
- Code is the source of truth for what currently works. The bank is the source of truth for what we *meant* to build.
