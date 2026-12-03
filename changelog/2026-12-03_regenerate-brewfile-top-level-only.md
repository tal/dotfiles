# Regenerate Brewfile from installed packages (top-level only)

## Changes
- Deleted `dot_config/Brewfile` (→ `~/.config/Brewfile`, Jan 2025) and the root `Brewfile` (May 2025); both were stale and had drifted from each other.
- New root `Brewfile` generated with `brew bundle dump`, then filtered so `brew` lines are only `brew leaves` (formulae nothing else depends on).
- Root `Brewfile` is the one `run_onchange_5-update_packages.sh.tmpl` installs; `~/.config/Brewfile` no longer exists.

## Counts
| Kind | Count |
|---|---|
| tap | 19 |
| brew | 99 |
| cask | 94 |
| mas | 78 |
| vscode | 61 |
| npm | 8 |
| uv | 1 |

## Learned / corrected
- Old Brewfile covered 45 casks; 99 were installed (55 missing).
- Deprecated taps `homebrew/bundle` and `homebrew/cask-fonts` are gone from the new file.
- `brew bundle dump --describe` is now disabled; descriptions are included by default.
- Dropped 14 formulae that are dependencies of others: libssh2, libgit2, node, glib, harfbuzz, ffmpeg, yt-dlp, git-lfs, unbound, gnutls, libass, qt, vapoursynth, numpy. Some (node, ffmpeg, yt-dlp, git-lfs) may be wanted explicitly.
- `DDBrewfile` deleted (see Follow-up).

## Next
- User prunes unrecognized/unwanted entries by hand.

## Follow-up
- Deleted `DDBrewfile` (work-only packages, 15 casks) at user's request; removed its references from `CLAUDE.md`.
- User pruned the Brewfile by hand.
- Added `brew "bun"` (homebrew/core). Bun on this machine came from the official installer (`~/.bun/bin/bun`), so the dump never listed it.
- Added `tap "stablyai/orca"` + `cask "stablyai/orca/orca"` (fully qualified: plain `orca` cask is plotly's chart tool).
