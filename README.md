# Kitbag

A project memory bank for Claude Code, with the workflows that read and update it.

Kitbag keeps what matters about a project in a small set of Markdown files in your repository, where every session and teammate can read it, and gives Claude Code workflows to open a session from them and to update them, with diffs shown first, when the work is done.

## What a session looks like

Type `/start` and the agent reads the bank and opens with this, before the fuller breakdown:

```text
PROJECT: A recipe app that plans a week of dinners from what is in the fridge
PHASE: Beta, 12 testers

IN PROGRESS:    2 — shopping-list export, sign-in with Apple
NEXT UP:        3 — meal swap, pantry photos, price estimates
WAITING ON YOU: 1 — choose the price data source (listed below)
LEFT TO BUILD:  6
KNOWN ISSUES:   2
```

When the work is done, `/update-memory` proposes changes to the bank, shows the diffs, and writes only after your yes.

## Set it up

There are two ways to use it: as a plugin, or copied into a project. The same files work both ways. Pick one per project.

| | Plugin | Copied into the project |
|---|---|---|
| Install | Once per machine | Once per project |
| Updates | One update reaches every project | Per project, by running setup again |
| Works from a plain clone, with nothing installed | No | Yes |
| What you type | `/kitbag:start` | `/start` |

### As a plugin

In Claude Code:

```text
/plugin install kitbag --marketplace gusfeliciano/kitbag
```

The plugin brings the workflows only. In a project with no memory bank yet, run `/kitbag:start`: it asks whether the project is for work or personal, lists the blank files it would create (the bank, `.rules` and `AGENTS.md`) and waits for your yes. In a work project it also offers permission rules that make Claude Code ask before every push, pull request and merge.

### Copied into a project, no plugin

Open the project in Claude Code and paste this:

```text
Set up Kitbag in this project by copying its files in. Do not install a plugin.

Source: https://github.com/gusfeliciano/kitbag

If the source is a URL, clone it fresh into a temporary folder outside this project. If it is a folder, use it as it is and change nothing in it. Read SETUP.md in the source and follow it exactly. This project is the target.

Look first and change nothing. Never replace, merge or edit an existing memory-bank/ file, .rules, AGENTS.md, CLAUDE.md or workflow: report those and leave them as they are. Do not run scripts from the source, edit .gitignore, commit or push. Show me every path you would create and whether Git will see it, and wait for my yes before writing anything. If SETUP.md offers permission rules, show them as a diff and wait for a separate yes.
```

The agent follows [SETUP.md](SETUP.md): it asks which optional groups you want and whether the project is for work or personal, warns you if the repository is public, shows every file it would create, waits for your yes, and never replaces a file you already have. Then open a new session and run `/start`.

To update later, or to add a group, paste the same prompt again. Unchanged files are reported as the same, and changed ones are shown as differences for you to decide.

## What you need

