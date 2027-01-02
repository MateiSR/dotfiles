# shellcheck shell=bash
# Checks of the files themselves. Sourced by run.sh.

# files PATTERN: templates are not valid until they are rendered, and the Zipline
# config is a machine-local file that git ignores.
files() {
	find . \( -path ./.git -o -path ./.config/noctalia/templates -o -name gs_zipline_conf.sh \) -prune -o -type f -name "$1" -print0
}

shell_syntax() { files '*.sh' | xargs -0 -n1 bash -n; }
shell_lint() { files '*.sh' | xargs -0 shellcheck --exclude=SC1091; }
fish_syntax() { files '*.fish' | xargs -0 -n1 fish -n; }
noctalia_plugins_lint() { noctalia plugins lint .config/noctalia/plugins/* | grep -qx '0 errors, 0 warnings'; }
lua_syntax() { { files '*.lua'; files '*.lua.example'; } | xargs -0 -n1 luac -p; }

toml_syntax() {
	files '*.toml' | xargs -0 python3 -c '
import sys, tomllib
for path in sys.argv[1:]:
	try:
		tomllib.load(open(path, "rb"))
	except tomllib.TOMLDecodeError as error:
		sys.exit(f"{path}: {error}")'
}

# Zed allows trailing commas in its JSON files.
json_syntax() {
	local file
	while IFS= read -r -d '' file; do
		echo "$file"
		if [[ $file == ./.config/zed/* ]]; then
			sed -zE 's/,(\s*[]}])/\1/g' "$file" | jq empty
		else
			jq empty "$file"
		fi
	done < <(files '*.json')
}

paclists_are_sorted_lists() {
	local list
	for list in Paclists/Hyprland/*; do
		LC_ALL=C sort --unique --check "$list"
		absent -n '^$|\s' "$list"
	done
}

# The ArchISO list mirrors the upstream live image, so it may repeat others.
paclists_do_not_overlap() {
	local duplicates
	duplicates=$(find Paclists/Hyprland -name '*.txt' ! -name 'ArchISO*' -exec cat {} + | sort | uniq -d)
	echo "$duplicates"
	[[ -z $duplicates ]]
}

package_names_resolve() {
	local gpu
	for gpu in amd intel nvidia; do
		./install.sh --dry-run --gpu "$gpu" --with-xorg --with-archiso --with-greeter --with-grub-theme
	done
}

# Only the migration in bootstrap.sh and the README may name them, and the tests.
no_references_to_removed_programs() {
	grep -rIniE '\b(ironbar|swaync|swayosd|matugen|orchis|sddm-astronaut|omf|awww|waypaper|wlogout|hyprlock|wayfreeze)\b' . --exclude-dir=.git |
		absent -v '^\./(README\.md|bootstrap\.sh|tests/(static|bootstrap)\.sh):'
}

configs_validate() {
	./bootstrap.sh
	tests/validate-config.sh
	noctalia theme .config/dotfiles/wallpapers/er-1.jpeg \
		--render ".config/noctalia/templates/hyprland.lua:$HOME/.config/hypr/noctalia.lua"
	cp tests/machine.lua "$HOME/.config/dotfiles/machine.lua"
	tests/validate-config.sh
	rm "$HOME/.config/hypr/hardware.lua"
	if tests/validate-config.sh; then false; fi
}

noctalia_commands_exist() {
	comm -23 <(grep -rhoE 'noctalia msg [a-z-]+' .config ./*.sh README.md | cut -d ' ' -f 3 | sort -u) \
		<(noctalia msg --help | awk '{ print $1 }' | sort -u) | absent .
}

# Runs the commands of the Hyprland binds, its autostart and hypridle with nothing in
# PATH. bash then only reports each program instead of starting it.
started_programs_are_listed() {
	local command other=(gdbus gsettings gtk-launch hyprctl kwriteconfig6 loginctl systemctl xdg-settings xrandr)
	./bootstrap.sh
	{
		lua tests/hyprland.lua
		sed -nE 's/^\s*(\w+_cmd|on-\w+) = //p' .config/hypr/hypridle.conf | tr '\n' '\0'
	} > "$TMP/commands"
	# shellcheck disable=SC2016 # expands in the inner bash
	while IFS= read -r -d '' command; do
		command=${command/#\~/$HOME}
		# Also the scripts that a command hands to another program.
		grep -oE '(~|/)[^ ]*/dotfiles/scripts/[^ ]+' <<<"$command" | while IFS= read -r script; do
			[[ -x ${script/#\~/$HOME} ]] || echo "$script" >> "$TMP/programs"
		done || true
		if [[ $command != "$HOME"/* ]]; then
			PATH=/nonexistent "$BASH" -c 'command_not_found_handle() { echo "$1" >> "$0"; }; eval "$1"' "$TMP/programs" "$command"
		fi
	done < "$TMP/commands"
	comm -23 <(sort -u "$TMP/programs") \
		<({ printf '%s\n' "${other[@]}"; sed 's/-bin$//' Paclists/Hyprland/*; } | sort -u) | absent .
}

# Each run repeats because the first one marks the session as started, which makes
# plugins.lua set up split-monitor-workspaces.
hyprland_callbacks_run() {
	local machine split=$HOME/.config/hypr/plugins/split-monitor-workspaces/lua
	./bootstrap.sh
	export HYPRLAND_INSTANCE_SIGNATURE=test
	mkdir -p "$split" "$XDG_RUNTIME_DIR/hypr/test"
	echo 'return setmetatable({}, { __index = function() return function() return function() end end end })' \
		> "$split/split-monitor-workspaces.lua"
	echo 'return { monitor_workspace_map = { { "1", "2", "3", "4", "5", "6" } } }' > "$split/globals.lua"
	for machine in .config/dotfiles/machine.lua.example tests/machine.lua none; do
		rm -f "$HOME/.config/dotfiles/machine.lua" "$XDG_RUNTIME_DIR/hypr/test/.started"
		[[ $machine == none ]] || cp "$machine" "$HOME/.config/dotfiles/machine.lua"
		lua tests/hyprland.lua > /dev/null
		lua tests/hyprland.lua > /dev/null
	done
}

# Turns the templates registered in the Noctalia config into a file for
# "noctalia theme --config" that renders them all into one directory.
template_config() {
	python3 -c '
import json, pathlib, sys, tomllib
config = pathlib.Path(".config/noctalia").resolve()
registered = {}
for path in sorted(config.glob("*.toml")):
	registered.update(tomllib.loads(path.read_text()).get("theme", {}).get("templates", {}))
for name, color in registered.get("custom_colors", {}).items():
	print(f"[config.custom_colors.{name}]")
	for key, value in color.items():
		print(f"{key} = {json.dumps(value)}")
for name, template in registered["user"].items():
	source = config / template["input_path"]
	output = pathlib.Path(sys.argv[1], source.name)
	print(f"[templates.{name}]")
	print(f"input_path = {json.dumps(str(source))}")
	print(f"output_path = {json.dumps(str(output))}")' "$1"
}

# templates_render SOURCE...: from a wallpaper, or from a palette file
templates_render() {
	local out
	out=$(mktemp -d -p "$TMP")
	template_config "$out" > "$TMP/templates.toml"
	noctalia theme "$@" --config "$TMP/templates.toml"
	diff <(ls "$out") <(ls .config/noctalia/templates)
	cd "$out" || return
	json_syntax
	toml_syntax
	lua_syntax
}

# accent_is_blue WALLPAPER SCHEME: whether the accent in the terminal is its own blue
accent_is_blue() {
	local out blue
	out=$(mktemp -d -p "$TMP")
	template_config "$out" > "$TMP/templates.toml"
	noctalia theme ".config/dotfiles/wallpapers/$1" --scheme "$2" --terminal-colors standard --config "$TMP/templates.toml"
	blue=$(sed -n 's/^color4 //p' "$out/kitty.conf")
	grep -qx "color111 $blue" "$out/kitty.conf" &&
		grep -qF "accent = \"$blue\"" "$out/nvim.lua" &&
		grep -qxF "theme[hi_fg]=\"$blue\"" "$out/btop.theme"
}

terminal_accent_has_color() {
	accent_is_blue torii-moonlight.png m3-monochrome
	! accent_is_blue eva-berserk.jpg m3-tonal-spot
}

# Telegram skips a color whose name is not defined further up, and only writes that to its log.
telegram_theme_is_complete() {
	local theme
	export XDG_CONFIG_HOME=$TMP/telegram
	theme=$XDG_CONFIG_HOME/telegram-desktop
	mkdir -p "$theme"
	template_config "$theme" > "$TMP/templates.toml"
	noctalia theme "$@" --config "$TMP/templates.toml"
	mv "$theme/telegram.tdesktop-theme" "$theme/colors.tdesktop-theme"
	awk -F '[:;] *' '/^[a-z]/ { if ($2 !~ /^#/ && !seen[$2]) { print; bad = 1 } seen[$1] = 1 } END { exit bad }' "$theme/colors.tdesktop-theme"
	.config/dotfiles/scripts/telegram-theme.sh
	bsdtar -xOf "$theme/noctalia.tdesktop-theme" colors.tdesktop-theme | cmp - "$theme/colors.tdesktop-theme"
	[[ $(bsdtar -xOf "$theme/noctalia.tdesktop-theme" background.png | wc -c) == 58 ]]
}

# GRUB replaces a font it does not find and leaves out a missing image, without an error.
boot_menu_is_complete() {
	local theme font name color
	theme=$TMP/grub
	system/grub/theme.sh "$theme" 1440
	sed -n 's/.*font[^"]*"\(.*\)"$/\1/p' "$theme/theme.txt" | while read -r font; do
		grep -qaF "$font" "$theme"/*.pf2
	done
	for name in {row,selected}_{nw,n,ne,w,c,e,sw,s,se}; do
		[[ -s $theme/$name.png ]]
	done
	grep -oE '#[0-9A-F]{6}' system/grub/theme.sh | while read -r color; do
		grep -q "$color" .config/noctalia/palettes/oled.json
	done
}

# Fails when an update of Adwaita changes the colors that folder-icons.sh replaces.
folder_icons_follow_the_palette() {
	local theme
	export GSETTINGS_BACKEND=memory XDG_DATA_HOME=$TMP/data
	theme=$XDG_DATA_HOME/icons/noctalia
	noctalia theme "$@" --render ".config/noctalia/templates/icons.theme:$theme/index.theme"
	.config/dotfiles/scripts/folder-icons.sh
	rsvg-convert "$theme/places/folder.svg" > /dev/null
	[[ -e $theme/places/user-home.svg && -e $theme/places/inode-directory.svg ]]
	# What is left are the grays of the network folder.
	grep -hoE '#[0-9a-f]{6}' "$theme"/places/*.svg | sort -u > "$TMP/icon-colors"
	[[ $(grep -cvE '^#(313133|77767b|9a9996|aeadab|c0bfbc)$' "$TMP/icon-colors") == 2 ]]
}

# Noctalia silently falls back to its own palette without this block.
palette_has_terminal_colors() {
	jq -e '.dark.terminal | (.normal | length == 8) and (.bright | length == 8)' .config/noctalia/palettes/oled.json
}

# These programs start with a broken config too, so what counts is that they stay quiet.
fish_starts_quietly() {
	HOME=$(mktemp -d -p "$TMP")
	mkdir "$HOME/.config"
	cp -R .config/fish "$HOME/.config/"
	fish --interactive --command true 2>&1 | absent .
}

starship_config_loads() {
	STARSHIP_CONFIG=.config/starship.toml starship prompt 2>&1 | absent WARN
}

kitty_config_loads() {
	kitty +runpy 'from kitty.config import load_config; load_config(".config/kitty/kitty.conf")' 2>&1 | absent Ignoring
}

zellij_config_loads() {
	zellij --config .config/zellij/config.kdl --layout .config/zellij/layouts/dev.kdl setup --check
}

check "shell syntax" "" shell_syntax
check "shellcheck" "shellcheck" shell_lint
check "fish syntax" "fish" fish_syntax
sourced=$(sed -nE 's/^ *(\w+) .*\| source$/\1/p' .config/fish/config.fish | xargs)
check "fish starts without errors" "fish $sourced" fish_starts_quietly
check "starship config loads" "starship" starship_config_loads
check "kitty config loads" "kitty" kitty_config_loads
check "zellij config and layout load" "zellij" zellij_config_loads
check "lua syntax" "luac" lua_syntax
check "toml syntax" "python3" toml_syntax
check "json syntax" "jq" json_syntax
check "paclists are sorted, one name per line" "" paclists_are_sorted_lists
check "no package is in two paclists" "" paclists_do_not_overlap
if ! command -v pacman >/dev/null; then
	skip "package names resolve" "pacman is not installed"
elif ! grep -qx multilib <<<"$(pacman-conf --repo-list)"; then
	skip "package names resolve" "multilib is not enabled"
elif ((EUID == 0)); then
	skip "package names resolve" "install.sh does not run as root"
elif ! curl -fsS --globoff --max-time 10 "https://aur.archlinux.org/rpc/v5/info?arg[]=paru" >/dev/null 2>&1; then
	skip "package names resolve" "the AUR does not answer"
else
	check "package names resolve" "" package_names_resolve
fi
check "no references to removed programs" "" no_references_to_removed_programs
check "noctalia palette has terminal colors" "jq" palette_has_terminal_colors
check "noctalia templates render from a wallpaper" "noctalia python3 jq luac diff" \
	templates_render .config/dotfiles/wallpapers/er-1.jpeg --terminal-colors standard
check "noctalia templates render from the oled palette" "noctalia python3 jq luac diff" \
	templates_render --theme-json .config/noctalia/palettes/oled.json
check "the terminal accent has color with a gray wallpaper" "noctalia python3" terminal_accent_has_color
check "boot menu theme is complete" "magick grub-mkfont fc-query" boot_menu_is_complete
check "telegram theme is complete" "noctalia bsdtar" \
	telegram_theme_is_complete .config/dotfiles/wallpapers/er-1.jpeg
check "folder icons follow a wallpaper" "noctalia gsettings rsvg-convert" \
	folder_icons_follow_the_palette .config/dotfiles/wallpapers/er-1.jpeg
check "folder icons follow the oled palette" "noctalia gsettings rsvg-convert" \
	folder_icons_follow_the_palette --theme-json .config/noctalia/palettes/oled.json
check "hyprland binds and event handlers run" "stow lua Hyprland" hyprland_callbacks_run
check "programs started by hyprland and hypridle are in the paclists" "stow lua Hyprland" started_programs_are_listed
check "noctalia msg commands exist" "noctalia" noctalia_commands_exist
check "noctalia plugins lint" "noctalia" noctalia_plugins_lint
check "noctalia and hyprland configs validate" "stow noctalia Hyprland" configs_validate
