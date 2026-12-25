# Loop mode

Read by the `review` workflow (`SKILL.md` in this folder), and by `full-send`
and `full-stop` for their review step. In this file, read the
`CLAUDE_SKILL_DIR` placeholder as the folder this file is in.

Parts adapted from tstack by Theo Browne (MIT); see LICENSE-tstack.

Get a plan or a diff through a review by the other model, in two rounds at
most, and stop. The reviewer only reads. You answer each finding with the
smallest fix or with evidence. A review that reviews its own fixes never ends:
each fix is new code, and new code always has something to say about it. This
mode counts the rounds in a file, limits what a later round may look at, and
says what happens when the rounds run out.

```text
review loop                      # the change on this branch
review loop 482                  # the change in PR 482
review loop plan docs/plan.md    # a plan file
review loop status               # where this change stands; reviews nothing
```

## Trigger

Use it when:

- the project's rules (`AGENTS.md`, `CLAUDE.md`, `.rules`) require a review by
  another model before a commit, a push, or work on a plan;
- the user says "review loop", "codex loop", "sol loop" or "review gate", or
  asks for a review in a loop until both models agree;
- `full-send` or `full-stop` reaches its review step;
- you are about to ask for another review of a change that has already been
  reviewed in this session or an earlier one. Check the ledger first.

Do not use it for a review the user asked for once (one pass, in `SKILL.md`),
or for a second opinion on a decision
(`${CLAUDE_SKILL_DIR}/../ask-codex/SKILL.md`).

## Required reads

1. "Review budget" in `${CLAUDE_SKILL_DIR}/../_shared/cross-agent-review.md`.
   It holds the numbers and the rule this workflow enforces.
2. The project's own review rule, for which reviewer to call and how. If the
   project names none, use "Canonical invocation" in that same file: Codex when
   you run in Claude Code, Claude when you run in Codex. Never call your own
   CLI. Check that the reviewer is installed and signed in, and that no line in
   `.rules`, `AGENTS.md` or `CLAUDE.md` turns it off. If the user named a
   reviewer you cannot call, such as a "codex loop" asked for inside Codex, say
   which one you would use and get their OK first: the code goes to a different
   provider.
3. The ledger: `${CLAUDE_SKILL_DIR}/scripts/review-ledger status`.

## Allowed writes

- The ledger, through the script only. It lives under the Git directory, so
  Git does not see it.
- Edits to the files of this change, between rounds, to fix findings you
  verified. Never while a round is running.
- One temporary prompt file per round, outside the repository.
- Never `memory-bank/`, `.rules` or `AGENTS.md`. A finding about one of them is
  answered with a proposed diff the user approves, through `update-memory`.
  This holds when `full-send` or `full-stop` runs the loop too.
- No commit before the result says so, and no push during the loop. "It may be
  committed" means the review allows a commit. Commit or push only if the user,
  or the workflow running this one, asked for it.
- For a plan the user wants debated but not edited, no file in the project:
  keep the revisions in the conversation, name the change `plan:<short name>`,
  and put the current text in each brief. Only the ledger and the temporary
  prompt file are written.

## The change

One change gets one budget. The change is the work on the current branch, or
the plan file you name. These all belong to the same change and spend the same
budget:

- a fix for a finding;
- a fix for a failed check or a failed CI run;
- a new commit on the branch;
- a reworded plan.

A fix is not a new change. It is checked by the project's tests and, if rounds
remain, by one confirm round. Only the user starts a new budget for the same
work.

To find it, run `git status --short`. Do not stash, discard, or include
unrelated changes. Limit the review to the paths of this change if they
separate cleanly. A plan has no base: its text is the change. For code, find the
base after `git fetch origin`:

- For a PR: `gh pr view <n> --json baseRefName,headRefOid`. Check out the
  branch only if the working tree is clean. Confirm `HEAD` is the PR head, or
  ahead of it only by this change. The base is
  `git merge-base HEAD origin/<baseRefName>`.
