# Move a project to the plugin

Read by the `setup` workflow (`SKILL.md` in this folder) for `setup move`.

Where a path here shows the `CLAUDE_SKILL_DIR` placeholder, read it as the folder this file is in, and write out the real folder when you run a command.

This project has workflows copied into `.claude/`, from an earlier Kitbag or an older kit. Replace them with the installed plugin, once, and lose nothing the user wrote or set up on purpose.

**Allowed writes**, all of them only after the yes in step 4:

- Copied workflows, removed only by `${CLAUDE_SKILL_DIR}/scripts/old-copies remove`. Never delete one yourself.
- The project's instruction files (`AGENTS.md`, `CLAUDE.md`, `CLAUDE.local.md`, `.claude/CLAUDE.md`), and in them only four things: the lines that name what was removed, the Kitbag section and the import line in step 3, and one line for each edit you carry over in step 2. Never edit one that is a link to a file outside the project. This is the one time setup edits an existing `AGENTS.md`.

`memory-bank/`, `.rules`, `.agents/` and every workflow the user wrote stay as they are. Do not commit, push or install anything. You do not need to read the memory bank for this.

## 1. See what is there

This has to run from the plugin. If the folder this file is in is inside the project, stop: show the install line from step 3, and say to open a new session and run `/kitbag:setup move` there.

Run this in the project. It changes nothing, and it needs a connection, because it compares every copy with the published history of the kit it came from:

```bash
"${CLAUDE_SKILL_DIR}/scripts/old-copies" list
```

If it refuses, report what it says and stop. If it finds no copies, or says this is a subfolder, report that and stop: there is nothing to move here and no file to edit. If it says the `kitbag-delivery` plugin is needed and your list of available skills has no `kitbag-delivery:` workflows, stop too: show `claude plugin install kitbag-delivery@kitbag`, and say to open a new session and run this again. Carry on without the pack only if the user says they no longer want those workflows.

## 2. Settle what the script cannot

- **`ANOTHER TOOL`:** that tool loses these workflows, because it cannot read the plugin. Whether that is acceptable is the user's decision. Ask it by itself, before the plan, name the tool and the file, and wait. If it is not acceptable, stop here: this project keeps its copies.
- **`SETTINGS NAME THESE COPIES`:** a hook that runs a removed file fails after the move, and a permission rule for it stops matching. Do not edit the settings. Name the hook or rule in the plan and say what stops working, so the user can fix it or keep that copy.
- **`DECIDE`:** run `old-copies diff`, and read the new text it names. Where it says a file was never published, read that whole file, because `diff` does not show it. Then, for each copy, one of these is true:
  - It is the user's own work under a kit's name, not an edit of a published version. Leave it, which needs no option, and say so in the plan.
  - The new version says the same in other words, or the edit only mattered inside a workflow that nothing replaces. Nothing is lost: remove the copy with `--edited NAME`.
  - The project still needs the edit and the new version lacks it. Carry it over as one line in the file step 3 says to write in, under "Ground rules" if it has that heading, and remove the copy with `--edited NAME`. If it does not fit in a line, or the project has no instruction file, leave the copy.
- **Nothing replaces them:** recommend removing these too, unless the project shows one is in use, for example files it writes. `--keep NAME` leaves one, along with the copies it needs, so say which those are.
- **`KEEP`, not from a kit:** right for workflows the user wrote. If several look like parts of one kit, ask where they came from and add `--from owner/repo`.
- **`ALSO NAMED HERE`:** read those lines. A decision recorded there about how this project keeps its workflows is the user's own. Quote it in the plan with its date and say that the move replaces it.

Run `list` again with the options you settled on. The plan id it prints covers exactly the files it will remove. If it now says the `kitbag-delivery` plugin is needed and you do not have it, stop as in step 1. If it prints no plan id, nothing would be removed: say so and stop, without editing any file.

## 3. Draft the instruction file change

Fix the lines under `INSTRUCTION FILES TO UPDATE`, add the lines you carry over from step 2, and leave the rest of each file word for word.

**Write where Claude Code will read it.** `WRITE IN` names the file for the Kitbag section and for the lines you carry over. Claude Code skips `AGENTS.md` when there is also a `CLAUDE.md` that does not import it, so what you write there would never reach it. Two cases need more:

