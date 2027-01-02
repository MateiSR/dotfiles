#!/usr/bin/env bash
# usage: theme.sh DIRECTORY [HEIGHT]
# Draws the boot menu into DIRECTORY. GRUB scales neither fonts nor images, so the sizes
# are made for a screen of HEIGHT pixels, by default the largest connected one. The layout
# is centered and works at any resolution.
set -euo pipefail

mkdir -p -- "$1"
cd -- "$1"
height=${2:-$({ cat /sys/class/drm/*/modes 2> /dev/null || true; } | sed -nE 's/^[0-9]+x([0-9]+).*/\1/p' | sort -n | tail -1)}

# px N: N pixels on a 1080p screen
px() {
	echo $(($1 * ${height:-1080} / 1080))
}

# GRUB puts a row together from nine images. The ones of the other rows are invisible but
# as large, or the text would jump when a row is selected.
side=$(px 16)
corner=$(px 8)
width=$((2 * side + 1))
row_height=$((2 * corner + 1))
magick -size "$((8 * width))x$((8 * row_height))" xc:none -fill '#2A2A2E' \
	-draw "roundrectangle 0,0 $((8 * width - 1)),$((8 * row_height - 1)) $((8 * corner)),$((8 * corner))" \
	-filter box -resize "${width}x$row_height!" PNG32:row.png
for part in \
	"nw ${side}x$corner+0+0" "n 1x$corner+$side+0" "ne ${side}x$corner+$((side + 1))+0" \
	"w ${side}x1+0+$corner" "c 1x1+$side+$corner" "e ${side}x1+$((side + 1))+$corner" \
	"sw ${side}x$corner+0+$((corner + 1))" "s 1x$corner+$side+$((corner + 1))" \
	"se ${side}x$corner+$((side + 1))+$((corner + 1))"; do
	read -r name area <<< "$part"
	magick row.png -crop "$area" +repage "PNG32:selected_$name.png"
	magick "selected_$name.png" -alpha transparent "PNG32:row_$name.png"
done
rm row.png

# Inter has features that GRUB does not know, and each one is a warning.
mkfont() {
	grub-mkfont "$@" 2> >(grep -v "unsupported font feature" >&2)
}

inter=/usr/share/fonts/inter/Inter.ttc
latin=0x20-0x7e,0xa0-0x17f
bold=$(fc-query --format '%{index} %{style}\n' "$inter" | sed -n '/ Bold$/ { s///p; q }')
mkfont --force-autohint --index 0 --name Inter --size "$(px 20)" --range "$latin" --output text.pf2 "$inter"
mkfont --force-autohint --index 0 --name Inter --size "$(px 15)" --range "$latin" --output small.pf2 "$inter"
mkfont --index "$bold" --name Clock --size "$(px 72)" --range 0x30-0x39 --output clock.pf2 "$inter"
mkfont --name Mono --size "$(px 16)" --range "$latin,0x2190-0x2193,0x2500-0x259f,0x25b2-0x25c4" \
	--output mono.pf2 /usr/share/fonts/TTF/JetBrainsMonoNerdFont-Regular.ttf

# The countdown is where the login and lock screens have their clock.
cat > theme.txt <<END
title-text: ""
desktop-color: "#000000"
terminal-font: "Mono Regular $(px 16)"
terminal-left: "0"
terminal-top: "0"
terminal-width: "100%"
terminal-height: "100%"
terminal-border: "$(px 24)"

+ label {
  id = "__timeout__"
  left = 50%-$(px 320)
  top = 50%-$(px 190)
  width = $(px 640)
  height = $(px 90)
  align = "center"
  font = "Clock Bold $(px 72)"
  color = "#E5E5E7"
  text = "%d"
}

+ boot_menu {
  left = 50%-$(px 320)
  top = 50%-$(px 60)
  width = $(px 640)
  height = $(px 400)
  item_font = "Inter Regular $(px 20)"
  item_color = "#8E8E93"
  selected_item_color = "#E5E5E7"
  item_pixmap_style = "row_*.png"
  selected_item_pixmap_style = "selected_*.png"
  item_height = $(px 28)
  item_spacing = $(px 20)
  item_padding = 0
  item_icon_space = 0
  icon_width = 0
  icon_height = 0
  scrollbar = false
}

+ label {
  left = 0
  top = 100%-$(px 60)
  width = 100%
  height = $(px 24)
  align = "center"
  font = "Inter Regular $(px 15)"
  color = "#8E8E93"
  text = "Enter: start     E: edit     C: command line     Esc: back"
}
END
