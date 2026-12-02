#!/bin/sh
# Prints the focused app's name on every focus change (ironbar label, watch mode) and
# sets the app_open ironvar, which hides the pill while no window is focused.

steam_name() {
	sed -n 's/^\s*"path"\s*"\(.*\)"$/\1/p' ~/.local/share/Steam/steamapps/libraryfolders.vdf 2>/dev/null |
		while IFS= read -r library; do
			sed -n 's/^\s*"name"\s*"\(.*\)"$/\1/p' "$library/steamapps/appmanifest_${1#steam_app_}.acf" 2>/dev/null
		done | head -n 1
}

# name CLASS TITLE
name() {
	case $1 in
	steam_app_*)
		# Non-Steam games have no manifest; their window title is the best name left.
		app=$(steam_name "$1")
		[ -n "$app" ] || app=$(printf '%s\n' "$2" | awk '{print substr($0, 1, 40)}')
		;;
	*)
		file=$(grep -rlisx "StartupWMClass=$1" /usr/share/applications ~/.local/share/applications | head -n 1)
		[ -n "$file" ] || file=$(find /usr/share/applications ~/.local/share/applications -iname "$1.desktop" 2>/dev/null | head -n 1)
		app=
		[ -n "$file" ] && app=$(sed -n 's/^Name=//p' "$file" | head -n 1)
		;;
	esac
	[ -n "$app" ] || app=$1
	# echo from the shell itself, so a closed pipe kills this script when the bar exits
	echo "$(printf '%s' "$app" | sed 's/&/\&amp;/g; s/</\&lt;/g')"
}

# show CLASS TITLE
show() {
	open=0
	[ -n "$1" ] && open=1
	if [ "$open" != "$last" ]; then
		# the bar's IPC socket may not be up yet on the first call; give up after
		# 5s so a watcher whose bar has gone does not spin forever
		tries=0
		until ironbar var set app_open "$open" >/dev/null 2>&1 || [ "$tries" -ge 25 ]; do
			tries=$((tries + 1))
			sleep 0.2
		done
		last=$open
	fi
	[ "$open" = 1 ] || { echo; return; }
	name "$1" "$2"
}

last=
show "$(hyprctl activewindow | sed -n 's/^\s*class: //p')" "$(hyprctl activewindow | sed -n 's/^\s*title: //p')"
socat -u "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" - |
	while IFS= read -r line; do
		case $line in
		'activewindow>>'*)
			window=${line#*>>}
			show "${window%%,*}" "${window#*,}"
			;;
		esac
	done