- [Claude Code](https://claude.com/claude-code).
- For the pull-request and hands-off workflows: the GitHub command-line tool `gh`.
- For `ask-codex` and `codex-loop`: the Codex command-line tool. The hands-off workflows use it when it is there; without it, a fresh Claude session reviews the change and `full-send` leaves the merge to you.

Everything else is plain Markdown.

## What you get

**In your project** (plain files you own and can read):

- `memory-bank/`: seven Markdown files covering the brief, product context, architecture, tech setup, decisions, current focus and progress.
- `.rules`: short project-specific lessons and preferences.
- `AGENTS.md`: tells the agent to read the current focus and `.rules` at the start of a session and the rest of the bank when a task needs it, and sets its rules for GitHub. In a **work** project it never commits to or pushes the default branch; in a **personal** one it does when you ask. Either way it never merges without being asked or force pushes outside a workflow you started, and it changes repository settings or deletes a branch, tag or release only when you ask for exactly that.

The bank, `.rules` and `AGENTS.md` are committed with your code, so anyone who can read the repository can read them. Setup warns you if the repository is public.

**Workflows:**

| Workflow | What it does |
|---|---|
| `start` | Reads the bank, shows a status dashboard with what is waiting on you first, and asks where to pick up. `start quick` gives the short version. A blank bank routes to guided setup. |
| `brief` | Says in plain words where a running session stands: done, not done, not checked, and what is waiting on you. `brief short` is three lines. |
| `update-memory` | Proposes updates to the bank from the session's work. Shows the diffs and waits before writing. |
| `discover` | Fills a blank bank from a rough idea, by asking a few questions. |
| `from-prd` | Fills a blank bank from an existing PRD, brief or spec. |
| `init-memory` | Fills a blank bank by reading an existing codebase. |

**More workflows** (always part of the plugin; optional groups when copied into a project):

| Group | Workflow | What it does |
|---|---|---|
| Planning and review | `breakdown` | Breaks a task into steps before any editing. |
| | `review` | Reviews the current branch or diff. |
| | `review-gate` | Runs a required review by another model in two rounds at most, counted in a file, and says what happens when they run out. |
| | `preflight` | Runs a pre-merge readiness checklist and asks for proof the change works. |
| | `security-check` | A light security pass on the current change. |
| | `ask-codex` | Asks the Codex command-line tool for a second opinion. |
| Writing | `polish` | Rewrites prose so a reader gets the facts faster. Proposes; never writes. |
| Verification | `verify-map` | Records how to verify a feature by hand, and what was seen last time. |
| Pull requests | `file-pr` | Opens a pull request that starts with the problem. |
| | `babysit-pr` | Watches a pull request through checks and review, and fixes real findings. |
| | `modernize-pr` | Decides whether a stale pull request should be refreshed, reworked or closed. |
| | `pr-comment` | Rules for any comment posted on your behalf. |
| | `cleanup-worktrees` | Audits linked worktrees and local branches against GitHub PR merge state and cleanliness, removing only approved safe items. |
| Hands-off | `full-stop` | Finishes a change, proves it, gets it reviewed, files the pull request, watches it, and stops when it is ready for you to merge. |
| | `full-send` | The same, and merges once everything passes. Only you can start it. |
| | `codex-loop` | Reviews a change with the Codex command-line tool in rounds until both agree, or the round budget runs out. |
| Debugging and reflection | `diagnose` | Builds a fast command that fails on the bug before guessing at causes, then narrows, fixes and keeps the test. |
| | `grill` | Interviews you about a plan in rounds, each question with a recommended answer. |
| | `retro` | After a session, proposes fixes to the project's instructions and checks. Only you can start it. |

The pull-request and hands-off workflows need the GitHub command-line tool `gh`. `codex-loop` needs the Codex command-line tool. The two hands-off workflows use it when it is there, and otherwise have a fresh Claude session review the change; `full-send` then stops before merging.

## Already have a memory bank?

Kitbag works with the bank you have. Setup never replaces, merges or edits an existing `memory-bank/` file, `.rules`, `AGENTS.md` or `CLAUDE.md`: it reports them and leaves them as they are. `start` reads the seven files by name, so a bank with the same file names works as it is, and any file it cannot find is reported as missing, not invented.

If the project already has a command or workflow with the same name as one of Kitbag's, such as its own `start`, setup stops and names the file. Nothing is deleted or disabled for you. Rename or remove yours, or keep it and use the plugin, whose commands carry the `/kitbag:` prefix and so cannot clash.

## Several projects in one folder

One bank per repository, at its top folder.

- **A folder holding several separate repositories:** set Kitbag up in each one, and open the session inside the one you are working on. If you open it in the parent folder instead, `start` lists the projects it finds below and asks which one the session is for. It does not create a bank in the parent.
- **One repository with several apps inside:** one bank covers the whole repository. Opened in a subfolder, `start` uses the bank at the top of the repository.

There is no view across projects yet.

## Remove it

- **Plugin:** `/plugin uninstall kitbag`.
- **Copied in:** delete the workflow folders setup created under `.claude/skills/`, including `_shared`.

Either way, `memory-bank/`, `.rules` and `AGENTS.md` are yours and stay where they are.

## Credits

Several workflows are adapted from other people's work, under the MIT license. Each folder carries the original license file.

- [tstack](https://github.com/t3dotgg/tstack) by Theo Browne: `full-send`, `full-stop`, `codex-loop` (from `sol-loop`), `file-pr`, `babysit-pr` (with its `pr-wait` script, unchanged), `modernize-pr`, `pr-comment`.
- [mattpocock/skills](https://github.com/mattpocock/skills) by Matt Pocock: `diagnose`, `grill`, `retro`, and the evidence and merge-danger sections of `file-pr`.

## Status

Early. Tested with the Claude Code command-line tool. Not yet tested in the Claude desktop app or in Codex.

## License

MIT. See [LICENSE](LICENSE).
