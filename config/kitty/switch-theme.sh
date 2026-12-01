#!/usr/bin/env bash
# Switch kitty terminal theme between gruvbox_light and gruvbox_dark
# based on time of day: dark from 21:00 to 06:59, light otherwise.
# Applies live to all running kitty instances (no reload needed) and
# updates the theme.conf symlink used by new instances.

set -u

KITTY_DIR="${HOME}/.config/kitty"
THEMES_DIR="${KITTY_DIR}/kitty-themes/themes"
DARK_THEME="${THEMES_DIR}/gruvbox_dark.conf"
LIGHT_THEME="${THEMES_DIR}/gruvbox_light.conf"

hour=$(date +%H)
hour=$((10#$hour))

if (( hour >= 21 || hour < 7 )); then
    theme="$DARK_THEME"
else
    theme="$LIGHT_THEME"
fi

# Update symlink used by newly created kitty instances.
ln -sfn "kitty-themes/themes/$(basename "$theme")" "${KITTY_DIR}/theme.conf"

# Apply to all running kitty instances.
shopt -s nullglob
for sock in /tmp/kitty-*; do
    [ -S "$sock" ] || continue
    kitty @ --to "unix:${sock}" set-colors --all --configured "$theme" >/dev/null 2>&1 || true
done

exit 0
