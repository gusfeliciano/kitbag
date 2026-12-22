---
name: file-pr
description: "Open a real pull request for the current branch, with a title that says why the change matters and a description that starts with the problem. Use when the user asks to file, open, or create a PR. Never merges and never opens a draft."
---

# File PR

If a path in this file still shows the `CLAUDE_SKILL_DIR` placeholder instead of a real folder (Codex does not fill it in), read the placeholder as the folder this file is in.

Adapted from tstack by Theo Browne (MIT); see LICENSE-tstack.

Open a pull request for the current branch that a reviewer can understand in
one read: a title that says why the change matters, and a description that
starts with the problem. It opens a real PR, not a draft, and never merges.

Call it as `/file-pr` in Claude Code or `$file-pr` in Codex, optionally with
`--base <branch>`. "File it and babysit it" continues with `babysit-pr` once
the PR exists. For example:

```text
file-pr
file-pr --base release/2.4
file-pr and babysit it        # files, then continues with babysit-pr
```

## Trigger

Use it when the user asks to file, open, or create a pull request for work on
the current branch.

Do not use it to update an existing PR, to merge, or to open a draft. If a PR
already exists for the branch, report it and stop.

## Required reads

1. `gh auth status`, the current branch, `git status`, and whether a PR
   already exists for the branch: `gh pr list --head <branch> --state all`.
2. The base branch: `--base` if given, otherwise the repository's default
   branch (`gh repo view --json defaultBranchRef`). Fetch it fresh
   (`git fetch origin <base>`).
3. The change against that base: `git log origin/<base>..HEAD` and
   `git diff origin/<base>...HEAD`. Check that it contains what the user's
   goal needs and nothing else.
4. The repository's PR template, if it has one:
   `.github/pull_request_template.md`, `.github/PULL_REQUEST_TEMPLATE.md`,
   `.github/PULL_REQUEST_TEMPLATE/`, `docs/pull_request_template.md`, or
   `pull_request_template.md` at the root.
5. The title convention: recent merged PRs
   (`gh pr list --state merged --limit 10 --json title`) and recent commits
   on the base.
6. Attribution, from the first of these that says anything: a line your
   harness says your organisation set, which repository rules cannot
   override (in Claude Code, an `attribution` line from managed settings);
   then the repository's rule (`.rules`, `AGENTS.md`, `CLAUDE.md`,
   `CONTRIBUTING.md`). Note your harness's own line too, if it has one.
7. The user's original request, in their words. The description's problem
   statement comes from it.
8. The repository's data-handling policy, if `.rules`, `AGENTS.md`,
   `CLAUDE.md` or `CONTRIBUTING.md` points to one. If it points to
   something you cannot open, say so in the privacy check.

If a `gh` read above fails because the GraphQL rate limit is used up
(`gh api rate_limit --jq .resources.graphql`), read it through REST, which
has a separate limit:

- The default branch:
  `gh api repos/<owner>/<repo> --jq .default_branch`.
- An open PR for the branch:
  `gh api -X GET repos/<owner>/<repo>/pulls -f head=<head-owner>:<branch> -f state=open`.
  The `-f` fields are URL-encoded, so a branch name with a character such
  as `+` still matches.
  `<head-owner>` owns the repository the branch was pushed to: the fork's
  owner for a fork, otherwise `<owner>`. An empty list means none is open.
- Recent merged titles:
  `gh api "repos/<owner>/<repo>/pulls?state=closed&sort=updated&direction=desc&per_page=30" --jq '[.[] | select(.merged_at != null)] | .[:10] | .[].title'`.

## Allowed writes

- Pushing the current branch to its own remote branch when it is not there
  yet or the remote is behind: `git push -u origin <branch>`. A push that
  would need force stops the workflow.
- One pull request: `gh pr create`. The body goes through a temporary file
  outside the repository.
- No follow-up comment unless the user's request needs one. When it does,
  follow `${CLAUDE_SKILL_DIR}/../_shared/pr-comment.md`.
- Two lines in `.rules` recording the user's attribution answer (Workflow,
  step 4), after the answer and a shown diff. Left uncommitted.

The user asking for a PR is the approval to open it. Nothing else: no commits,
no merge, no edits to other PRs.

## Workflow

1. Run the preflight in Required reads. Stop on anything in Stop conditions.
2. Read the diff and commits. Confirm the change matches the goal: no
   unrelated files, no debugging leftovers.
3. Write the title. PR titles usually become commit messages, so follow the
   repository's convention. Say why the change matters, not which mechanism
   it uses:

   > Weak: `refactor(cache): add LRU eviction to the session store`
   >
   > Better: `fix(cache): stop the session store growing until the server runs out of memory`

