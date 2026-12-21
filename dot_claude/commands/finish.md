---
description: Push the current branch, merge it into the default branch on origin, then delete the branch and its Orca worktree
argument-hint: "[branch] (defaults to the current branch)"
allowed-tools: Bash(git:*), Bash(orca:*), Bash(jq:*)
disable-model-invocation: true
---

Finish a feature branch inside Orca: push it, merge it into the repo's default
branch on origin with a merge commit, delete the remote branch, then remove the
worktree and local branch through Orca. The user typing `/finish` is the
go-ahead for every step below, including pushing to the default branch — do not
ask for confirmation unless a step below says to.

Run git with `git -C <path>` (never `cd` into the worktree you are about to
delete). Stop and report at the first failure; never force anything
(`--force`, `reset --hard`, `branch -D`).

## Context

- Current branch: !`git branch --show-current`
- Default branch: !`git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null || echo "UNKNOWN"`
- Worktrees: !`git worktree list --porcelain`
- This session's Orca pane: !`echo "${ORCA_PANE_KEY:-NOT_IN_ORCA}"`

## Steps

1. **Resolve names.**
   - `BRANCH` = `$ARGUMENTS` if given, else the current branch.
   - `DEFAULT` = default branch above with `origin/` stripped. If `UNKNOWN`, run
     `git remote set-head origin --auto` and re-read it.
   - `BRANCH_WT` = the worktree path with `BRANCH` checked out (may be none).
   - `MAIN_WT` = the worktree path with `DEFAULT` checked out. If none, stop.
   - Stop if `BRANCH` is empty (detached HEAD) or equals `DEFAULT`.

2. **Busy-agent check** (only if `BRANCH_WT` exists and isn't `MAIN_WT`).
   List other agents in that worktree that are mid-task — any state but
   `done`, excluding this session's own pane:

   ```sh
   orca worktree ps --limit 500 --json | jq -r --arg p "BRANCH_WT" --arg me "$ORCA_PANE_KEY" '
     .result.worktrees[] | select(.path == $p) | .agents[]?
     | select(.paneKey != $me and .state != "done")
     | "\(.agentType) [\(.state)] \(.conversationName // .prompt // "untitled")"'
   ```

   - Empty output → continue without asking. Idle shells and finished agents
     don't count.
   - Any rows → show them and use AskUserQuestion: "Finish anyway (they'll be
     stopped)" or "Cancel". Cancel stops here; nothing has been pushed yet.
   - If `orca` fails, say so and ask the same question.

3. **Preflight.** Stop if `BRANCH_WT` or `MAIN_WT` has uncommitted changes
   (`git -C <path> status --porcelain` non-empty). List the files; don't stash.

4. **Push the branch.** `git -C <BRANCH_WT or MAIN_WT> push -u origin BRANCH`.

5. **Merge into the default branch** (in `MAIN_WT`):
   - `git -C MAIN_WT pull --ff-only origin DEFAULT`
   - `git -C MAIN_WT merge --no-ff BRANCH -m "Merge branch 'BRANCH'"`
   - On conflict: `git -C MAIN_WT merge --abort`, list the conflicting files,
     and stop. Leave the branch and worktree untouched.
   - `git -C MAIN_WT push origin DEFAULT`. If rejected, stop and report; don't
     rebase or force.

6. **Delete the remote branch.** `git -C MAIN_WT push origin --delete BRANCH`
   (already gone is fine). This runs before removal because removal may end
   this session.

7. **Report now**, before removal, in a short table: branch, target, merge
   commit SHA, remote branch deleted, worktree about to be removed. If this
   session runs inside `BRANCH_WT`, say that Orca will close it next.

8. **Remove the worktree** — last step:
   - If `BRANCH_WT` exists and isn't `MAIN_WT`:
     `orca worktree rm --worktree "path:BRANCH_WT" --delete-branch --json`
     (no `--force`). Orca stops the worktree's terminals and agents, removes
     it, and deletes the local branch only if it proves it merged. If this
     session is inside `BRANCH_WT`, Orca ends it here; nothing after runs.
     If the command returns, report `result.branchDeleteOutcome`; if it isn't
     `deleted`, run `git -C MAIN_WT branch -d BRANCH`.
   - If there's no separate worktree: `git -C MAIN_WT branch -d BRANCH`.
