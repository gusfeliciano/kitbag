# Set up Kitbag in a project without the plugin

These steps copy Kitbag's files into one project. They are written for an agent (Claude Code) working in that project, with this folder available as the **source**. The project is the **target**. Nothing here installs a plugin, runs a script from the source, commits, or pushes.

Codex is not covered yet: the copied workflows are tested in Claude Code only.

To switch a project that already has copies over to the plugin, do not use this file. Install the plugin and run `/kitbag:setup move` in the project. It has its own plan and its own yes, and it is the only part of setup that edits an existing `AGENTS.md` or changes the text of a `CLAUDE.md`.

## Step 1. Look first, change nothing

In the target, check:

- Git status, and whether the target is a Git repository at all.
- Whether a command file exists with the name of a workflow this setup would bring: `.claude/commands/<name>.md`, for every workflow in the core set, and in the delivery pack if the user chose it (Step 3).
- Each path in the tables in Step 3.
- Whether `.claude`, `.claude/skills`, `memory-bank`, or any other folder on the way to a target path is a symbolic link, and whether every target path, fully resolved, stays inside the project.
- Instruction files: `AGENTS.md`, and any `CLAUDE.md`, `.claude/CLAUDE.md` or `CLAUDE.local.md`, in the project or in a folder above it.
- Whether the project has a GitHub remote (`git remote -v`). If it does, whether the repository is public and whether an organisation owns it (`gh repo view --json visibility,isInOrganization`); if `gh` is missing or that fails, both are unknown.

## Step 2. Stop if something is in the way

If any command file from the second bullet exists, **stop and write nothing**, whoever wrote it. Claude Code runs a workflow folder in place of a command file of the same name, so creating the folder would silently replace what that command does. Name the files and say the user decides what happens to them; setup deletes and disables nothing.

If any folder on the way to a target path is a symbolic link, or any target path resolves outside the project, **stop and write nothing**. Say which path, and that setup only writes inside the project itself.

## Step 3. Build the plan

**Choose what to copy.** The core set is always copied. The delivery pack is optional: ask the user once whether they want it, unless they already said. If they have no preference, copy the core set only. If any of its workflows already exists in the target, the pack counts as chosen.

| Delivery pack | Needs |
|---|---|
| `breakdown`, `ask-codex`, `review`, `checkup`, `file-pr`, `babysit-pr`, `cleanup-worktrees`, `full-stop`, `full-send` | The GitHub command-line tool `gh` for the pull-request workflows; `babysit-pr` also needs `python3`. `ask-codex` and the loop in `review` need the Codex command-line tool. `full-stop` and `full-send` use it when it is there: without it, a fresh Claude session reviews the change and `full-send` does not merge |

The pack is copied whole or not at all, because its workflows call each other.

**Choose the GitHub mode.** Ask once whether this is a **work** or a **personal** project, unless the user already said or `AGENTS.md` already has a `Mode:` line under `## GitHub`. Suggest work when an organisation owns the repository or that is unknown, personal when a person owns it, and nothing when there is no GitHub remote (Step 1); it is only a suggestion. Work: agents never commit to or push the default branch. Personal: they do, when the user asks. Every other GitHub rule in `AGENTS.md` is the same in both. The answer sets the first line of the `## GitHub` section in `AGENTS.md`.

**Core set.** Compare each source path with its target path.

| Source (in this folder) | Target (in the project) |
|---|---|
| `skills/start/` | `.claude/skills/start/` |
| `skills/brief/` | `.claude/skills/brief/` |
| `skills/update-memory/` | `.claude/skills/update-memory/` |
| `skills/setup/` | `.claude/skills/setup/` |
| `skills/_shared/` | `.claude/skills/_shared/` |
| `skills/_shared/templates/memory-bank/<each of the seven files>` | `memory-bank/<same name>` |
| `skills/_shared/templates/dot-rules` | `.rules` |
| `skills/_shared/templates/AGENTS.md` | `AGENTS.md` |

**Delivery pack, if chosen.** Each of its workflows adds one row: `skills/<name>/` to `.claude/skills/<name>/`, copied with everything inside it.

Give every target path one status:

- **CREATE**: the target does not exist.
- **SAME**: the target exists and is identical. Nothing to do.
- **KEEP**: the target exists and differs. It is left exactly as it is.

Rules that have no exceptions:

- A file under `memory-bank/`, `.rules`, or `AGENTS.md` that already exists is always **KEEP** or **SAME**. It is never replaced, merged, or edited by setup.
- A workflow folder under `.claude/skills/` that already exists and differs is **KEEP**. Show what differs (`diff -r`), and say the user can replace it themselves after reviewing; setup does not.
- The delivery pack calls workflows in the core set, such as `update-memory`. If the core set is blocked, the pack is not created either: it is created only when every core workflow will be present afterwards, either already there and **SAME**, or **CREATE** in this same plan.
- Each set is created whole or not at all. The core set is one set, and the delivery pack is one set. If any workflow folder in a set is **KEEP**, no workflow folder of that set is created: its workflows call each other, and a mixed set could call a file that is not there. Report the set as blocked, show what differs, and let the user decide. A blocked delivery pack does not block the core set.
- The workflows depend on `.claude/skills/_shared/`. If that folder exists and differs, it is **KEEP**, and then no workflow folder is created either: say that the existing `_shared` folder does not match this version, show what differs, and stop for the user to decide. A workflow is only ever created next to a `_shared` folder that is **CREATE** or **SAME**.
- Also compare by purpose, not only by name: if the project has its own session opener or memory updater under another name (in `.claude/skills/`, `.claude/commands/` or `.agents/skills/`), report it in the plan. Setup deletes and disables nothing.

