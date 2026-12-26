# Backlog check

If a path in this file still shows the `CLAUDE_SKILL_DIR` placeholder instead of a real folder (Codex does not fill it in), read the placeholder as the folder this file is in.

Read by the `checkup` workflow (`SKILL.md` in this folder).

Which open pull requests and issues can be closed, and which ones need the
user?

## At any depth

Make sure `gh` is looking at this project's repository first (Required reads,
3).

Leave alone anything a person touched in the last 7 days (bots do not count),
and anything pinned, in a milestone, or labelled as security or to be kept.

Each of the others gets one answer, with a link or a file as evidence:

- **Close, done:** the commit or pull request that did it, checked in the
  current code.
- **Close, duplicate:** of which one.
- **Close, no longer applies:** what it was about is gone, or a decision or
  the project brief rules it out.
- **Needs the user:** someone outside the project wrote it, it holds work that
  is nowhere else, or you cannot tell.
- **Keep.**

Age alone is not a reason. Closing can be undone, but the person who wrote it
still gets the message.

## Quick look

Get the two lists: how many, how old, and which look done from their titles.
Read those in full, comments included, before you call them done.

```bash
gh pr list --state open --limit 200 --json number,title,author,createdAt,updatedAt,isDraft,labels,milestone,headRefName,reviewDecision,mergeable
gh issue list --state open --limit 500 --json number,title,author,createdAt,updatedAt,labels,milestone,isPinned
```

## In depth

Read every one in full, comments included, about 15 per agent. Compare it with
the current code, the recent commits, and what was closed before.

## Ask before closing

On the checkup list this is one item, such as "12 issues are already done". If
the user picks it, show:

- the totals;
- every one you would close, with its reason. If there are more than 20, show
  20, including the ones you are least sure of, and save the full list with
  the checkup's saved state and give its path;
- three of the comments you would post, exactly as they would appear. Follow
  the writing and attribution rules in
  `${CLAUDE_SKILL_DIR}/../_shared/pr-comment.md`, for issues too. Each says
  why, that this was an automated pass, and that it will be reopened if that
  was wrong.

Then ask: **"Close these <n>?"** Only a yes to that question counts.

After the yes, for each one:

1. Read it again right before you close it. If anything is new since the list,
   skip it.
2. Post the comment, then close it: `gh issue close <n> --reason completed`
   when it is done, `--reason "not planned"` otherwise, or `gh pr close <n>`.
   Never delete a branch.
3. When GitHub asks you to slow down, wait as long as it says.

Report what was closed, what was skipped and why, and which open ones deserve
a look first.