- **`WRITE IN` names a `CLAUDE.md`, and a line shown under it tells Claude to read `AGENTS.md` at the start**, such as `Read AGENTS.md first`: the project means `AGENTS.md` to count. Write in `AGENTS.md`, and replace only that instruction with the import `@AGENTS.md`, so Claude Code loads the file every session. Keep what else the line says. In `.claude/CLAUDE.md` the import is `@../AGENTS.md`. A line that only mentions `AGENTS.md`, or sends other agents there, does not count.
- **`WRITE IN` names a file that Claude Code skips:** what is in the way is not yours to edit. Write there all the same, and say in the plan what the user can do so that Claude Code reads it. For a `CLAUDE.local.md`: add the line `@AGENTS.md` to it. For a file above or outside the project: set **Project instructions** to `claude-md-and-agents-md` in `/config`, which loads both.

Then make these changes:

- **The Kitbag section:** in the file you write in, put this in place of the section that lists the copied workflows, or at the end if there is none. If that section also lists workflows that stay, keep it for those and put this one after it. Leave out the delivery sentence and its part of the install line if the pack is not used here. If the project keeps no `memory-bank/` on purpose, say which workflows it uses instead of `/kitbag:start`, `/kitbag:update-memory` and `/kitbag:setup`, and not to use those three here. If there is no `WRITE IN` line, the project has no instruction file: do not create one, and say in the report that nothing in the project tells a new computer to install the plugin.

  ```markdown
  ## Kitbag workflows

  These come from the Kitbag plugin, which is installed once on each computer, not from files in this project. `/kitbag:start` opens a session from the bank, `/kitbag:brief` says where a running one stands, `/kitbag:update-memory` refreshes the bank, and `/kitbag:setup` fills a blank one. The delivery pack covers planning, review and pull requests, such as `/kitbag-delivery:review`. Your list of available skills shows them all.

  If they are missing, ask the user to run this in a terminal and open a new session: `claude plugin marketplace add gusfeliciano/kitbag && claude plugin install kitbag@kitbag && claude plugin install kitbag-delivery@kitbag`
  ```

- **When Codex has its own copies in `.agents/skills/`:** Codex still uses the old names (`$start`), so keep that section and edit it line by line. In each line, change the Claude name and keep the Codex name and the description. Where nothing replaces the Claude name, keep the line with the Codex name alone. Then add the second paragraph above, the install line, under the list. Not in an `AGENTS.md` that Claude Code skips: there, only edit the lines, because the whole section above goes in the file you write in.
- **Anywhere else, in every instruction file:** put the new name in place of the old one, and remove a sentence that sends an agent to a file that will be gone.

## 4. Show one plan and wait

```text
MOVE PLAN: [project]
REMOVE: [n workflows, n files]: [names]. The plugin replaces them.
REMOVE, NOTHING REPLACES THEM: [name: what it did, in a few words]
REMOVE, EDITED: [name: what was edited, and why nothing is lost or where it goes]
KEEP: [name: why]
REPLACES A DECISION: [the decision and its date]
BACKUP: every file is copied to [folder] before it is removed
PLAN ID: [id]
```

Leave out a line that has nothing in it. Under it, show the instruction file change as a diff. If the Kitbag section does not go in `AGENTS.md`, or Claude Code will not read it there, say why in a sentence. If you add the import, say that Claude Code will load `AGENTS.md` every session from then on. Then say both of these in plain words:

- Install Kitbag on every other computer, and tell anyone else who works on this project, before this change reaches them. Without the plugin, the workflows are missing there.
- Claude Code in the cloud does not load plugins installed on a computer. These workflows are gone there unless the plugin is added to the user's Claude account.

End with **"Go ahead with this move?"** and wait. One yes covers the whole plan. If the user changes any part of it, run `list` again and show the new plan.

## 5. Do it

1. Run `old-copies remove --plan <id>` with the same options as the `list` that printed the id. It copies everything first, the instruction files too. If it refuses (exit code 3), nothing has changed: go back to step 2. If it stops partway (exit code 4), some files are already gone: edit nothing, and go straight to the report.
2. Make the instruction file change you showed.
3. Run `old-copies list` once more, with the same `--from` and `--keep` options and without `--edited`. It should show nothing to remove, no instruction line that your change was meant to fix, and no missing install line. Fix one you missed. Anything else it shows goes in the report, not into the files.

## 6. Report

```text
MOVED: [project] now uses the Kitbag plugin
REMOVED: [n workflows, n files]
KEPT: [names and why, or "nothing"]
CHANGED: [the instruction files]
STILL NAMES OLD FILES: [file:line, or "nothing"]
UNDO: [the command the script printed, exactly]
NOT DONE: nothing is committed
```

Say with the undo command that it also puts the old instruction files back, so it would overwrite edits made to them since. If the script stopped partway, lead with that and with the undo command.

Then say: open a new session, where `/kitbag:start` replaces `/start`, and run `/kitbag:update-memory` when the work is done, so the bank records that this project moved to the plugin.