4. Write the description. Open with the problem in plain words, from the
   user's original request, then the solution in a sentence or two. Do not
   lead with an inventory of changed files and functions:

   > Weak: Added an LRU wrapper to SessionStore, a maxEntries option, an
   > eviction counter, and tests for eviction order.
   >
   > Better: Busy servers ran out of memory after a few days because sessions
   > were never dropped. Now the oldest ones are evicted past a set limit.

   Fill in every section the template asks for. Write "not run" or "none"
   rather than inventing results.

   A repository template always wins. When it does not already cover them,
   add these two short sections after the problem and solution:

   ```markdown
   ## Evidence

   - **Before:** <output, a failing test run, or a screenshot>
   - **After:** <output, the same test run passing, or a screenshot>

   ## Merge danger

   **Door:** <one-way | two-way>
   **Blast radius:** <one word>. <optional: one sentence on what could break>
   ```

   - **Evidence** shows that the change works, before and after. Use
     results you observed in this session: command output, the test that
     failed and now passes, or a screenshot when the change is visual and
     you can take one. Write "not run" rather than inventing a result.
   - **Merge danger** says how risky the merge is. `Door:` is two-way when
     the change can be undone after merge, for example by a revert, and
     one-way when it cannot, such as a destructive action or a decision
     that is hard to reverse. `Blast radius:` is one word for how far a
     problem would reach, plus an optional sentence naming what could
     break, such as consumers of an API or the layout on small screens.

   The Evidence and Merge danger sections are adapted from mattpocock/skills by Matt Pocock (MIT); see LICENSE-mattpocock.
   That credit belongs to this file; do not put it in a PR description.

   End with the attribution Required reads found: a line your organisation
   set, then the repository's rule. If neither says anything, ask the user
   once, in one question that also covers agent comments: what PR
   descriptions should end with, and whether agent comments open with the
   attribution callout in `${CLAUDE_SKILL_DIR}/../_shared/pr-comment.md`. Offer your harness's line, if
   it has one, as the recommended answer, and say that the answer goes in
   `.rules` and applies to everyone working in this repository. Record it
   under `## Workflow` in `.rules`, shown as a diff first:

   ```markdown
   - PR descriptions end with: <the line> | nothing
   - Agent comments on GitHub open with: the attribution callout | <the form> | nothing
   ```

   Leave `.rules` uncommitted, and say that other branches see the rule
   once it is committed, for example with the next memory update. If the
   project has no `.rules`, do not create one: use the answer for this PR
   only, and say that `start setup` creates `.rules`.

   In a run nobody is watching (`full-send`, `full-stop`, `babysit-pr`),
   do not stop to ask: end with your harness's line, or with nothing if it
   has none, and say in the report that the repository has no attribution
   rule.
5. Check the title, description, quotes, and attachments for secrets and
   private details: tokens, keys, internal URLs, personal data, customer
   data (names, contact details, account or order numbers, and logs,
   screenshots or test fixtures that show them), private memory bank
   content, and anything the repository's data policy forbids. If the diff
   itself appears to contain one, stop and ask.
6. Push the branch if needed, then open a real PR, not a draft, so review
   bots run:
   `gh pr create --base <base> --head <branch> --title <title> --body-file <file>`.
   If it fails because the GraphQL rate limit is used up
   (`gh api rate_limit --jq .resources.graphql`), open it through REST, which
   has a separate limit:
   `gh api repos/<owner>/<repo>/pulls -f title=<title> -f head=<branch> -f base=<base> -F body=@<file>`.
   For a branch pushed to a fork, send `-f head=<head-owner>:<branch>`
   instead, with `<head-owner>` as in Required reads.
7. Confirm GitHub returned the PR URL. If the user also asked to babysit it,
   continue with `babysit-pr` (`${CLAUDE_SKILL_DIR}/../babysit-pr/SKILL.md`).

## Output contract

```text
FILE-PR: <opened | already exists | not opened> — <PR URL>
TITLE: <title>
BASE: <base> <- <branch> (<n> commits, <n> files)
TEMPLATE: <path | none>
EVIDENCE / MERGE DANGER: <added | covered by the template>; door <one-way | two-way>, blast radius <word>
TITLE STYLE: <where the convention came from>
PRIVACY CHECK: <clean | removed: <what>> (policy: <path | none>)
ATTRIBUTION: <the line used | none>, from <organisation setting | repository rule: <file> | the user's answer, recorded in .rules (uncommitted) | no rule: harness line (unattended run)>
```

Then the description exactly as filed.

## Stop conditions

Stop and ask, before pushing or opening anything, when:

- `gh` is missing or not authenticated.
- The current branch is the base branch, or HEAD is detached.
- A PR for this branch is already open. Print its URL and stop.
- The branch has no commits ahead of the base.
- There are uncommitted changes. Ask whether they belong in this PR; do not
  commit them yourself. The one exception: when the only uncommitted change
  is the attribution lines in `.rules` that this workflow or `pr-comment.md`
  recorded, carry on and leave them out of the PR, and say they are still
  uncommitted.
- The diff contains changes unrelated to the goal, or something that looks
  like a secret or private detail.
- Pushing would need force, or the branch has no GitHub remote.
- The template asks for something you do not have, such as a ticket number.
  Ask rather than invent it.
- `gh pr create` failed for any reason other than the GraphQL rate limit.
  Report the error.