- For local work: `git merge-base HEAD origin/<default-branch>`. With no
  remote, use a base the user names, or `HEAD` when only uncommitted changes
  are under review.

The change is everything from the base to the working tree in those paths,
including untracked files. Use one diff command for all rounds.

## Workflow

Call the script as `${CLAUDE_SKILL_DIR}/scripts/review-ledger`. For a plan, add
`--change plan:<path>` to every call.

### 1. Read the ledger

Run `status`. Do what its `GATE:` line says. If it says the gate has passed or
no rounds are left, do not start a round: go to step 5.

### 2. Round 1: the whole change

1. State the intent of the change in one or two sentences, and what is out of
   scope. Run the checks that cover it. Do not send code this change breaks.
   Note missing checks, and checks that already failed before the change, in
   the brief.
2. Run `start`. If it refuses, stop and report its message.
3. Run the reviewer, read-only, once. One reviewer only, and never two rounds
   at the same time. Do not add model or effort flags. Put this in the brief, after the project's own instructions:

   ```text
   Review only. Do not edit, commit, push, comment on PRs, start subagents, or
   call other AI CLIs.
   Repo: <abs path>. Base: <sha>. Intent: <intent>. Out of scope: <scope>.
   Checks: <results>. See: git diff <base> [-- <paths>]. New files not yet in
   Git: <explicit list of paths, or "none">.
   Read only what the review needs. Do not open .env files, credentials, keys,
   private data exports, or files outside the paths above unless a finding
   depends on a caller there.
   Find bugs, broken callers, and mismatches with the intent. Hold the change
   to the smallest one that works: flag code, tests or guards the intent does
   not need.
   Grade each finding by the case this change is meant to handle:
   high = the intended case is wrong, or a security, auth or data-loss defect.
   medium = a real bug users will hit within the intent.
   low = everything else: other paths, rare cases, small costs, extra
   compatibility, style.
   Report at most the ten most important findings. Give each a stable id
   (F1, F2, ...), a file and line, and a suggested fix.
   End with one line, VERDICT: APPROVE if nothing high or medium is open,
   otherwise VERDICT: CHANGES.
   ```

   For a plan, name the plan file in place of the base and the diff.

   Do not put secrets, credentials, or private data in a brief. Before you list
   an untracked file, check that it is not a secret, an environment file, or a
   data export; one that is stays out of scope, and you say so.

   Give the command a timeout long enough for a careful review: a long run is
   usually thoroughness, not a hang. A timeout, an error, an empty reply, or a
   reply with no VERDICT line is not approval, and it does not use up a round: make sure the process has
   stopped, run `void`, never `end`, then the same `start` command as before
   (with `--after-pass` if it had it) and the reviewer once more with the same
   brief.

4. Verify each finding against the code yourself, and re-grade it by those
   definitions whatever label it came with. Record every finding:

   ```bash
   review-ledger finding F1 high open "<claim, file:line>"
   review-ledger finding F2 low declined "<claim>"
   ```

   - **high or medium, and real:** `open`. You will fix it.
   - **high or medium, and wrong:** `disputed`, with your evidence in the text.
   - **low:** `declined`. It becomes a follow-up. It is not fixed now, and it
     never earns a round. A real security, authorization or data-loss defect is
     never low, even on a rare path.
5. Run `end`. Do what the `RESULT:` line says.

### 3. Fix

Make the smallest fix for each open finding. Prefer deleting or narrowing code
over adding a guard, a helper or an option. Add one focused test that fails
without the fix, if the intent needs it. Do not be afraid to push back: a
finding you can disprove is `disputed`, not fixed. Re-run the checks. Mark each
one: `finding F1 high fixed "<what changed>"`. If the fixes grew the change,
cut first.

### 4. Round 2: the fixes only

Skip this round when the fixes touched only comments, docs or formatting.
Otherwise run `start`, then the reviewer once, with the round 1 brief and:

