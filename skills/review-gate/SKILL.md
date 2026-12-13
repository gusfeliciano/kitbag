---
name: review-gate
description: "Run a required review of a plan or a diff inside a fixed budget of rounds, so it ends. Use when the project's rules require a review by another model before commit, when the user says \"review gate\", or when a review of the same change is about to start another round."
---

# Review Gate

If a path in this file still shows the `CLAUDE_SKILL_DIR` placeholder instead of a real folder (Codex does not fill it in), read the placeholder as the folder this file is in.

Get a plan or a diff through a required review by another model, in two rounds
at most, and stop. A review that reviews its own fixes never ends: each fix is
new code, and new code always has something to say about it. This workflow
counts the rounds in a file, limits what a later round may look at, and says
what happens when the rounds run out.

```text
review-gate                      # the change on this branch
review-gate plan docs/plan.md    # a plan file
review-gate status               # where this change stands; reviews nothing
```

## Trigger

Use it when:

- the project's rules (`AGENTS.md`, `CLAUDE.md`, `.rules`) require a review by
  another model before a commit, a push, or work on a plan;
- the user says "review gate";
- you are about to ask for another review of a change that has already been
  reviewed in this session or an earlier one. Check the ledger first.

Do not use it for a review the user asked for once, with no gate
(`${CLAUDE_SKILL_DIR}/../review/SKILL.md`), or for a second opinion on a
decision (`${CLAUDE_SKILL_DIR}/../ask-codex/SKILL.md`). `codex-loop` keeps its
own budget; when it has run on a change, its result is the gate's result, and
this workflow adds no rounds after it.

## Required reads

1. "Review budget" in `${CLAUDE_SKILL_DIR}/../_shared/cross-agent-review.md`.
   It holds the numbers and the rule this workflow enforces.
2. The project's own review rule, for which reviewer to call and how. If the
   project names none, use "Canonical invocation" in that same file.
3. The ledger: `${CLAUDE_SKILL_DIR}/scripts/review-ledger status`.

## Allowed writes

- The ledger, through the script only. It lives under the Git directory, so
  Git does not see it.
- Edits to the files of this change, between rounds, to fix findings you
  verified.
- One temporary prompt file per round, outside the repository.
- Never `memory-bank/`, `.rules` or `AGENTS.md`, and no commit before the gate
  result says so.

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

## Workflow

Call the script as `${CLAUDE_SKILL_DIR}/scripts/review-ledger`. For a plan, add
`--change plan:<path>` to every call.

### 1. Read the ledger

Run `status`. Do what its `GATE:` line says. If it says the gate has passed or
no rounds are left, do not start a round: go to step 5.

### 2. Round 1: the whole change

1. State the intent of the change in one or two sentences, and what is out of
   scope. Run the checks that cover it. Do not send code this change breaks.
2. Run `start`. If it refuses, stop and report its message.
3. Run the reviewer the project's rule names, read-only, once. Put this in the
   brief, after the project's own instructions:

   ```text
   Review only. Do not edit files.
   Intent: <intent>. Out of scope: <scope>. Checks: <results>.
   Grade each finding by the case this change is meant to handle:
   high = the intended case is wrong, or a security, auth or data-loss defect.
   medium = a real bug users will hit within the intent.
   low = everything else: other paths, rare cases, small costs, extra
   compatibility, style.
   Report at most the ten most important findings. Give each a stable id
   (F1, F2, ...), a file and line, and a suggested fix.
   ```

4. Verify each finding against the code yourself, and re-grade it by those
   definitions whatever label it came with. Record every finding:

   ```bash
   review-ledger finding F1 high open "<claim, file:line>"
   review-ledger finding F2 low declined "<claim>"
   ```

   - **high or medium, and real:** `open`. You will fix it.
   - **high or medium, and wrong:** `disputed`, with your evidence in the text.
   - **low:** `declined`. It becomes a follow-up. It is not fixed now, and it
     never earns a round.
5. Run `end`. Do what the `RESULT:` line says.

### 3. Fix

Make the smallest fix for each open finding. Prefer deleting or narrowing code
over adding a guard, a helper or an option. Re-run the checks. Mark each one:
`finding F1 high fixed "<what changed>"`. If the fixes grew the change, cut
first.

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
extra round, and anything beyond three, needs the user's own words, passed with
`extend --user-said`.

### 5. Stop

Run `status` and report it. There are three endings:

- **Passed.** Nothing high or medium is open or disputed. Commit, and list the
  declined findings as follow-ups.
- **Passed with unreviewed fixes.** The rounds ran out, you fixed what was left
  and the checks pass. Commit, and say plainly which fixes no reviewer saw.
- **Needs the user.** A high or medium finding is still open or disputed, or
  the script said the rounds are not converging. Show each one with both sides
  in two or three lines, and wait. Do not start another round, do not ask a
  different reviewer, and do not open a new budget.

After the commit, or when the user drops the change, run `close`.

## Output contract

```text
REVIEW-GATE: <passed | passed with unreviewed fixes | needs the user | not run> (<n> of <budget> rounds)
CHANGE: <branch or plan path>
REVIEWER: <the command's tool, read-only>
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
  user's waiver; do not replace the reviewer with a subagent or yourself;
- the change does not separate cleanly from unrelated edits in the working
  tree.

Stop and ask when the gate ends as "needs the user", or when a finding needs a
product, scope or architecture decision.

Never agree with a finding to end the review, never mark a finding fixed that
is not, and never call the end of the budget an approval.
