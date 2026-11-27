#!/bin/sh
# Prints the focused app's name on every focus change (ironbar script module, watch mode).

name() {
	[ -n "$1" ] || { echo Desktop; return; }
	file=$(grep -rlisx "StartupWMClass=$1" /usr/share/applications ~/.local/share/applications | head -n 1)
	[ -n "$file" ] || file=$(find /usr/share/applications ~/.local/share/applications -iname "$1.desktop" 2>/dev/null | head -n 1)
	app=$1
	[ -n "$file" ] && app=$(sed -n 's/^Name=//p' "$file" | head -n 1)
	# echo from the shell itself, so a closed pipe kills this script when the bar exits
	echo "$(printf '%s' "$app" | sed 's/&/\&amp;/g; s/</\&lt;/g')"
}

name "$(hyprctl activewindow | sed -n 's/^\s*class: //p')"
socat -u "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" - |
	while IFS= read -r line; do
		case $line in
		'activewindow>>'*)
			class=${line#*>>}
			name "${class%%,*}"
			;;
		esac
	done
