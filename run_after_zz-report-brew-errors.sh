#!/bin/bash
# Runs at the end of every `chezmoi apply`. If run_onchange_5-update_packages
# hit errors, print them here so they aren't buried in brew's output, then
# clear them so they're only shown once. The full log stays in place.
errors="$HOME/Library/Logs/chezmoi/brew-bundle-errors.txt"
[ -s "$errors" ] || exit 0

printf '\n\033[1;31m━━━ brew bundle had errors (other scripts still ran) ━━━\033[0m\n' >&2
sed 's/^/  /' "$errors" >&2
printf '\033[1;31mchezmoi will not rerun it until the Brewfile changes. Retry with:\033[0m\n' >&2
printf '  brew bundle install --file="%s" --no-upgrade\n\n' "$(chezmoi source-path)/Brewfile" >&2
rm -f "$errors"
exit 0
