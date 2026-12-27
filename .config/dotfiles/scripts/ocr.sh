#!/usr/bin/env bash
# Copy the text in a selected region of the screen.
set -euo pipefail

image=$(mktemp)
trap 'rm -f -- "$image"' EXIT
"$(dirname "$0")/grim_slurp.sh" -save "$image"

if ! text=$(tesseract "$image" - -l eng+ron); then
	notify-send --urgency=critical "Text not copied" "tesseract failed. It needs the eng and ron language data."
	exit 1
fi
if [[ -z $text ]]; then
	notify-send "No text found"
	exit
fi
printf '%s' "$text" | wl-copy
notify-send "Text copied" "$text"
