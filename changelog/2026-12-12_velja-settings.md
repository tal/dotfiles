# Track Velja settings in chezmoi

Same pattern as AltTab and Codenotch: filtered plist + backup script + `run_onchange` import.

## Added
- `dot_config/velja/velja.plist`: browser list, prompt shortcuts, rules, per-app targets, clipboard options.
- `dot_config/bin/executable_backup-velja`: exports the domain, keeps allowlisted settings, `chezmoi add`s and shows the diff. Also picked up by `backup`.
- `run_onchange_after_velja-import.sh.tmpl`: merges the tracked plist into live prefs, quitting/relaunching Velja if running.

## Differs from Codenotch
- Uses an **allowlist** instead of a strip list: the domain contains `history` (opened URLs) and this repo is public. Unrecognized keys are reported, not saved.

## Not tracked
| Key(s) | Why |
|---|---|
| `history`, `userLog` | Private data |
| `rulesBackup` | Velja's own pre-migration copy of old rules |
| `*Bookmark` | Sandbox folder grants tied to one Mac; re-grant in Velja on a new Mac |
| `SS*`, `NS*`, selected settings tab | App/AppKit UI state |

## Same-day Velja changes captured here
- Arc uninstalled: removed from the browser list and prompt shortcuts, and its three disabled rules deleted.
