#!/bin/bash
# Failures here never stop `chezmoi apply`: this script always exits 0 so the
# scripts after it still run. Problems go to $errors, and
# run_after_zz-report-script-errors.sh prints them at the end of the apply.
errors="$HOME/Library/Logs/chezmoi/login-items.errors"
mkdir -p "$(dirname "$errors")"
rm -f "$errors"
had_errors=no

problem() {
    had_errors=yes
    printf '%s\n' "$1" >> "$errors"
    printf '\033[1;31m⚠️  login items: %s\033[0m\n' "$1" >&2
}

retry_hint() {
    [ "$had_errors" = yes ] || return 0
    {
        echo "chezmoi will not rerun this until the script changes. Retry with:"
        echo '  bash "$(chezmoi source-path)/run_onchange_5.5-launch_apps_on_load.sh"'
    } >> "$errors"
}

# Login items only need Automation access to System Events (not Accessibility).
# Reading the login items is harmless and shows the Automation dialog if needed.
check_permissions() {
    echo "Checking System Events permissions..."

    if ! err=$(osascript -e 'tell application "System Events" to get name of every login item' 2>&1 >/dev/null); then
        problem "Can't control System Events: $err"
        problem "Allow your terminal in System Settings → Privacy & Security → Automation → System Events (or run: tccutil reset AppleEvents)"
        retry_hint
        exit 0
    fi

    echo "✅ System Events permissions granted"
}

# Check permissions before proceeding
check_permissions

# Array of application names (without .app extension)
apps=(
  "Ice"
  "Rectangle Pro"
  "Velja"
  "LaunchBar"
  "Hammerspoon"
  "InYourFace"
)

for app in "${apps[@]}"; do
    app_path="/Applications/$app.app"

    if [[ ! -d "$app_path" ]]; then
        problem "$app not found in /Applications, not added to login items"
        continue
    fi

    # Check if the app is already in login items
    exists=$(osascript <<EOF
tell application "System Events"
    return name of every login item contains "$app"
end tell
EOF
)

    if [[ "$exists" == "true" ]]; then
        echo "✅ $app is already in login items"
    else
        echo "➕ Adding $app to login items..."
        if ! err=$(osascript -e "tell application \"System Events\" to make login item at end with properties {path:\"$app_path\", hidden:false}" 2>&1 >/dev/null); then
            problem "Couldn't add $app to login items: $err"
        fi
    fi
done

# Final check: list all login items
echo -e "\n📋 Current login items:"
osascript -e 'tell application "System Events" to get the name of every login item'

retry_hint
exit 0
