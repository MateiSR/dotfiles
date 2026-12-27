#!/usr/bin/env bash
# Validates the Noctalia and Hyprland configs in $HOME, for install.sh and run.sh.
set -euo pipefail

# noctalia exits 0 on unknown keys and bad values, it only prints a warning.
output=$(noctalia config validate "$HOME/.config/noctalia" 2>&1) || true
printf '%s\n' "$output"
if grep -qE '^(WARN|ERROR)' <<<"$output"; then
	exit 1
fi

DOTFILES_VERIFY_CONFIG=1 Hyprland --verify-config -c "$HOME/.config/hypr/hyprland.lua"
