# Track the `/finish` Claude Code command

## Added
- `dot_claude/commands/finish.md` → `~/.claude/commands/finish.md`, a user command that finishes a branch in an Orca worktree.
- Steps: push the branch, `merge --no-ff` it into the default branch and push, delete the remote branch, then `orca worktree rm --delete-branch`.

## Decisions and corrections
- The request said "merge to origin/master", but cue-tip's default branch is `main`, so the command reads the target from `origin/HEAD`.
- Removal moved from `git worktree remove` to `orca worktree rm`. With plain git, Orca's metadata went stale and the folder was deleted under live terminals. Orca also removes the worktree the session runs in, after it has answered.
- Orca stops every terminal in the worktree even without `--force`, so it gives no protection by itself. The command now checks `orca worktree ps --json` first and asks only when another agent's `state` isn't `done`. It skips its own pane through `$ORCA_PANE_KEY`. Asking on every open terminal was rejected as too noisy.
- The remote branch is deleted and the report is printed before removal, because removal can end the calling session.

## Tested
- Ran the busy-agent filter against the cue-tip and `audio-engine` worktrees. It returned nothing, as expected: only finished agents and the calling session were present.
- Not tested yet: a run that finds a busy agent, and the full push → merge → removal flow.
