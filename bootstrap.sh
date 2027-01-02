#!/usr/bin/env bash
# Links the repo into $HOME and moves files in the way to a backup folder. Safe to
# rerun. --dry-run only reports.
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# The repo is both the stow directory and the package, because stow silently
# links nothing when the stow directory is $HOME, the parent of ~/dotfiles.
STOW=(stow --no-folding -S -d "$ROOT" -t "$HOME")
BACKUP_DIR=${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/backup

# Real files that Matugen generated in $HOME before Noctalia replaced it.
# Some sit exactly where the repo now has a tracked file.
MATUGEN_OUTPUTS=(
	.cache/matugen/sddm-astronaut.conf
	.config/Vencord/themes/midnight-discord.css
	.config/btop/themes/matugen.theme
	.config/gtk-3.0/gtk.css
	.config/gtk-4.0/colors.css
	.config/hypr/matugen.conf
	.config/hypr/matugen.lua
	.config/ironbar/matugen.css
	.config/kitty/matugen.conf
	.config/nvim/matugen.lua
	.config/qt5ct/colors/matugen.conf
	.config/qt6ct/colors/matugen.conf
	.config/starship.toml
	.config/swaync/matugen.css
	.config/swayosd/matugen.css
	.config/vivaldi/mods/matugen.css
	.config/wlogout/matugen.css
	.config/zed/themes/matugen.json
	.config/zellij/themes/matugen.kdl
	.local/share/vicinae/themes/matugen.toml
)

case ${1:-} in
	"") dry_run=false ;;
	--dry-run) dry_run=true ;;
	*) printf 'usage: %s [--dry-run]\n' "$0" >&2; exit 2 ;;
esac

command -v stow >/dev/null || { echo "install stow first: sudo pacman -S stow" >&2; exit 1; }

to_move=()
for file in "${MATUGEN_OUTPUTS[@]}"; do
	if [[ -f $HOME/$file && ! -L $HOME/$file ]]; then
		to_move+=("$file")
	fi
done

# A copy, not a link: Flatpak shows the folder to its apps at a path where the link is broken.
GTK4_CSS=.config/gtk-4.0/gtk.css
if [[ -e $HOME/$GTK4_CSS ]] && ! cmp -s -- "$ROOT/$GTK4_CSS" "$HOME/$GTK4_CSS"; then
	to_move+=("$GTK4_CSS")
fi

# Files that are about to move do not count as conflicts.
simulate() {
	"${STOW[@]}" --simulate "${to_move[@]/#/--ignore=}" "$@" . 2>&1
}

mapfile -t files < <(simulate | sed -n 's/.* over existing target \(.*\) since neither a link nor a directory .*/\1/p')
to_move+=("${files[@]}")

# What is left are links, which another tool may manage and which can break when moved,
# and directories, which can hold more than the repo replaces.
if ! conflicts=$(simulate); then
	printf '%s\n' "$conflicts" "Nothing was changed. Only files are moved to a backup, so move links and directories yourself." >&2
	exit 1
fi

if $dry_run; then
	simulate -v
	((${#to_move[@]} == 0)) || printf 'BACK UP: %s\n' "${to_move[@]}"
	exit 0
fi

for file in "${to_move[@]}"; do
	install -d -- "$(dirname -- "$BACKUP_DIR/$file")"
	mv -v --backup=numbered -- "$HOME/$file" "$BACKUP_DIR/$file"
done

"${STOW[@]}" -v .
install -C -D -m644 -- "$ROOT/$GTK4_CSS" "$HOME/$GTK4_CSS"

# Stow only looks at what the repo contains now, so links to files that were
# deleted from the repo stay behind, dangling.
repo=$(realpath -- "$ROOT")
while IFS= read -r -d '' link; do
	if [[ $(realpath -m -- "$link") == "$repo"/* ]]; then
		rm -v -- "$link"
	fi
done < <(find "$HOME" -maxdepth 1 -xtype l -print0; find "$HOME/.config" -xtype l -print0)

copy_example() {
	[[ -e $HOME/.config/$2 ]] || cp -v -- "$ROOT/.config/dotfiles/$1" "$HOME/.config/$2"
}
copy_example machine.lua.example dotfiles/machine.lua
copy_example noctalia.toml.example noctalia/zz-machine.toml
copy_example git.conf.example dotfiles/git.conf
copy_example scripts/gs_zipline_conf_example.sh dotfiles/scripts/gs_zipline_conf.sh

# Hyprland reloads by itself when a pull changes its config, but that is before
# files that are new in the repo are linked.
if hyprctl version >/dev/null 2>&1; then
	hyprctl reload
fi
if noctalia msg status >/dev/null 2>&1; then
	noctalia msg config-reload
	noctalia msg templates-apply
fi

cat <<-'NEXT'

	Done. Machine settings, not tracked by git:
	  ~/.config/dotfiles/machine.lua                  monitors, gpu, plugins, autostart
	  ~/.config/noctalia/zz-machine.toml              pure black for OLED, lock screen clock
	  ~/.config/dotfiles/git.conf                     git identity
	  ~/.config/dotfiles/scripts/gs_zipline_conf.sh   Zipline upload key
NEXT

if ((${#to_move[@]})); then
	printf '\nYour old files are now in %s:\n' "$BACKUP_DIR"
	printf '  %s\n' "${to_move[@]}"
fi
