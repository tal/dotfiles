# Track Rectangle Pro settings in chezmoi

Same pattern as Velja: allowlisted plist + backup script + `run_onchange` import.

## Added
- `dot_config/rectangle-pro/rectangle-pro.plist`: shortcuts, gestures, snap areas, reticle, stash, todo and menu settings.
- `dot_config/bin/executable_backup-rectangle-pro`: exports the domain, keeps allowlisted settings, `chezmoi add`s and shows the diff. Also picked up by `backup`.
- `run_onchange_after_rectangle-pro-import.sh.tmpl`: merges the tracked plist into live prefs, quitting/relaunching Rectangle Pro if running.

## Learned
- The prefs domain is `com.knollsoft.Hookshot` (the app's old name), not `com.knollsoft.Rectangle` (the free app).
- An empty dict for an action means its shortcut was cleared, so empty dicts are tracked.
- The import merges, so a key missing from the tracked plist is left as it is in live prefs, not reset.

## Not tracked
| Key(s) | Why |
|---|---|
| `Paddle*`, `fld`, `~/Library/Application Support/Rectangle Pro/*.padl`, `*.spadl` | License data or opaque values (public repo) |
| `displayCache`, `todoWindowTitle`, `todoMode`, `lastCloudSync`, `lastVersion` | Per-machine state |
| `SU*`, `NS*`, `*Notified`, `removeLayoutAlertShown`, `notifiedOfProblemApps` | Updater/AppKit state and one-time notices |
