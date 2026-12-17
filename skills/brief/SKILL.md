---
name: brief
description: "Say in plain words where a running session stands: what was asked, what is done, what is not, what was not checked, and what is waiting on the user. Use when the user says \"brief me\", \"give me a brief\", \"where are we\", \"where do we stand\", \"catch me up\", or asks for a status in the middle of long work."
---

# Brief

Tell the user where this session stands, in plain words, so they can come
back to it after working somewhere else and know in under a minute what
happened and whether anything needs them.

Arguments the user gave with the call (Claude Code substitutes them here: [$ARGUMENTS]; in Codex they are in the user's message after the skill name). `short` gives the three-line version. `full` adds the detail lines. Any other words name the one part of the work to brief on.

Call it as `/brief` in Claude Code or `$brief` in Codex.

## Trigger

Use it in the middle of a session, whenever the user asks where things
stand. It is made for long sessions and for a user who has several running.

Do not use it to open a session (`start` reads the memory bank and does
that), to record the session in the bank (`update-memory`), or to look for
what went wrong (`retro`).

## Required reads

1. The session itself: what the user first asked for, every later request
   and change of mind, each yes or no they gave, and anything still
   unanswered. If earlier parts of the session were summarized, read the
   summary as a claim, and check what you can in step 2.
2. The state the session left, read now and not remembered:
   - `git status -sb`, the current branch, and the commits made since the
     session began;
   - any pull request the session opened or touched, with its state and
     checks, when `gh` is available;
   - work still running: background commands, subagents, other sessions
     this one started, watchers;
   - the last result of each check the session ran (tests, build, lint,
     validation), and whether anything changed after it ran.
3. Nothing else. The brief is about this session. Do not read the memory
   bank or explore the code to write it.

## Allowed writes

None. Run read-only commands only. Do not stop, restart or change work that
is running, and do not fix what the brief turns up: say it, and carry on.

## Workflow

1. Do the Required reads. Reading state takes a few commands; do not turn
   the brief into new work.
2. Sort everything the user asked for into exactly one place:
   - **Done and checked**: finished, and you saw the proof in this session
     (a check passed after the last change, the page loaded, GitHub shows
     it merged).
   - **Done, not checked**: finished as far as you know, with nothing run
     since that proves it. A check that passed before a later change
     belongs here.
   - **Not done**: started and unfinished, not started, skipped, or
     dropped. Say which, and why in a few words.
   - **Waiting on you**: a question, an approval, a choice, or a step only
     the user can take. Give each its own line, with the choices.
3. Write the brief in the Output contract's shape, by the rules below.
4. After the brief, go back to what you were doing. If the work is waiting
   on the user, end with that one question and stop.

## How to write it

- Plain words. Say what the thing does for the user, not what it is called
  inside the code. No commit ids, no file paths, no command names, unless
  the user asked for `full`.
- One line per item, and the outcome first: "Login page works on phones",
  not "Worked on the login page".
- Start with the one sentence the user most needs: the state of the whole
  job. If something is broken or blocked, that sentence says so.
- Never round up. "Done" means done and checked. Anything else carries its
  qualifier in the same line: not checked, half done, failing, skipped.
- Count, do not list, when there are many of the same thing: "14 of 20
  pages moved; 6 left" and then the ones that matter.
- Keep it to what fits on one screen: about fifteen lines. Leave out a
  heading that has nothing under it, except `WAITING ON YOU`, which says
  "Nothing" when that is true.
- Report what changed outside this folder: anything pushed, posted,
  merged, deleted or sent. The user needs to know what cannot be quietly
  undone.
- If you are not sure something happened, say so in that line. Do not
  guess to make the brief look complete.

## Output contract

```text
BRIEF: <the whole job in one sentence, and its state>

ASKED: <what the user wanted, in their terms; later changes in a second line>
NOW: <what is happening at this moment: working on X | waiting on you | idle>

DONE AND CHECKED:
- <outcome>
DONE, NOT CHECKED:
- <outcome> (<what would prove it>)
NOT DONE:
- <item> (<unfinished | not started | skipped | dropped>: <why>)
OUTSIDE THIS FOLDER: <pushed, merged, posted, deleted or sent; or "Nothing">
WAITING ON YOU:
- <the decision or step, with the choices>

NEXT: <what happens next if the user says nothing>
```

`short` is three lines: `BRIEF`, `WAITING ON YOU`, `NEXT`.

`full` adds, under each item, one indented line of detail: the branch, the
pull request, the file, or the check that was run.

## Stop conditions

- You cannot tell what the user originally asked for, because the start of
  the session is gone and no summary covers it: say that in `ASKED`, brief
  on what you can see, and ask what the goal was.
- The state you read contradicts what the session believed (a change that
  is missing, a branch that moved, a check that now fails): put it first,
  in the `BRIEF` line, and do not carry on with the work until the user
  has seen it.
- The user asks for the brief and for a change in the same message: give
  the brief first, then do the change.
