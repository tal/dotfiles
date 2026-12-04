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
- Added root `Brewfile` to `.chezmoiignore`. It was also being deployed to `~/Brewfile` (that copy was the stale Aug 2025 one); the install script reads the source copy directly, so the deployed copy was useless.
- Added `bootstrap-new-mac.sh` (ignored by chezmoi; AirDrop + `bash` it on a new Mac). Order: Xcode CLT → Homebrew → 1Password + `op` signed in → App Store sign-in → SSH key check → `chezmoi init --apply tal` (HTTPS) → switch remote to SSH if keys exist.
- Found: `run_before_0-decrypt-age-key` needs `op` before the Brewfile installs it, so a bare `chezmoi init --apply` fails on a fresh Mac — the bootstrap installs 1Password first.
- Found: `~/.ssh` symlinks to `~/.config/dotfiles/ssh`, which chezmoi doesn't track; keys must be copied by hand.
- Bug (new Mac): `install-age-key` failed with `"chezmoi age key" isn't an item in the "Private" vault`. Not a circular `op` dependency: `op` was signed in, but two accounts exist (personal `my.1password.com` + work `nectarsocial`), and `op` defaulted to the work one, whose own "Private" vault has no key. Fixed by pinning `--account my.1password.com` (overridable via `OP_ACCOUNT`) in `install-age-key`, and the bootstrap's sign-in check now targets the personal account.
- Note: a second document "chezmoi age key (~/.config/age/key.txt)" also exists in Private (same size); the script uses the exact title "chezmoi age key".
- `bootstrap-new-mac.sh` now exports `OP_ACCOUNT=my.1password.com` so it works even if the cloned repo has the old, unpinned `install-age-key` (`op` honors `OP_ACCOUNT`). Copied to `~/Downloads` for AirDrop.
- Bug (new Mac): re-run failed with `git@github.com: Permission denied (publickey)`. The first partial apply deployed `~/.gitconfig`, whose `url."git@github.com:".insteadOf = https://github.com/` silently turns the HTTPS clone into SSH. Bootstrap now sets `GIT_CONFIG_GLOBAL=/dev/null` for the chezmoi step when SSH keys are missing (also protects brew tap clones).
- Removed `brew "sourcery"`: it requires full Xcode (`depends_on xcode`), so it fails on a fresh Mac that only has the Command Line Tools ("An unsatisfied requirement failed this build").
- Moved the bootstrap script to `dot_config/bin/executable_bootstrap-new-mac` so chezmoi deploys it to `~/.config/bin/bootstrap-new-mac` on every Mac (was repo-root + ignored). Removed its `.chezmoiignore` entry.
- TestFlight: the 14 `mas ... id: 0` entries were TestFlight betas, which mas cannot install. Replaced with a comment listing them under the `mas` section; `mas "TestFlight"` stays so the TestFlight app itself installs.
