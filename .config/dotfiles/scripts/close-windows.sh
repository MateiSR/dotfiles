#!/usr/bin/env bash
# Asks every window to close before the session ends, and waits up to 10 seconds for the
# ones that save something first. kitty has nothing to save and would only ask back.
set -euo pipefail

windows() {
	hyprctl clients -j | jq -r '.[] | select(.class != "kitty").address'
}

for address in $(windows); do
	hyprctl dispatch "hl.dsp.window.close({ window = \"address:$address\" })" > /dev/null
done

for _ in {1..50}; do
	[[ $(windows) ]] || exit 0
	sleep 0.2
done
