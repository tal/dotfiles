# Remove Arc everywhere, fix Leader Key restart

## Fixed
- `run_onchange_0-defaults.sh.darwin` reopened Leader Key while it was still quitting. `open` failed with -600 and aborted the whole `chezmoi apply`. It now waits for the app to exit, and a failed reopen is only a warning.

## Arc uninstalled, references replaced
| Where | Change |
|---|---|
| `dot_hammerspoon/init.lua` | Links with no download match now open in Cra (was Arc, so the fallback was broken) |
| `dot_config/tuna/config.toml` | Leader `w` `w` and the group icon now use Cra |
| `dot_config/leader-key/config.json` | Removed `w` `a` (Arc); Cra was already on `w` `w` |
