#!/usr/bin/env bash
# Packs the colors that Noctalia wrote together with a plain background, because Telegram
# keeps its green pattern behind the chats when a theme has no image.
set -euo pipefail
cd -- "${XDG_CONFIG_HOME:-$HOME/.config}/telegram-desktop"

color=$(sed -n 's/^windowBg: #\(..\)\(..\)\(..\);.*/\\x\3\\x\2\\x\1/p' colors.tdesktop-theme)
# One pixel as BMP. Telegram looks for this name, but not at the extension.
printf 'BM\x3a\0\0\0\0\0\0\0\x36\0\0\0\x28\0\0\0\1\0\0\0\1\0\0\0\1\0\x18\0\0\0\0\0\4\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0%b\0' "$color" > background.png
bsdtar --format zip -cf .new colors.tdesktop-theme background.png
mv .new noctalia.tdesktop-theme
