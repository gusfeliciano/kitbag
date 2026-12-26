# Tests check

Read by the `checkup` workflow (`SKILL.md` in this folder).

Which tests prove nothing, which ones fail for no reason, and what do people
really wait for in CI?

## Quick look

Use the CI history of the last 30 days. Do not run the suite. On GitHub, list
the runs, then read the jobs of about 20 finished ones. Keep the quotes: some
shells stop at a bare `?` or `>`.

```bash
gh run list --created ">=<date>" --limit 500 --json databaseId,event,conclusion,attempt,createdAt,headSha,workflowName
gh api "repos/<owner>/<repo>/actions/runs/<id>/jobs?per_page=100&filter=all"
```

If exactly 500 runs come back, the list was cut off. Say which days it really
covers.

- How long a change waits until the required checks are done, and which job
  finishes last.
- Waiting for a free runner, kept apart from running. Each job has a
  `created_at`, a `started_at` and a `completed_at`: the first gap is the wait
  for a runner, the second is the work.
- How often CI fails, and why: the change was wrong, a flaky test, or
  something outside. `filter=all` shows every attempt. Without it, a job that
  failed and then passed looks green.
- The slowest jobs and, if the logs show them, the slowest test files.

Then read a sample of test files for the four reasons below. Say how many
files you read, and do not scale the result up to the whole project.

If CI runs somewhere else, or there is none, say which numbers are missing and
use what the project has.

Often the tests are not what people wait for. Check that before you suggest
deleting tests to save time: a test that takes two milliseconds saves nothing.

## In depth

1. **Good tests first.** Go through the CI failures of the last 30 days, or 90
   if there were few, 50 at most, and find the tests that caught a real
   mistake. Those are never candidates.
2. **Read every test file**, about 20 neighbouring files per agent. Each test
   is keep, trim or delete. There are only four reasons to delete:
   - It cannot fail. It checks nothing, a value it made itself, a copy of the
     code pasted into the test, or only its own mock.
   - The compiler or type checker already proves it.
   - It tests the language, the framework or a library, not this project.
   - It only checks that something removed is still gone.

   Slow, ugly, or similar to another test is not a reason.
3. **Argue to keep each candidate.** This is the second look. The agent names
   one realistic change to the product code that would turn the test red. If it
   can, the test stays. For a supposed duplicate, it names an input that only
   this copy covers.
4. **Break the code**, only for what is still marked for deletion. This is the
   one step where an agent edits, and only in a worktree of its own: two agents
   in one worktree would turn each other's tests red. Make the functions that
   one file's candidates cover fail, then make them return an empty or wrong
   value, and run those tests each time. A build that breaks is not a red test:
   choose a change that still compiles. A test that stays green both times
   proves nothing. One that turns red stays.
5. **Find flaky tests** in the CI history: the same commit, red and then
   green. That finds more of them than running the suite again and again here.

When only such tests cover an important path, it looks tested and is not. Put
that on the list as its own item.

## What slows CI down

Look for jobs that wait for each other's runners, the same work done for the
push and again for the pull request, runs for commits that were already
replaced, installs without a cache, jobs that run for changes that cannot
affect them, one long job that could be split, and tests that run one at a
time and need not.

A paid runner or another CI service is the user's decision. Give the price and
the expected gain.

Never suggest getting faster or greener by dropping a required check, lowering
a coverage limit, or skipping a test that fails.

## Proof for a fix

- **Deleted tests:** coverage is the same before and after, and every good
  test is still there. If the item came from a quick look, do steps 1, 3 and 4
  for its tests first.
- **CI:** the wait before and after, from at least three runs each. If there
  was only one, say so.
- **Flaky tests:** the cause is found and gone. A retry or a longer time limit
  hides the cause.
