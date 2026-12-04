#!/bin/bash
# Runs at the end of every `chezmoi apply`. Scripts that are allowed to fail
# without stopping the apply (brew bundle, login items) write what went wrong to
# ~/Library/Logs/chezmoi/<name>.errors. Print each one here so it isn't buried
# in other output, then delete it so it's only shown once.
dir="$HOME/Library/Logs/chezmoi"
shopt -s nullglob
for f in "$dir"/*.errors; do
  [ -s "$f" ] || { rm -f "$f"; continue; }
  name=$(basename "$f" .errors)
  printf '\n\033[1;31m━━━ %s had errors (other scripts still ran) ━━━\033[0m\n' "$name" >&2
  sed 's/^/  /' "$f" >&2
  rm -f "$f"
done
exit 0
