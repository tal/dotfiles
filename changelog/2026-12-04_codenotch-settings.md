# Track Codenotch settings in chezmoi

Same pattern as AltTab: stripped plist + backup script + `run_onchange` import.

## Added
- `dot_config/codenotch/codenotch.plist` — 24 settings exported from `com.vinz.codenotch` (accent color, notch edge/offset/visibility, provider order/hidden/connected, rings, sounds, cost range).
- `dot_config/bin/executable_backup-codenotch` — exports the domain, strips 15 non-setting keys, `chezmoi add`s and shows the diff.
- `run_onchange_after_codenotch-import.sh.tmpl` — merges the tracked plist into live prefs (keeps machine-local keys), quitting/relaunching Codenotch if running. Re-runs when the plist hash changes.

## Stripped (not settings, or private — repo is public)
| Key(s) | Why |
|---|---|
| `SU*`, `NSWindow Frame*`, `NSStatusItem*` | Sparkle/AppKit machine state |
| `lastGoodReadings`, `manualProvider_*` | Cached usage readings / reset timestamps |
| `*.signedIn`, `seenProviders` | Auth/discovery state |
| `lastSeenVersion`, `hasLaunchedBefore`, `settings*Expanded` | UI/launch state |

## Not tracked
- `~/Library/Application Support/Codenotch/` — ~1 GB cost SQLite DBs, auto-detected plan tiers (`accounts.json`), price tables. Data, not config.
- Codenotch isn't in the Brewfile (not installed via Homebrew).
