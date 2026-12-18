---
name: cleanup-worktrees
description: "Audit linked Git worktrees and local branches against GitHub PR merge status and working-tree cleanliness, then remove only what the user approves. Use when worktrees or local branches pile up, especially in squash-merge repos where git branch --merged misses merged PRs."
---

# Cleanup Worktrees

If a path in this file still shows the `CLAUDE_SKILL_DIR` placeholder instead of a real folder (Codex does not fill it in), read the placeholder as the folder this file is in.

Audit linked Git worktrees and local branches before removing anything. Squash-merged PRs do not show up as merged in `git branch --merged`, so this workflow cross-checks GitHub PR state, upstream tracking, working-tree cleanliness, and unpushed commits before proposing a single removal.

## Trigger

Use it when the user asks to clean up, audit, or prune stale worktrees or local branches.

Do not use it to rebase or close an open PR (`modernize-pr`), or to delete remote branches on GitHub unless the user explicitly asks for that exact action.

## Required reads

1. Current checkout and primary checkout: `git rev-parse --show-toplevel`, `git worktree list --porcelain`, and the default branch (`git symbolic-ref refs/remotes/origin/HEAD`, falling back to `main`).
2. Local branches and upstream tracking state:
   `git for-each-ref --format='%(refname:short)%09%(upstream:short)%09%(upstream:track)' refs/heads`.
3. Working-tree cleanliness for every linked worktree that exists on disk:
   `git -C <path> status --porcelain` and `git -C <path> stash list` (note: stashes are repository-wide; inspect stash messages before discarding anything).
4. Commits ahead of the default branch for every branch and detached worktree:
   `git rev-list --count origin/<default>..<ref>` and `git branch --merged origin/<default>`.
5. GitHub PR state, when `gh` is installed and authenticated:
   - `gh pr list --state all --limit 300 --json number,headRefName,headRefOid,state,mergedAt,title`
   - `gh repo view --json deleteBranchOnMerge`
   If `gh` is missing or fails, carry on using Git state only (`git branch --merged` and `[gone]` upstreams) and label PR status as `unknown`.
6. If linked worktrees live under a shared `.worktrees/` parent folder, list top-level entries inside it and flag any unregistered directory separately — shared folders often hold helper scripts, lock files, or archives that are not Git worktrees.

## Allowed writes

None during the audit phase, except an optional `git fetch --prune origin` to refresh `[gone]` remote-tracking refs (say if offline and skip it).

Only after showing the full audit table and receiving an explicit yes from the user:

- `git worktree remove <path>` (without `--force`) for approved **SAFE TO REMOVE** worktrees.
- `git worktree prune` for missing worktree metadata.
- `git branch -d <branch>`. Use `git branch -D <branch>` **only** when GitHub confirms the branch's PR is `MERGED`, the local branch holds no commit the PR did not (see "Nothing local is lost" below), and the user explicitly approved deleting that list.

Never, without a separate explicit request for that exact item:

- Remove the primary checkout or the worktree this session is currently running inside.
- Remove any worktree with uncommitted changes (`status --porcelain` non-empty), or delete any branch that holds commits found nowhere else: a branch whose PR was `CLOSED` without merging, or a merged branch that gained commits after its PR.
- Delete unregistered directories inside `.worktrees/` (report them under **NEEDS REVIEW**; they may hold scripts or archives).
- Delete remote branches on GitHub or change repository settings (such as enabling `deleteBranchOnMerge`).

## Workflow

1. Run `git fetch --prune origin` (if reachable) and complete all Required reads.
2. Classify every linked worktree and non-default local branch into exactly one bucket:
   - **SAFE TO REMOVE (clean + PR merged with nothing local lost, or missing directory):**
     - `status --porcelain` is empty AND (`PR state` is `MERGED` and nothing local is lost, OR `branch` is merged into `origin/<default>` with 0 unpushed commits, OR the directory is missing on disk).
     - **Nothing local is lost** means the local branch tip is the PR's `headRefOid` or an ancestor of it (`git merge-base --is-ancestor <branch> <headRefOid>`; fetch that commit first if it is not local). A branch with commits past the PR's head has work the merge did not take.
     - Detached clean worktrees with `0` commits ahead of `origin/<default>` also qualify.
   - **KEEP (active):**
     - Primary checkout, current session's checkout, default branch, or any branch with an `OPEN` PR.
   - **NEEDS YOUR REVIEW (excluded from default removal):**
     - Any worktree with uncommitted files (`dirty > 0`), even if its branch merged earlier.
     - Any clean branch with `> 0` commits ahead of `origin/<default>` and no merged PR (unpushed local work).
     - Any branch whose PR was `CLOSED` without merging: its commits are in no other branch, so deleting it can lose them. Say how many commits it holds and whether they are still on GitHub.
     - Any branch whose PR is `MERGED` but which has commits past the PR's head.
     - Any detached worktree with dirty files or `> 0` commits ahead of `origin/<default>`.
     - Any unregistered directory inside `.worktrees/`.
3. Print the report in the Output contract format. If `deleteBranchOnMerge` is `false`, add one `REPO SETTING` note suggesting the user enable GitHub's "Automatically delete head branches" setting (never toggle it silently).
4. If **SAFE TO REMOVE** is empty, report that nothing is safe to auto-remove and stop.
5. Otherwise, ask: **"Remove the SAFE TO REMOVE items listed above?"** and wait.
6. After confirmation, run the approved removals, then run `git worktree list` and report what was removed and what remains.

## Output contract

```text
CLEANUP-WORKTREES: <repo> — <n> safe to remove, <n> active, <n> need review

SAFE TO REMOVE (clean + merged, nothing local lost):
- <worktree path | (branch only)> | <branch> | <MERGED #123 | merged in git | missing>

KEEP (active):
- <worktree path | (branch only)> | <branch> | <OPEN #123 | primary | current session>

NEEDS YOUR REVIEW (left untouched):
- <path> | <branch | detached | unregistered dir> | <why: dirty=<n>, ahead=<n> no PR, CLOSED #123 unmerged with <n> commits, <n> commits after MERGED #123, non-git folder>

REPO SETTING: deleteBranchOnMerge is <true | false (recommend enabling in GitHub repo settings) | unknown>
```

## Stop conditions

Stop before proposing any deletion when:

- The current directory is not inside a Git repository.
- The user asked to force-delete dirty or unmerged worktrees in bulk without inspecting them first: show the dirty/unmerged list and confirm each item explicitly.
