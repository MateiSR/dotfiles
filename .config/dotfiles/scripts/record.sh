#!/usr/bin/env bash
# Record a screen, window or region, chosen in Hyprland's share picker. Run it again to stop.
set -euo pipefail

if pkill --signal INT --full '^gpu-screen-recorder '; then
	exit
fi

mkdir -p ~/Videos
video=~/Videos/$(date +%Y-%m-%d_%H-%M-%S).mp4
status=0
gpu-screen-recorder -w portal -a default_output -o "$video" || status=$?

picker_cancelled=60
case $status in
0) notify-send "Recording saved" "$video" ;;
"$picker_cancelled") ;;
*) notify-send --urgency=critical "Recording failed" "gpu-screen-recorder exited with status $status." ;;
esac
