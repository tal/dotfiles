# brew bundle failures no longer stop `chezmoi apply`

## Why
- When `brew bundle` failed, `run_onchange_5-update_packages.sh` exited 1. chezmoi then aborted the apply, so the later scripts never ran: login items, full disk access, the AltTab import. That's why Leader Key and AltTab looked broken on the new laptop.

## Change
| File | Change |
|---|---|
| `run_onchange_5-update_packages.sh.tmpl` | Always exits 0. Saves brew output to `~/Library/Logs/chezmoi/brew-bundle.log`. On failure it writes the `Error`/`failed` lines to `brew-bundle-errors.txt` and prints a red warning. A missing Brewfile or missing brew is also a warning now, not a hard exit. |
| `run_after_zz-report-brew-errors.sh` (new) | Runs at the end of every apply. Prints the saved errors and the retry command, then deletes the errors file. |

## Trade-off
- Because the script now exits 0, chezmoi counts it as done and won't run it again until the Brewfile changes. The end-of-apply report prints the manual `brew bundle` retry command for that reason.

## Tested
- Ran both scripts with a fake `brew` that fails, with `HOME` pointed at a temp folder. The package script exited 0 and the report printed the error lines.
