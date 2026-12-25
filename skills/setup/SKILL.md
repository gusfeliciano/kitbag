---
name: setup
description: "Set up a Kitbag memory bank in a project: plan it, create the blank files, then fill them from a rough idea, a PRD or spec, or the existing code. Use when the memory bank is missing, blank, template-only or partly filled, or when the user asks to create, seed or initialize the memory bank, or to define a new project from an idea or a PRD. `setup move` switches a project from copied workflow files to the installed plugin."
---

# Setup

If a path in this file still shows the `CLAUDE_SKILL_DIR` placeholder instead of a real folder (Codex does not fill it in), read the placeholder as the folder this file is in.

Give this project a memory bank with real content in it. Look first, show a plan, create only the blank files that are missing, then fill them from the best source there is.

Arguments the user gave with the call (Claude Code substitutes them here: [$ARGUMENTS]; in Codex they are in the user's message after the skill name). A path names the PRD or spec to use. `idea`, `spec` or `code` names the source to fill the bank from. Either is an answer the user has already given; the plan and its approval still come first.

**`move`**, or a request to switch this project from copied workflow files to the plugin: read `${CLAUDE_SKILL_DIR}/move.md` and follow it instead. Nothing below applies to it.

Stay read-only until the user approves. An initialized bank is kept exactly as it is.

## Plan

1. Find the project first, unless `start` sent you here and has already done it: follow "Find the bank first" in Step 1 of `${CLAUDE_SKILL_DIR}/../start/SKILL.md`. Use the bank at the top of the repository when there is one, and when this folder holds several projects, ask which one and wait. Never create a bank in the parent folder unless the user asks for one in so many words.
2. Orient: whether there is product code here (the memory bank, `.rules`, instruction files and anything under `.claude/` or `.agents/` do not count), a PRD or spec, which instruction files exist (`AGENTS.md`, `CLAUDE.md`), and the state of each bank file. Also whether the project has a GitHub remote (`git remote -v`), and if it does, whether the repository is public and whether an organisation owns it (`gh repo view --json visibility,isInOrganization`); if `gh` is missing or that fails, both are unknown.
3. Ask only what you could not detect and the user has not already said: one short question per message, waiting for each answer, at most five in total. When `AGENTS.md` will be created, one of them is the GitHub mode: is this a **work** or a **personal** project? Work: agents never commit to or push the default branch. Personal: they do, when the user asks. Suggest work when an organisation owns the repository or that is unknown, personal when a person owns it, and nothing when there is no GitHub remote.
4. Produce:

```text
SETUP PLAN:
- Bank: [missing / blank / partial / initialized]
- Stage: [idea / spec, no code / code / code + spec] (evidence: [paths])
- Instructions: [AGENTS.md and any Claude instruction files found]
- Repository: [public / private / internal / not on GitHub yet / unknown]; the bank is committed with the code, readable by anyone who can read the repository
- GitHub mode: [work / personal / not asked: AGENTS.md exists]
- Blank files to create first: [none / the missing ones of memory-bank/*.md, .rules and AGENTS.md]
NEXT: [fill from an idea | fill from a spec: <path> | fill from the code | fill from the code, with the spec: <path>] / resume
```

End with **"Continue with <next>?"** Then wait, unless the user has already told you to go ahead with this plan. Before you write anything:

- If core bank files, `.rules` or `AGENTS.md` are missing, copy only the missing ones from `${CLAUDE_SKILL_DIR}/../_shared/templates/` (its `dot-rules` file becomes `.rules`) after approval and before seeding. In a new `AGENTS.md`, set the first line of the `## GitHub` section to the chosen mode, as the comment under it shows. Never write over an existing file, and never create or edit a `CLAUDE.md`.
- If a bank is about to be created and the repository is public, or it is on GitHub and its visibility is unknown, ask first: create it and keep internal details out of it; keep the bank and `.rules` out of Git on this machine (show the lines `memory-bank/` and `.rules` for Git's local exclude file, whose path `git rev-parse --git-path info/exclude` prints; do not write them, and say the bank is then shared with no one); or stop.
- If `AGENTS.md` exists without a `## GitHub` section, show the template's section and suggest the user add it themselves.
- If a `CLAUDE.md`, `.claude/CLAUDE.md` or `CLAUDE.local.md` exists, in the project or in a folder above it, say in the plan that Claude Code reads that file instead of `AGENTS.md`. For one inside the project, show the import line the user can add so Claude Code loads `AGENTS.md` every session: `@AGENTS.md` in a file at the project root, `@../AGENTS.md` in `.claude/CLAUDE.md`. It replaces the older line `Read AGENTS.md at the start of every session.` if that is there. For one above the project, an import would point at the wrong folder: suggest setting **Project instructions** to `claude-md-and-agents-md` in `/config` instead.
- In work mode, once the blank files exist, offer once the permission rules in `${CLAUDE_SKILL_DIR}/../_shared/templates/permissions.json`. In personal mode, say they exist and offer them only if asked. Say what they do: Claude Code asks before every push, pull request, merge, comment and GitHub API call, and refuses force pushes and repository deletion; without them, auto mode pushes to any branch, the default branch included, without asking; with them, `full-stop` and `full-send` stop for a yes at each push. Say that the Claude Code docs call such rules not a security boundary, and that branch protection on GitHub is what reliably stops a push or merge. Let the user pick the project's shared `.claude/settings.json`, its `.claude/settings.local.json`, or their own user settings (`~/.claude/settings.json`, or under `$CLAUDE_CONFIG_DIR` if set). Show the change as a diff and write it only after its own yes: add the entries to `permissions.ask` and `permissions.deny`, skipping any already there, and never remove or change anything else. If the file is not valid JSON, stop and show it.

## Fill the bank

Pick one source by what the project has, then read its file and follow it in this session, carrying the answers you already have:

| The project has | Follow |
|---|---|
| An idea, with no spec and no code | `${CLAUDE_SKILL_DIR}/from-idea.md` |
| A PRD, brief or spec, and no code | `${CLAUDE_SKILL_DIR}/from-spec.md` |
| Code, with or without a spec | `${CLAUDE_SKILL_DIR}/from-code.md` |

Its proposals and approval come before any bank write, and in a partial bank it fills only the blank files. For code plus a spec, the code describes what exists and the spec stays planned intent. An initialized bank is never re-seeded: end with **"Where do you want to pick up?"** instead.

Do not start working on anything else until the user answers.