An older Kitbag copy: if the target holds Kitbag workflows from an earlier version, the rules above block the update, because `_shared` and most workflows differ. That is expected. Say it is an older copy, create nothing, and give the user these steps: check that none of Kitbag's own folders under `.claude/skills/` holds edits they want to keep; delete those folders, `_shared` included; run setup again. The bank, `.rules` and `AGENTS.md` stay. Mention the other way too, `/kitbag:setup move`. Name the exact folders: the ones in this file's tables that are really there. Setup deletes nothing.

Version 0.13 merged or removed these. List any that is under `.claude/skills/` and came from Kitbag as **RETIRED**, with what replaces it:

| Retired folder | Now |
|---|---|
| `discover`, `from-prd`, `init-memory` | `setup` |
| `security-check` | `review security` |
| `preflight` | `review ready` |
| `review-gate`, `codex-loop` | `review loop` |
| `pr-comment` | `_shared/pr-comment.md`, used by `file-pr` and `babysit-pr` |
| `diagnose`, `grill`, `retro`, `modernize-pr`, `polish`, `verify-map` | nothing. The user may keep these; `modernize-pr` also needs the old `pr-comment` folder and the delivery pack |

Memory bank visibility:

- The bank, `.rules` and `AGENTS.md` are committed with the code: anyone who can read the repository can read them, including internal decisions written there later. Say so in the plan.
- If the repository is public, or it is on GitHub and its visibility is unknown, ask before creating them: create them and keep internal details out of them; keep the bank and `.rules` out of Git on this machine; or stop. For the second choice, show the lines `memory-bank/` and `.rules` for the user to add to Git's local exclude file (`git rev-parse --git-path info/exclude` prints its path), and say the bank is then not shared with anyone. Setup does not write them.

Instruction files:

- If `AGENTS.md`, `.rules` or a `CLAUDE.md` names a retired workflow, list those lines and what each should name now, for the user to change. Setup does not edit them.
- If `AGENTS.md` exists, it is **KEEP**. Show the template's "Kitbag workflows" section, and its "GitHub" section with the chosen mode unless the file already has a `## GitHub` section, and suggest the user add them themselves if they want them.
- If a `CLAUDE.md`, `.claude/CLAUDE.md` or `CLAUDE.local.md` exists, in the project or in a folder above it, Claude Code reads that file instead of `AGENTS.md`. Leave it as it is. For one inside the project, propose in the plan one added line for the user to approve separately: an import that makes Claude Code load `AGENTS.md` every session, `@AGENTS.md` in a file at the project root or `@../AGENTS.md` in `.claude/CLAUDE.md`. Show it as a diff. If the file already imports `AGENTS.md`, propose nothing; if it has the older line `Read AGENTS.md at the start of every session.`, propose replacing that line with the import. For one above the project, only tell the user: an import there would point at the wrong folder, so suggest setting **Project instructions** to `claude-md-and-agents-md` in `/config`, which loads both files. Never edit a file outside the project. Never create a `CLAUDE.md`.

Permission rules (offered separately):

- In work mode, offer the rules in `skills/_shared/templates/permissions.json`. In personal mode, say they exist and offer them only if the user wants them.
- Say what they do: Claude Code asks before every push, pull request, merge, comment and GitHub API call, and refuses force pushes and repository deletion. Pushes with `--force-with-lease`, which some workflows use on their own branch, are asked about, not refused. Without such rules, auto mode pushes to any branch, the default branch included, without asking. With them, `full-stop` and `full-send` stop for a yes at each push.
- Say what they do not do: the Claude Code docs say these rules are not a security boundary, and a form such as `git -C . push` gets past them. Branch protection on GitHub is what reliably stops a push or merge.
- Let the user pick where they go: `.claude/settings.json` (everyone who clones the project), `.claude/settings.local.json` (this person, this project), or their own user settings, `~/.claude/settings.json` or the one under `$CLAUDE_CONFIG_DIR` if that is set (this person, every project). The user settings file is outside the project; it is the one file outside the project setup may write, and only with this yes.
- Show the result as a diff and ask for its own yes, apart from the file list. Add the entries to the file's `permissions.ask` and `permissions.deny` lists, skipping any already there, and never remove or change anything else. If the file is not valid JSON, stop and show it.

## Step 4. Show the plan and wait

Show one list: every target path, its status, and whether Git will see it (tracked, untracked, or ignored). Above it, show the GitHub mode and whether the repository is public, private, internal, not on GitHub yet, or unknown. Then ask: **"Create these files?"** and wait. Write nothing before a clear yes.

If every path is **SAME** or **KEEP**, say there is nothing to create and stop.

## Step 5. Create only what was approved

- Copy each **CREATE** path. Create parent folders as needed. In a new `AGENTS.md`, set the first line of the `## GitHub` section to the chosen mode, as the comment under that section shows; copy everything else as it is. Keep `rotate-check.sh`, `setup/scripts/old-copies`, `review/scripts/review-ledger` and `babysit-pr/scripts/pr-wait` executable, and do not edit `pr-wait`.
- Touch nothing else. Do not edit `.gitignore`, Git settings, or any existing file, unless the user approved the one-line `CLAUDE.md` change or the permission rules in Step 3.
- Do not commit or push.

## Step 6. Report and hand over

List what was created. Then say:

- Claude Code finds new workflows when a session starts, so **open a new session** in this project.
- In the new session, run `/start`. A blank bank routes to `setup`, which fills it from an idea, a spec or the existing code and shows its proposals before writing anything.
- The other workflows are called the same way, by name: `/brief`, `/update-memory` and so on.
- To add the delivery pack later, run the same setup prompt again. To update to a newer version, delete Kitbag's folders under `.claude/skills/` first, after checking them for edits: setup never replaces a file that differs.
