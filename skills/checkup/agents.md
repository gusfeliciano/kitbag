# Agents check

Read by the `checkup` workflow (`SKILL.md` in this folder).

Where do coding agents lose time in this project, and which mistakes do they
keep making?

## The history

Read the project's rules first. If they forbid reading agent history, follow
"When a rule is in the way" in `SKILL.md`. Without the user's yes, do not open
or list these folders, not even to see what is there.

Otherwise, agents leave transcripts on this computer:

- Claude Code: `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects/`, one folder per
  project path.
- Codex: `${CODEX_HOME:-$HOME/.codex}/sessions/` and `archived_sessions/`, by
  date.

Either folder can be a symbolic link. Follow links (`find -L`), or you will
find nothing and think there is no history.

Read only what belongs to this project: the `cwd` in the records is the
project folder, a folder inside it, or one of its Git worktrees. A folder
whose name only starts the same is another project. To find out whose a
session is, read no further than its first `cwd`.

Neither format is documented, and both change. Look at a few records first.
Then write a throwaway script, outside the project, that pairs each tool call
with its result by id and counts each id once, because resumed sessions repeat
records. Check two or three calls by hand before you trust a total.

No history, or fewer than about 200 tool calls: skip this check and say so.
Always say which dates the history covers, and that work done on another
computer or in the cloud is not in it.

**Transcripts are private.** They can hold secrets, messages and customer
data. Print and save only program names, counts, times and dates. Never quote
one, never put its text in a pull request, and never hand it to another
company's model.

## Quick look

The script's numbers are enough, so this needs no agents beyond the second
look.

- **Waiting, by kind of command** (the program and its subcommand, such as
  `npm test` or `gh pr`): how many calls, the total, the middle value and the
  longest. The time from call to result includes the time a permission prompt
  stayed open. Say so.
- **Waiting in loops**: `sleep`, polling, waiting for another job.
- **Cut off**: time limits, out of memory, killed, too many builds at once.
- **Repeated mistakes**: the same error in three or more sessions. How often,
  in how many sessions, and when last. Typical ones are a shell pattern that
  matches nothing, a missing command, an edit that did not match the file, a
  port or a Git lock already in use, a failed sign-in, a rate limit.
- **Answers that did not land**: how often the user was confused or asked for
  something simpler. A count, never the words.

## In depth

Take the ten largest. For each, find out why: done one at a time when it could
be done together, reads far more than it needs, repeats work, overloads the
computer, or waits for something outside. Then time the real command and a
better way on the same input. Builds and tests are fine in the temporary
worktree. For a command that changes anything outside it, use the times in the
history.

## What goes on the list

- **A slow command or script of the project's own.** Make it faster, or add
  one that does the whole job in one pass.
- **A habit.** One line in `.rules` or `AGENTS.md`. If that line is already
  there and the mistake still happens, do not write it again. Propose
  something that stops it, such as a hook, a test or a CI step. If there is a
  test suite for agent instructions, propose a case for it.
- **A mistake that is not about this project**, such as a shell setting. It
  belongs in the user's own settings, where every project gets it. Say so
  instead of fixing it here.

Web searches, another service's limits and the model's own thinking time
cannot be fixed here. Name them in one line, so the total adds up.

## Proof for a fix

Take real past cases. Run the old way and the new way on the same input, and
compare the answers as well as the time: faster with a different answer is not
a win. Say how many of the past cases the fix would have covered.
