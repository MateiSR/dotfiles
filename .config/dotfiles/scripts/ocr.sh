#!/usr/bin/env bash
# Copy the text in the screenshot that Noctalia pipes in.
set -euo pipefail

if ! text=$(tesseract - - -l eng+ron); then
	notify-send --urgency=critical "Text not copied" "tesseract failed. It needs the eng and ron language data."
	exit 1
fi
if [[ -z $text ]]; then
	notify-send "No text found"
	exit
fi
printf '%s' "$text" | wl-copy
notify-send "Text copied" "$text"