```text
This is round 2, the last. You have no memory of round 1; this is the record:
<each finding: id, grade, fixed / disputed / declined, one line>
Changed since round 1: <files and lines>.
Look only at those lines and at the disputed findings. Mark each earlier id
resolved or still open. Raise a new finding only if it is in those lines and is
high or medium. Do not review the rest of the change again.
```

Record the answers, and drop any new finding outside the changed lines: write
it down as a follow-up with `declined`. Run `end`.

A third round exists for one case: a high security, auth or data-loss finding
is still open with evidence after round 2. Run `extend`, then one more round on
that finding alone. This is the one exception to the not-converging stop: the
round runs even when round 2 ended with as many open findings as round 1. The
script refuses `extend` when no high finding is open or disputed. Any other
extra round, anything beyond three, and any round after the review has passed,
needs the user's own words, passed with `extend --user-said`. The one exception
is a fix `full-send` or `full-stop` makes on the PR after the review passed: it
may spend a round the budget still has, with `start --after-pass`.

### 5. Stop

Run `status` and report it. There are three endings:

- **Passed.** Nothing high or medium is open or disputed, and you have no
  concern of your own. The change may be committed. List the declined findings
  as follow-ups.
- **Passed with unreviewed fixes.** The rounds ran out, you fixed what was left
  and the checks pass. The change may be committed. Say plainly which fixes no
  reviewer saw, wherever you report the review.
- **Needs the user.** A high or medium finding is still open or disputed, or
  the script said the rounds are not converging. Show each one with both sides
  in two or three lines, and wait. Do not start another round, do not ask a
  different reviewer, and do not open a new budget.

A pass allows a commit. It is the reviewer's approval only when the last VERDICT
is APPROVE and covers the current diff; say which one you have.

If the user, or the workflow running this one, asked you to push this change to
a PR, add one line to its description, above the attribution line, once the
push has succeeded and the PR's head is the commit you reviewed. Otherwise
leave the PR alone and give the line in your report: `Reviewed in a loop with <Codex | Claude>: <N> rounds.`, then
`Nothing high or medium left open.` or `Fixes no reviewer saw: <list>.` Name the
model or effort only if the reviewer's own output showed it.

After the commit, or when the user drops the change, run `close`. For a change
that goes to a PR, run it once the PR is merged or closed (with
`--change <branch>` if you have left the branch), so a fix made there still
belongs to this budget.

## Output contract

```text
REVIEW LOOP: <passed | passed with unreviewed fixes | needs the user | not run> (<n> of <budget> rounds)
CHANGE: <branch or plan path>
REVIEWER: <the command's tool, read-only> (model: <as printed | not shown>)
VERDICT: <the reviewer's last verdict: APPROVE | CHANGES>, on <head sha, or "uncommitted">
BASE: <sha>; diff before: <shortstat>; after: <shortstat>
FIXED: <id [grade] finding, fix> | none
FIXED, NOT RE-REVIEWED: <id [grade] finding, fix> | none
DISPUTED: <id [grade] finding, your evidence> | none
FOLLOW-UPS: <id [low] finding> | none
```

When the result is `needs the user`, follow it with both sides of each open
item.

## Stop conditions

Stop and report, without starting a round, when:

- the script refuses `start`. Its message is the reason;
- the reviewer is missing, not signed in, blocked, or turned off by the
  repository's rules ("Policy" in `cross-agent-review.md`). Say that no review
  happened. A project rule that makes the review mandatory then needs the
  user's waiver. Do not replace the reviewer with a subagent or your own
  critique, and never describe the change as reviewed. The one exception belongs
  to `full-send` and `full-stop`: they run their own same-model loop in that
  case, and say so;
- the reviewer fails twice in a row. Run `void`, and report the error;
- the change does not separate cleanly from unrelated edits in the working
  tree, or it is code and no base can be found.

Stop and ask when the review ends as "needs the user", or when a finding needs a
product, scope or architecture decision.

Never agree with a finding to end the review, never mark a finding fixed that
is not, and never call the end of the budget an approval.
