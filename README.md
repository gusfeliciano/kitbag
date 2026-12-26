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
| Updates | One update reaches every project | Per project, by deleting Kitbag's folders and running setup again |
| Works from a plain clone, with nothing installed | No | Yes |
| What you type | `/kitbag:start`, `/kitbag-delivery:review` | `/start`, `/review` |

### As a plugin

In a terminal:

```bash
claude plugin marketplace add gusfeliciano/kitbag
claude plugin install kitbag@kitbag
```

That is the memory bank. To add the optional delivery pack (planning, review and pull requests):

```bash
claude plugin install kitbag-delivery@kitbag
```

Then open a new session. The plugins bring the workflows only. In a project with no memory bank yet, run `/kitbag:start`: it asks whether the project is for work or personal, lists the blank files it would create (the bank, `.rules` and `AGENTS.md`) and waits for your yes. In a work project it also offers permission rules that make Claude Code ask before every push, pull request and merge.

### Copied into a project, no plugin

Open the project in Claude Code and paste this:

```text
Set up Kitbag in this project by copying its files in. Do not install a plugin.

Source: https://github.com/gusfeliciano/kitbag

If the source is a URL, clone it fresh into a temporary folder outside this project. If it is a folder, use it as it is and change nothing in it. Read SETUP.md in the source and follow it exactly. This project is the target.

Look first and change nothing. Never replace, merge or edit an existing memory-bank/ file, .rules, AGENTS.md, CLAUDE.md or workflow: report those and leave them as they are. Do not run scripts from the source, edit .gitignore, commit or push. Show me every path you would create and whether Git will see it, and wait for my yes before writing anything. If SETUP.md offers permission rules, show them as a diff and wait for a separate yes.
```

The agent follows [SETUP.md](SETUP.md): it asks whether you want the optional delivery pack and whether the project is for work or personal, warns you if the repository is public, shows every file it would create, waits for your yes, and never replaces a file you already have. Then open a new session and run `/start`.

To add the delivery pack later, paste the same prompt again. To update to a newer version, delete Kitbag's folders under `.claude/skills/` first, `_shared` included, after checking that you have not edited them: setup never replaces a file that differs.

### From copied files to the plugin

Install the plugin first, on every computer where you use the project. Then open the project and run:

```text
/kitbag:setup move
```

It compares each copied workflow with every version that was ever published and removes the ones nobody edited. For anything you edited, it shows you the edit and what it recommends. Workflows you wrote yourself stay. It also puts the new workflow names, and the line that installs the plugin on another computer, into the file Claude Code reads in that project: `AGENTS.md`, or `CLAUDE.md` when that one is there and does not import `AGENTS.md`. You see one plan first, and nothing happens before your yes. Every removed file is copied into the project's Git folder, and the report gives you the command that puts it all back. Your memory bank and `.rules` are not touched, and nothing is committed.

Keep the copies if you use the project with Claude Code in the cloud, or with another tool that reads `.claude/skills/`: neither sees a plugin installed on your computer.

## What you need

