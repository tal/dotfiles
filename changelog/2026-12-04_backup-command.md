# `backup` command for app-settings backups

## Added
- `~/.config/bin/backup` — runs `backup-<item>` scripts found next to it (currently `alt-tab`, `codenotch`). Adding a new `backup-foo` script makes `foo` available automatically.
  | Invocation | Behavior |
  |---|---|
  | `backup` | fzf multiselect, all items preselected (TAB toggle, ctrl-a/ctrl-d all/none) |
  | `backup codenotch alt-tab` | Only those items; unknown item → exit 2 |
  | `backup --all` | Everything, no picker (also the default when not on a TTY) |
  | `backup --list` | Item names, used by completion |
  | `--no-add` | Passed through to each script |
- `_backup` zsh completion in `zsh/completions.zsh`: completes item names (skipping ones already typed) and flags.

## Removed
- The old `backup <file>` function in `zsh/functions.zsh` (timestamped `cp`). It would have shadowed the new command; the user chose to delete it rather than rename it.
