# shellcheck shell=bash
# Runs the real bootstrap.sh in empty home directories. Sourced by run.sh.

new_home() {
	HOME=$(mktemp -d -p "$TMP")
	export HOME
}

# Everything in $HOME, with modification times to notice rewritten files.
snapshot() {
	find "$HOME" -printf '%P %l %T@\n' | sort
}

put() {
	mkdir -p "$(dirname "$HOME/$1")"
	echo "$2" > "$HOME/$1"
}

# repo_is_linked DIR: every file that .stow-local-ignore lets through, and nothing else.
repo_is_linked() {
	local file ignored
	ignored=$(grep -v '^#' .stow-local-ignore | paste -sd '|')
	find . -type f -printf '/%P\n' | grep -vP "$ignored" | sort > "$TMP/expected"
	diff "$TMP/expected" <(cd "$HOME" && find . -path ./dotfiles -prune -o -type l -printf '/%P\n' | sort)
	while IFS= read -r file; do
		[[ $(realpath "$HOME$file") == "$(realpath "$1")$file" ]]
	done < "$TMP/expected"
}

bootstrap_links_repo() {
	local noctalia
	new_home
	./bootstrap.sh
	repo_is_linked "$REPO"
	cmp .config/dotfiles/machine.lua.example "$HOME/.config/dotfiles/machine.lua"
	cmp .config/dotfiles/noctalia.toml.example "$HOME/.config/noctalia/zz-machine.toml"
	# Noctalia merges in this order, so only the last file can override the others.
	noctalia=("$HOME"/.config/noctalia/*.toml)
	[[ ${noctalia[-1]} == */zz-machine.toml ]]
	cmp .config/dotfiles/git.conf.example "$HOME/.config/dotfiles/git.conf"
	[[ -f $HOME/.config/dotfiles/scripts/gs_zipline_conf.sh ]]
}

# Where the README clones to.
bootstrap_links_repo_inside_home() {
	new_home
	mkdir "$HOME/dotfiles"
	tar -c --exclude=./.git . | tar -x -C "$HOME/dotfiles"
	"$HOME/dotfiles/bootstrap.sh"
	repo_is_linked "$HOME/dotfiles"
}

bootstrap_is_repeatable() {
	new_home
	put .config/starship.toml old
	./bootstrap.sh
	put .config/dotfiles/machine.lua mine
	snapshot > "$TMP/before"
	./bootstrap.sh
	diff "$TMP/before" <(snapshot)
}

bootstrap_prunes_stale_links() {
	new_home
	mkdir "$HOME/.config"
	ln -s "$REPO/.deleted" "$HOME/.deleted"
	ln -s "$REPO/.config/deleted.conf" "$HOME/.config/deleted.conf"
	ln -s /nonexistent "$HOME/.config/foreign"
	./bootstrap.sh
	[[ ! -L $HOME/.deleted && ! -L $HOME/.config/deleted.conf ]]
	[[ -L $HOME/.config/foreign ]]
}

bootstrap_backs_up_matugen_outputs() {
	local file backup
	new_home
	backup=$HOME/.local/state/dotfiles/matugen-backup
	for file in .config/starship.toml .config/gtk-3.0/gtk.css .config/kitty/matugen.conf; do
		put "$file" "old $file"
	done
	./bootstrap.sh
	for file in .config/starship.toml .config/gtk-3.0/gtk.css .config/kitty/matugen.conf; do
		[[ $(< "$backup/$file") == "old $file" ]]
		[[ ! -e $HOME/$file || -L $HOME/$file ]]
	done
}

bootstrap_stops_on_conflict() {
	new_home
	put .config/hypr/hyprland.lua mine
	put .config/starship.toml old
	snapshot > "$TMP/before"
	if ./bootstrap.sh; then false; fi
	diff "$TMP/before" <(snapshot)
}

bootstrap_dry_run_changes_nothing() {
	new_home
	put .config/starship.toml old
	snapshot > "$TMP/before"
	./bootstrap.sh --dry-run
	diff "$TMP/before" <(snapshot)
}

check "bootstrap links the repo and copies the examples" "stow diff" bootstrap_links_repo
check "bootstrap links a repo in the home directory" "stow diff" bootstrap_links_repo_inside_home
check "bootstrap a second time changes nothing" "stow diff" bootstrap_is_repeatable
check "bootstrap removes links to deleted files only" "stow diff" bootstrap_prunes_stale_links
check "bootstrap backs up old Matugen outputs" "stow diff" bootstrap_backs_up_matugen_outputs
check "bootstrap stops on a conflict before any change" "stow diff" bootstrap_stops_on_conflict
check "bootstrap --dry-run changes nothing" "stow diff" bootstrap_dry_run_changes_nothing
