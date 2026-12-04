#!/bin/bash
# bootstrap-new-mac.sh — take a fresh Mac to "chezmoi applied".
#
# AirDrop this file to the new Mac, then run:
#   bash ~/Downloads/bootstrap-new-mac.sh
#
# Safe to re-run: every step checks whether it's already done.
#
# Order matters: chezmoi's run_before_0-decrypt-age-key fetches the age key
# from 1Password with `op`, which runs BEFORE the Brewfile install. So
# 1Password + its CLI must be installed and signed in before chezmoi runs.

set -euo pipefail

DOTFILES_REPO="tal"                              # github.com/tal/dotfiles, cloned over HTTPS
SSH_KEY_DIR="$HOME/.config/dotfiles/ssh"         # ~/.ssh symlinks here; not tracked by chezmoi
POLL_SECONDS=5

# Personal 1Password account. Exported so EVERY `op` call — including the
# install-age-key script inside the cloned repo, even an older copy that doesn't
# pin the account — uses it instead of defaulting to the work account, whose
# own "Private" vault has no age key.
export OP_ACCOUNT="my.1password.com"

step()  { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
ok()    { printf '\033[1;32m  ✓ %s\033[0m\n' "$*"; }
warn()  { printf '\033[1;33m  ! %s\033[0m\n' "$*"; }
pause() { printf '\033[1m  → %s [Enter] \033[0m' "$*"; read -r _; }

# ---------------------------------------------------------------------------
step "Xcode Command Line Tools"
if xcode-select -p >/dev/null 2>&1; then
    ok "already installed"
else
    xcode-select --install || true
    echo "  Finish the installer dialog; waiting..."
    until xcode-select -p >/dev/null 2>&1; do sleep "$POLL_SECONDS"; done
    ok "installed"
fi

# ---------------------------------------------------------------------------
step "Homebrew"
if ! command -v brew >/dev/null 2>&1; then
    for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew; do
        [ -x "$candidate" ] && eval "$("$candidate" shellenv)" && break
    done
fi
if command -v brew >/dev/null 2>&1; then
    ok "already installed"
else
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew; do
        [ -x "$candidate" ] && eval "$("$candidate" shellenv)" && break
    done
    ok "installed"
fi

# ---------------------------------------------------------------------------
step "1Password + CLI (needed to fetch the chezmoi age key)"
for cask in 1password 1password-cli; do
    if brew list --cask "$cask" >/dev/null 2>&1; then
        ok "$cask already installed"
    else
        brew install --cask "$cask"
    fi
done

if op vault list --account "$OP_ACCOUNT" >/dev/null 2>&1; then
    ok "op is signed in"
else
    open -a "1Password"
    echo "  In 1Password:"
    echo "    1. Sign in to your PERSONAL account ($OP_ACCOUNT), not just work"
    echo "    2. Settings → Developer → turn on 'Integrate with 1Password CLI'"
    until op vault list --account "$OP_ACCOUNT" >/dev/null 2>&1; do
        pause "Done? (approve the unlock prompt if one appears)"
    done
    ok "op is signed in"
fi

# ---------------------------------------------------------------------------
step "Mac App Store (the Brewfile has mas apps)"
open -a "App Store"
pause "Sign in to the App Store, then continue"

# ---------------------------------------------------------------------------
step "SSH keys"
if [ -d "$SSH_KEY_DIR" ]; then
    ok "found $SSH_KEY_DIR"
else
    warn "$SSH_KEY_DIR is missing; ~/.ssh will be a dangling symlink."
    warn "AirDrop the ssh folder from the old Mac, then: mkdir -p ~/.config/dotfiles && mv ~/Downloads/ssh $SSH_KEY_DIR"
    warn "Continuing anyway: the dotfiles clone uses HTTPS and doesn't need SSH."
fi

# ---------------------------------------------------------------------------
step "chezmoi (installs the Brewfile, sets defaults, launches apps)"
brew list chezmoi >/dev/null 2>&1 || brew install chezmoi
# Your ~/.gitconfig (deployed by chezmoi) rewrites https://github.com/ to SSH.
# Without SSH keys that breaks the dotfiles pull AND brew tap clones, so ignore
# the global gitconfig until the keys are in place.
if [ ! -d "$SSH_KEY_DIR" ]; then
    export GIT_CONFIG_GLOBAL=/dev/null
    warn "No SSH keys: ignoring ~/.gitconfig (its https→ssh rewrite) for this run"
fi
if [ -d "$(chezmoi source-path 2>/dev/null || echo /nonexistent)" ]; then
    echo "  Already initialized; pulling and applying..."
    chezmoi update
else
    chezmoi init --apply "$DOTFILES_REPO"
fi
ok "chezmoi applied"

if [ -d "$SSH_KEY_DIR" ]; then
    git -C "$(chezmoi source-path)" remote set-url origin "git@github.com:tal/dotfiles.git"
    ok "dotfiles remote switched to SSH"
fi

# ---------------------------------------------------------------------------
step "Done 🎉  Left for you to do by hand:"
cat <<'EOF'
  - Grant Accessibility / Input Monitoring: Karabiner, Hammerspoon, AeroSpace, LaunchBar, AltTab
  - Sign in: Slack, browsers, `gh auth login`, `gcloud auth login`
  - Copy over ~/.claude (memory, skills, settings.json — not managed by chezmoi)
  - Reinstall Claude Code plugins from your marketplace
  - Open a new terminal, then check `chezmoi diff` is empty
EOF
