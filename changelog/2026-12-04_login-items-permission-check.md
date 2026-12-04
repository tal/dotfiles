# Login-items script: check the right permission

## Bug
- `run_onchange_5.5-launch_apps_on_load.sh` tested access with `tell application "System Events" to keystroke "a"`.
- Sending keystrokes needs **Accessibility**, but the dialog that pops up grants **Automation**. So on the new laptop the check kept failing after the dialog was approved and a new terminal was opened, and the failure stopped `chezmoi apply`.
- When the check did pass, it typed a literal "a" into whatever window had focus.

## Fix
- The check now reads `name of every login item`. That only needs Automation → System Events, which is all the script uses. The error message now includes osascript's own error and says where to allow it.

## Tested
- Ran the check function on this laptop and it passed.
