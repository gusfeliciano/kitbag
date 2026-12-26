# Code check

If a path in this file still shows the `CLAUDE_SKILL_DIR` placeholder instead of a real folder (Codex does not fill it in), read the placeholder as the folder this file is in.

Read by the `checkup` workflow (`SKILL.md` in this folder).

What could go without anyone missing it?

## What counts

1. Code nothing reaches: functions, files, dependencies, settings that are
   always on or always off.
2. Wrappers that only pass the call on.
3. Handling for cases that cannot happen.
4. Support for old versions or formats that nobody has any more.
5. The same logic written more than once.
6. Options and layers with a single use.
7. Comments that repeat the code, code in comments, leftover debug output.
8. Docs for things that are gone.

Tests belong to the `tests` check. Not junk: style, long files, odd code with
a written reason, and anything whose removal changes what the product does.
Leave out generated and vendored files.

## Quick look

Use the project's own linter or unused-code tool if it runs without a build or
an install. Then read the five largest source files and the five that
changed most in the last 90 days. Say that this is a sample, and do not scale
it up to the whole project.

## In depth

1. **Split** the source into batches of whole files that belong together,
   about 3,000 lines each. For a smaller pass, take half from the files that
   changed most, where the bugs are, and half from the files nobody has touched
   for longest, where the unused code is.
2. **Read.** One agent per batch reads every line. For each finding it gives
   the file, the first and last line, which kind it is, how many lines could
   really go, and why.
3. **Challenge.** This is the second look. The agent tries to prove that each
   piece is needed. An import is not the only caller:
   - names looked up as text: routes, settings, templates, assets, selectors,
     event names, feature flags, translations;
   - files that a framework, a build or a store picks up by name or place:
     pages, app extensions, scheduled jobs, build and release scripts;
   - callers outside the repository: webhooks, older versions of the app that
     are still installed, links in emails already sent, other projects that
     install this one;
   - data stored in an old format: code cannot show that it is gone;
   - things run by hand: repair scripts, rollback modes, debug screens. That
     nothing calls them proves nothing. Look for instructions that name them.
4. **Count.** Count each line once, and only what survived the challenge.

A challenger still clears too much. Give every removal of more than 50 lines
one more look, by the other model if the project allows it (Policy in
`${CLAUDE_SKILL_DIR}/../_shared/cross-agent-review.md`), otherwise by another
fresh agent. Look for:

- **"The same code twice" that is not.** Take one awkward input through both
  copies: zero, negative, rounding, missing, two at once. Compare results,
  errors and order.
- **A public address, command or answer field that nothing here calls.** Only
  the user can say. List it as theirs to decide.
- **A comment or decision that says why a copy or a fallback is there.** It
  beats a tidy merge.

## Bugs met on the way

Report real ones only: the exact trigger, what the person sees, and the guard
you looked for and did not find. Reproduce it, or have a fresh agent trace it.
Otherwise it is "not confirmed".

## On the list

Group by kind, not by file: "6 screens nothing opens: 420 lines, low risk."

## Proof for a fix

One kind per pull request, small enough to read. The build, types, linter and
tests pass, the product does the same as before, and a search for each removed
name finds nothing left. A bug fix gets its own pull request.
