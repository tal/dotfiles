# Track AltTab settings in chezmoi

## Changes
- **Added** `dot_config/alt-tab/alt-tab.plist`: AltTab (`com.lwouis.alt-tab-macos`) prefs as XML, 41 keys.
- **Added** `run_onchange_after_alt-tab-import.sh.tmpl`: quits AltTab, **merges** the tracked keys into the live domain (`defaults export` → Python `plistlib` update → `defaults import`), then relaunches AltTab if it was running. Re-runs when the plist's sha256 changes. Exits on non-Darwin.
- **Removed** `run_after-com.lwouis.alt-tab-macos.plist.sh`.
- **Updated** `dot_config/CLAUDE.md`: added `alt-tab/` to the tracked list and the directory reference.

## Learned / corrected
- The old `run_after-…alt-tab…` script never did anything. The plist was never tracked, and `$CHEZMOI_CHANGED_FILES` is not a chezmoi variable, so every `apply` just printed "skipping restart".
- `defaults import` **replaces** the whole domain. A raw import would wipe machine-local keys, so the script merges instead.
- Keys stripped from the tracked copy (machine-local or noise; the repo is public): `MSAppCenter*` (crash-reporter install/session/device IDs), `SU*` (Sparkle updater state), `NSWindow Frame *`, `NSNav*` (includes a last-opened path), `NSStatusItem *`, `searchDiscovery.*`, `settingsWindowShownOnFirstLaunch`.
- Left untracked on purpose: `com.lwouis.alt-tab-macos.license.plist` (private) and `…usage.plist` (~470 KB of usage stats).
- Ran the script on this machine and diffed the prefs before and after. All 41 tracked settings were unchanged. Only runtime keys AltTab rewrites on relaunch differed.

## Updating after changing settings in AltTab
```sh
defaults export com.lwouis.alt-tab-macos ~/.config/alt-tab/alt-tab.plist
# re-strip the keys listed above (or re-run the plistlib snippet), then:
chezmoi add ~/.config/alt-tab/alt-tab.plist
```

## Follow-up: `backup-alt-tab` script
- **Added** `dot_config/bin/executable_backup-alt-tab` (`~/.config/bin/backup-alt-tab`). It runs `defaults export` on `com.lwouis.alt-tab-macos`, strips the same key prefixes listed above, writes sorted XML to `~/.config/alt-tab/alt-tab.plist`, runs `chezmoi add`, then prints the git diff, "new (not committed yet)" or "no changes". `--no-add` skips the chezmoi step.
- This replaces the manual "Updating after changing settings" steps above. `dot_config/CLAUDE.md` now points to the script.
- Bug fixed during testing: the first version printed "changes:" with an empty diff when the plist was still untracked (`git diff` ignores untracked files).
