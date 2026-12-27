#!/usr/bin/env bash
# Makes the folders of the "noctalia" icon theme: Adwaita's, in the palette colors that
# Noctalia wrote to index.theme. Every other icon comes from Adwaita itself.
set -euo pipefail

theme=${XDG_DATA_HOME:-$HOME/.local/share}/icons/noctalia

# mix COLOR COLOR PERCENT_OF_THE_SECOND
mix() {
	local a=$((16#${1#\#})) b=$((16#${2#\#})) shift color=\#
	for shift in 16 8 0; do
		printf -v color '%s%02x' "$color" \
			$((((a >> shift & 255) * (100 - $3) + (b >> shift & 255) * $3) / 100))
	done
	echo "$color"
}

read -r primary secondary dark_primary dark_secondary _ < <(sed -n 's/^# colors //p' "$theme/index.theme")
# Halfway between the accent and its muted relative: a long list of folders in the full
# accent is too loud.
front=$(mix "$primary" "$secondary" 50)
back=$(mix "$(mix "$dark_primary" "$dark_secondary" 50)" "$front" 20)

# Only the folders use this light blue.
mapfile -t folders < <(grep -l '#a4caee' /usr/share/icons/Adwaita/scalable/*/*.svg)
((${#folders[@]})) || { echo "Adwaita's folders have new colors, update ${0##*/}" >&2; exit 1; }

# Open windows only reload icons when the name of the theme changes.
gsettings set org.gnome.desktop.interface icon-theme Adwaita
mkdir -p "$theme/places"
for folder in "${folders[@]}"; do
	sed -E "s/#(a4caee|62a0ea|afd4ff|c0d5ea)/$front/g; s/#438de6/$back/g" "$folder" > "$theme/places/.new"
	mv "$theme/places/.new" "$theme/places/${folder##*/}"
done
# Only here, not at login: GTK 4 shows no icons at all with a theme that does not exist yet.
gsettings set org.gnome.desktop.interface icon-theme noctalia
