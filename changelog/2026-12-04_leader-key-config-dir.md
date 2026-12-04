# Leader Key reads the chezmoi-managed config on new Macs

## Problem
- On a new laptop the Leader Key config wasn't being used, even though chezmoi deploys `~/.config/leader-key/config.json`.

## Cause
- Leader Key reads its config from `~/Library/Application Support/Leader Key/` unless the `configDir` preference is set.
- On the old laptop `configDir` (`com.brnbw.Leader-Key`) had been set by hand in the app's settings. Nothing in chezmoi set it, so a fresh Mac used the default folder.

## Change
| File | Change |
|---|---|
| `run_onchange_0-defaults.sh.darwin` | `defaults write com.brnbw.Leader-Key configDir -string "$HOME/.config/leader-key"`, then restart Leader Key if it's running. |

## Separate issue (not fixed)
- `run_onchange_5-update_packages.sh` exits 1 when `brew bundle` fails (swiftlint needs full Xcode; mas lookups for Keynote and StopTheMadness failed or timed out). chezmoi stops at a failing script, so anything ordered after it is skipped on that run.

## Follow-up: AltTab didn't work on the new laptop
- Cause: `run_onchange_after_alt-tab-import.sh.tmpl` runs at the end of `chezmoi apply`, so the failing `brew bundle` stopped the apply before it ran. Fixed by the Brewfile cleanup in `2026-12-04_brewfile-drop-apple-and-missing-mas-apps.md`.
- The script also only relaunched AltTab if it was already running, so a fresh Mac never started it. Now it launches AltTab whenever it's installed. Launching it lets AltTab register its own login item (`startAtLogin` is on by default) and ask for permissions.
- Accessibility + Screen Recording still have to be granted by hand.
