# Resolve autostash conflict, track orca-edit

## Fixed
- `chezmoi update` autostashed the uncommitted Arc → Cra cleanup, then hit a conflict in `run_onchange_0-defaults.sh.darwin` when restoring it. The conflict markers stopped the apply before the Leader Key restart and `brew bundle`.
- Kept the upstream Leader Key restart (`ba6ceab`). It replaces the version described in `2026-12-12_remove-arc-fix-leader-key-restart.md`.

## Added
- `dot_config/bin/executable_orca-edit`: blocking `$EDITOR` that opens a file in Orca, falling back to vim.
- `dot_config/zsh/coding-agents.zsh`: `cc` uses `orca-edit` for Claude Code's Ctrl+G. This edit existed only in the live file, so an apply would have removed it.