- [Claude Code](https://claude.com/claude-code).
- For the delivery pack's pull-request workflows: the GitHub command-line tool `gh`. `babysit-pr` also needs `python3`.
- For `ask-codex`, the loop in `review`, and `checkup` when you ask Codex to review: the Codex command-line tool. The hands-off workflows use it when it is there; without it, a fresh Claude session reviews the change and `full-send` leaves the merge to you.

Everything else is plain Markdown.

## What you get

**In your project** (plain files you own and can read):

- `memory-bank/`: seven Markdown files covering the brief, product context, architecture, tech setup, decisions, current focus and progress.
- `.rules`: short project-specific lessons and preferences.
- `AGENTS.md`: tells the agent to read the current focus and `.rules` at the start of a session and the rest of the bank when a task needs it, and sets its rules for GitHub. In a **work** project it never commits to or pushes the default branch; in a **personal** one it does when you ask. Either way it never merges without being asked or force pushes outside a workflow you started, and it changes repository settings or deletes a branch, tag or release only when you ask for exactly that.

The bank, `.rules` and `AGENTS.md` are committed with your code, so anyone who can read the repository can read them. Setup warns you if the repository is public.

**The memory bank** (always there):

| Workflow | What it does |
|---|---|
| `start` | Reads the bank, shows a status dashboard with what is waiting on you first, and asks where to pick up. `start quick` gives the short version. A blank bank routes to `setup`. |
| `brief` | Says in plain words where a running session stands: done, not done, not checked, and what is waiting on you. `brief short` is three lines. |
| `update-memory` | Proposes updates to the bank from the session's work. Shows the diffs and waits before writing. |
| `setup` | Creates a blank bank, then fills it from a rough idea, an existing PRD or spec, or the code you already have. Shows its proposals first. `setup move` switches a project from copied files to the plugin. |

**The delivery pack** (optional):

| Workflow | What it does |
|---|---|
| `breakdown` | Breaks a task into steps before any editing. |
| `ask-codex` | Asks the Codex command-line tool for a second opinion. |
| `review` | Reviews the current branch or diff in one pass. `review security` is a light security pass, `review ready` is a pre-merge checklist that asks for proof the change works, and `review loop` goes back and forth with Codex, two rounds at most, counted in a file. |
| `checkup` | Looks over the whole project and lists the few things worth fixing, with a measurement for each. Changes nothing until you pick. See [Run a checkup](#run-a-checkup). |
| `file-pr` | Opens a pull request that starts with the problem. |
| `babysit-pr` | Watches a pull request through checks and review, and fixes real findings. |
| `cleanup-worktrees` | Audits linked worktrees and local branches against GitHub PR merge state and cleanliness, removing only approved safe items. |
| `full-stop` | Finishes a change, proves it, gets it reviewed, files the pull request, watches it, and stops when it is ready for you to merge. |
| `full-send` | Experimental. The same, and merges once everything passes. Only you can start it. |

## Run a checkup

Use `checkup`, from the delivery pack, when you want to know what is worth fixing in a project as a whole. To look at one change, use `review`.

1. Open the project and type `/kitbag-delivery:checkup`.
2. It takes a quick look and shows one list, best first: at most seven things worth fixing, each with what was measured, the risk and the size. Nothing has changed yet.
3. Say which ones to fix. Each becomes its own pull request, left open for you to merge. Old pull requests and issues are closed only after you have seen the exact list. If you pick nothing, nothing happens.

For a full checkup, type `/kitbag-delivery:checkup all`. It runs every check below that fits the project, in depth: it reads all the code and tests, where the quick look reads a sample. It asks its questions before it starts, then works through on its own and ends with one list. If it has to stop, the same command goes on from there.

To look at one thing in depth, type its name, as in `/kitbag-delivery:checkup tests`:

| Name | Looks for |
|---|---|
| `agents` | Time that Claude Code and Codex lose waiting, and mistakes they repeat |
| `tests` | Tests that prove nothing, flaky tests, slow CI |
| `speed` | What people wait for, and what costs money |
| `code` | Code that could go, and bugs met on the way |
| `backlog` | Pull requests and issues that can be closed |

`/kitbag-delivery:checkup status` shows what earlier checkups found and what you decided. It starts nothing.

To have Codex check the findings too, say so: `/kitbag-delivery:checkup all, use Codex to review`. That works with every kind of checkup. Codex reads the code, changes nothing, and tries to prove each finding wrong before it reaches your list. This sends code to OpenAI and uses your Codex plan. When Codex is installed and the project's rules allow it, two things go to it without asking: the fixes you pick, for review, and in the in-depth `code` check any removal of more than 50 lines.

A quick look runs no builds or tests. An in-depth check can, and it can use a large part of your usage limit, so it asks first when it needs more than 40 agents. `agents` reads the session history that Claude Code and Codex keep on your computer for that project. If the project's rules forbid that, it asks you first, and a quick look skips it.

Where everything is:

- **Its instructions** come with the plugin and are not in your project. Read them in [`skills/checkup/`](skills/checkup/): `SKILL.md` is the workflow, and each check has its own file. If you copied Kitbag in, they are in `.claude/skills/checkup/`.
- **Your rules for it** go in the project's `.rules`: what is worth fixing here, what to leave alone, and what it may not read. It also follows `AGENTS.md` and `CLAUDE.md`. Your rules win over its instructions.
- **What it found** is saved in the project's Git folder, in `.git/kitbag-checkup/`. It stays on that computer and is never committed.

## Already have a memory bank?

Kitbag works with the bank you have. Setup never replaces, merges or edits an existing `memory-bank/` file, `.rules`, `AGENTS.md` or `CLAUDE.md`: it reports them and leaves them as they are. The one exception is `setup move`, which puts new workflow names into `AGENTS.md` or `CLAUDE.md` after you have seen the diff. `start` reads the seven files by name, so a bank with the same file names works as it is, and any file it cannot find is reported as missing, not invented.

If the project already has a command or workflow with the same name as one of Kitbag's, such as its own `start`, setup stops and names the file. Nothing is deleted or disabled for you. Rename or remove yours, or keep it and use the plugin, whose commands carry a `/kitbag:` or `/kitbag-delivery:` prefix and so cannot clash.

## Several projects in one folder

One bank per repository, at its top folder.

- **A folder holding several separate repositories:** set Kitbag up in each one, and open the session inside the one you are working on. If you open it in the parent folder instead, `start` lists the projects it finds below and asks which one the session is for. It does not create a bank in the parent.
- **One repository with several apps inside:** one bank covers the whole repository. Opened in a subfolder, `start` uses the bank at the top of the repository.

There is no view across projects yet.

## Coming from 0.12 or earlier

Version 0.13 went from 25 workflows to 12. Your memory bank, `.rules` and `AGENTS.md` are not affected.

| Before | Now |
|---|---|
| `discover`, `from-prd`, `init-memory` | `setup` |
| `security-check` | `review security` |
| `preflight` | `review ready` |
| `review-gate`, `codex-loop` | `review loop`. One budget: two rounds, and a third only for a serious security, sign-in or data-loss problem that is still open. |
| `ask-codex` in a loop | `review loop plan <file>` |
| `pr-comment` | Built into `file-pr` and `babysit-pr`. Ask for a comment in plain words. |
| `diagnose`, `grill`, `retro` | Removed. The originals are in [mattpocock/skills](https://github.com/mattpocock/skills). |
| `modernize-pr` | Removed. The original is in [tstack](https://github.com/t3dotgg/tstack). |
| `polish`, `verify-map` | Removed. Still in [version 0.11.0](https://github.com/gusfeliciano/kitbag/tree/v0.11.0/skills). |

**Plugin:** `kitbag` now holds the memory bank only, so add the pack to keep the rest:

```bash
claude plugin marketplace update kitbag
claude plugin update kitbag@kitbag
claude plugin install kitbag-delivery@kitbag
```

If you installed `kitbag` for one project instead of for yourself, run the last two commands in that project and add the same `--scope project` or `--scope local` to both.

**Copied in:** nothing changes until you act. To switch to the plugin, see [From copied files to the plugin](#from-copied-files-to-the-plugin). To stay with copies, check that you have not edited Kitbag's folders under `.claude/skills/`, delete them, `_shared` included, and paste the setup prompt again. If you keep `modernize-pr`, keep `pr-comment` too and choose the delivery pack.

Setup never edits `.rules`, and only `setup move` edits `AGENTS.md`. If either names an old workflow, change it to the new name.

## Remove it

- **Plugin:** `claude plugin uninstall kitbag-delivery` if you added the pack, then `claude plugin uninstall kitbag`. If you installed them for one project, run both in that project with the same `--scope project` or `--scope local`.
- **Copied in:** delete the workflow folders setup created under `.claude/skills/`, including `_shared`.

Either way, `memory-bank/`, `.rules` and `AGENTS.md` are yours and stay where they are.

## Credits

Several workflows are adapted from other people's work, under the MIT license. Each folder that holds adapted text carries the original license file.

- [tstack](https://github.com/t3dotgg/tstack) by Theo Browne: `full-send`, `full-stop`, parts of `review`'s loop (from `sol-loop`), `file-pr`, `babysit-pr` (with its `pr-wait` script, unchanged), and the rules for GitHub comments.
- [mattpocock/skills](https://github.com/mattpocock/skills) by Matt Pocock: the evidence and merge-danger sections of `file-pr`.

The idea for `checkup` comes from [prompts that Theo Browne shared on X](https://x.com/theo/status/2136193752117252340) in December 2026. Its text is Kitbag's own.

## Status

Early. Tested with the Claude Code command-line tool. `checkup` is new: the quick look, the in-depth `tests`, `speed` and `code` checks and a review by Codex have been tried there, on small made-up projects. The in-depth `agents` and `backlog` checks have not. The Claude desktop app loads the plugin, but little has been run there. In Codex, `start` and `review` have been run from the plugin and `update-memory` from copied files, all on small projects.

## License

MIT. See [LICENSE](LICENSE).
