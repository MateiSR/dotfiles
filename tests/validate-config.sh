#!/usr/bin/env bash
# Validates the Noctalia and Hyprland configs in $HOME, for install.sh and run.sh.
set -euo pipefail

# noctalia exits 0 on unknown keys and bad values, it only prints a warning.
output=$(noctalia config validate "$HOME/.config/noctalia" 2>&1) || true
printf '%s\n' "$output"
if grep -qE '^(WARN|ERROR)' <<<"$output"; then
	exit 1
fi

# With -c, Hyprland would look for modules in the repo instead of next to the links,
# and miss that one is not linked.
DOTFILES_VERIFY_CONFIG=1 env -u HYPRLAND_CONFIG Hyprland --verify-config
