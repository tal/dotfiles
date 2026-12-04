# Full Disk Access script: an honest reminder, plus Orca and Ghostty

## Learned / corrected
- The old `run_onchange_6-full_disk_access.sh.darwin` never granted anything. `tccutil insert` doesn't exist: tccutil only has `reset SERVICE [BUNDLE_ID]`, and it exits 64 on `insert`. `reset` was also given an app path instead of a bundle ID. Both failures were hidden by `2>/dev/null || true`, and the script printed "✓ added" anyway.
- macOS doesn't let scripts grant Full Disk Access. Only MDM can. The grants on this laptop (e.g. LaunchBar, Apr 20) were made by hand or migrated.

## Change
| | Before | After |
|---|---|---|
| Apps | Warp, LaunchBar, Hammerspoon | + Orca, Ghostty |
| sudo | Re-ran itself with sudo | Not needed |
| What it does | Fake "✓ added" | Reads the system TCC DB to find apps still missing Full Disk Access. Opens Settings → Full Disk Access and writes `~/Library/Logs/chezmoi/full-disk-access.errors`, which the end-of-apply report prints. |
| Can't read TCC DB (terminal lacks FDA) | — | Lists every installed app and says some may already be on. |
| Exit | 0 | Always 0 |

## Tested
- With the real TCC DB on this laptop: all 5 apps already have Full Disk Access, so nothing is reported.
- With a fake `sqlite3` that fails: all 5 are listed, the Settings pane would open (`open` was stubbed), and the report prints them.
