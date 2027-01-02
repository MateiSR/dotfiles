#!/usr/bin/env bash
# Installs the packages and applies the dotfiles. Safe to rerun.
set -euo pipefail
umask 022

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
SPLIT_REPO=https://github.com/zjeffer/split-monitor-workspaces
SPLIT_DIR=$HOME/.config/hypr/plugins/split-monitor-workspaces
SOUND_REPO=https://github.com/cadecomposer/modern-minimal-ui-sounds
SOUND_DIR=$HOME/.local/share/sounds/modern-minimal-ui-sounds

usage() {
	cat <<'EOT'
Usage: ./install.sh [options]

  --gpu amd|intel|nvidia  Install the matching graphics stack
  --with-xorg             Include the optional Xorg paclist
  --with-archiso          Include the optional ArchISO paclist
  --with-greeter          Install and configure greetd with the Noctalia greeter
  --with-grub-theme       Install the boot menu theme, if this system boots with GRUB
  --dry-run               Run the checks and print the actions without changing anything
  -h, --help              Show this help
EOT
}

die() {
	printf 'error: %s\n' "$*" >&2
	exit 1
}

step() {
	printf '\n==> %s\n' "$*"
}

run() {
	printf '  '
	printf '%q ' "$@"
	printf '\n'
	$DRY_RUN || "$@"
}

lists=(Apps Coding Fonts Hyprland MMedia Net Print)
DRY_RUN=false
WITH_GREETER=false
WITH_GRUB_THEME=false
while (($#)); do
	case $1 in
		--gpu)
			case ${2:-} in
				amd|intel|nvidia) lists+=(Drivers_common "Drivers_$2") ;;
				*) die "--gpu needs amd, intel, or nvidia" ;;
			esac
			shift
			;;
		--with-xorg) lists+=(Xorg) ;;
		--with-archiso) lists+=(ArchISO) ;;
		--with-greeter) lists+=(Greeter); WITH_GREETER=true ;;
		--with-grub-theme) lists+=(Grub); WITH_GRUB_THEME=true ;;
		--dry-run) DRY_RUN=true ;;
		-h|--help) usage; exit 0 ;;
		*) die "unknown option: $1" ;;
	esac
	shift
done

mapfile -t official_packages < <(cd Paclists/Hyprland && sort -u "${lists[@]/%/_paclist.txt}")
mapfile -t aur_packages < Paclists/Hyprland/AUR_paclist.txt

# A prebuilt module, such as linux-cachyos-nvidia-open, conflicts with the DKMS one.
if [[ ${lists[*]} == *Drivers_nvidia* && $(pacman -Qq NVIDIA-MODULE 2>/dev/null) == ?(nvidia-open-dkms) ]]; then
	# DKMS needs the headers of each kernel. Only missing ones are added, because those of
	# a self-built kernel are in no repo.
	mapfile -t kernels < <(pacman -Qqo /usr/lib/modules/*/pkgbase)
	mapfile -t headers < <(pacman -T "${kernels[@]/%/-headers}")
	official_packages+=(nvidia-open-dkms "${headers[@]}")
fi

problems=()

check_packages() {
	local output name
	if ! grep -qx multilib <<<"$(pacman-conf --repo-list)"; then
		problems+=("enable [multilib] in /etc/pacman.conf: the lists contain lib32 packages")
	fi
	# -dd checks only the names. Without it, pacman simulates installing the lists without
	# upgrading the rest, which fails whenever an installed package is outdated.
	if ! output=$(pacman -Sp -dd "${official_packages[@]}" 2>&1 >/dev/null </dev/null); then
		problems+=("pacman does not find every package (if the databases are old, run sudo pacman -Syu first):
$output")
	fi
	if output=$(curl -fsS --globoff "https://aur.archlinux.org/rpc/v5/info?$(printf 'arg[]=%s&' "${aur_packages[@]}")" 2>&1); then
		for name in "${aur_packages[@]}"; do
			[[ $output == *"\"Name\":\"$name\""* ]] || problems+=("not in the AUR: $name")
		done
	else
		problems+=("cannot query the AUR: $output")
	fi
}

check_checkout() {
	local repo=$1 dir=$2 origin
	[[ -e $dir ]] || return 0
	origin=$(git -C "$dir" remote get-url origin 2>/dev/null || true)
	if [[ ${origin%.git} != "$repo" ]]; then
		problems+=("$dir is not a checkout of $repo")
	elif [[ -n $(git -C "$dir" status --porcelain) ]]; then
		problems+=("$dir has local changes")
	fi
}

update_checkout() {
	local repo=$1 dir=$2 branch=$3
	if [[ -e $dir ]]; then
		run git -C "$dir" remote set-branches origin '*'
		run git -C "$dir" fetch --prune origin
		run git -C "$dir" switch "$branch"
		run git -C "$dir" merge --ff-only "origin/$branch"
	else
		run git clone --branch "$branch" "$repo" "$dir"
	fi
}

# False on a console, and after an update until the next login.
session_is_current() {
	[[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] || return 1
	[[ $(hyprctl version -j | jq .abiHash) == $(Hyprland --version-json | jq .abiHash) ]]
}

# Such a session was started before Noctalia replaced the old lock screen.
warn_if_session_cannot_lock() {
	[[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] || return 0
	if ! noctalia msg status >/dev/null 2>&1; then
		cat <<-'EOT'

			This session cannot lock its screen, because Noctalia is not running in it.
			Do not leave it unattended, and log out as soon as install.sh is done.
		EOT
	fi
}

((EUID != 0)) || die "run this as your user, not root"
command -v pacman >/dev/null || die "this installer requires Arch Linux"

step "Checks"
for tool in sudo curl stow; do
	command -v "$tool" >/dev/null || problems+=("$tool is required")
done
check_packages
check_checkout "$SPLIT_REPO" "$SPLIT_DIR"
check_checkout "$SOUND_REPO" "$SOUND_DIR"
if command -v stow >/dev/null && ! output=$(./bootstrap.sh --dry-run 2>&1); then
	problems+=("the dotfiles cannot be linked:
$output")
fi
if ((${#problems[@]})); then
	printf 'Nothing was changed. Fix these first:\n' >&2
	printf -- '- %s\n' "${problems[@]}" >&2
	exit 1
fi

warn_if_session_cannot_lock

# Before the long part, because a pull has already changed the files that are linked.
step "Dotfiles"
run ./bootstrap.sh

step "Official packages"
run sudo pacman -Syu --needed "${official_packages[@]}"

# rustup comes without a toolchain, and paru needs cargo to build.
if ! rustup default >/dev/null 2>&1; then
	step "Rust toolchain"
	run rustup default stable
fi

step "AUR packages"
if ! command -v paru >/dev/null; then
	paru_dir=$HOME/.cache/paru/clone/paru
	update_checkout https://aur.archlinux.org/paru.git "$paru_dir" master
	run makepkg --dir "$paru_dir" -si --needed
fi
run paru -S --needed paru "${aur_packages[@]}"

step "1Password"
run sudo install -C -D -m644 --backup=numbered system/1password/custom_allowed_browsers /etc/1password/custom_allowed_browsers

step "Flatpak"
# GTK 4 apps read the wallpaper colors from this folder.
run flatpak override --user --filesystem=xdg-config/gtk-4.0:ro

step "Sound theme"
update_checkout "$SOUND_REPO" "$SOUND_DIR" main
# The theme's own screen-capture.ogg links to a path on its author's machine. This one is
# found first, and hiding untracked files keeps the checkout clean for the next run.
run git -C "$SOUND_DIR" config status.showUntrackedFiles no
run ln -sfn camera-shutter.ogg "$SOUND_DIR/stereo/screen-capture.oga"

step "Hyprland plugins"
# hyprpm also exits 1 when an unrelated plugin fails to build or when the
# running session is older than the installed Hyprland.
run hyprpm update || true

step "split-monitor-workspaces"
if [[ $(pacman -Q hyprland 2>/dev/null) =~ ([0-9]+\.[0-9]+)\. ]]; then
	split_branch=release/${BASH_REMATCH[1]}.x
elif $DRY_RUN; then
	split_branch=release/INSTALLED_HYPRLAND_VERSION
else
	die "cannot read the installed Hyprland version"
fi
update_checkout "$SPLIT_REPO" "$SPLIT_DIR" "$split_branch"

if $WITH_GREETER; then
	step "Greeter"
	run sudo install -C -m644 --backup=numbered system/greetd/config.toml /etc/greetd/config.toml
	# greetd does not unlock the GNOME keyring at login by default. With -z the file
	# is one record, so this appends both lines unless they are already there.
	keyring='auth       optional     pam_gnome_keyring.so\nsession    optional     pam_gnome_keyring.so auto_start\n'
	run sudo sed -i -z "/pam_gnome_keyring/! s/\$/$keyring/" /etc/pam.d/greetd
	run sudo noctalia-greeter-apply-appearance --setup-system
	# The setup rewrites greeter.toml on every run, so numbered backups would pile up.
	greeter_toml=/var/lib/noctalia-greeter/greeter.toml
	run sudo cp --update=none "$greeter_toml" "$greeter_toml.orig"
	run sudo install -m644 system/greetd/greeter.toml "$greeter_toml"
	# Without this, every automatic sync would ask for a password.
	run sudo noctalia-greeter passwordless-sync enable "$(id -un)"
fi

if $WITH_GRUB_THEME; then
	step "Boot menu"
	# Copies, because GRUB reads them before the home directory is mounted.
	theme=$(mktemp -d)
	trap 'rm -r "$theme"' EXIT
	run system/grub/theme.sh "$theme"
	run sudo install -d /boot/grub/themes
	run sudo rm -rf /boot/grub/themes/dotfiles
	run sudo cp -r --no-preserve=all "$theme" /boot/grub/themes/dotfiles
	run sudo install -D -m644 system/grub/dotfiles.cfg /etc/default/grub.d/dotfiles.cfg
	run sudo cp --update=none /boot/grub/grub.cfg /boot/grub/grub.cfg.orig
	# It checks the new menu and keeps the old one if there is an error.
	run sudo grub-mkconfig -o /boot/grub/grub.cfg
fi

if ! $DRY_RUN; then
	step "Verification"
	tests/validate-config.sh
	if session_is_current; then
		hyprctl reload
		errors=$(hyprctl configerrors)
		[[ -z $errors ]] || die "Hyprland config errors: $errors"
	fi
fi

step "Done"
warn_if_session_cannot_lock
if $WITH_GREETER; then
	echo "No display manager was changed. To use the greeter from the next boot:"
	current=$(basename -- "$(readlink /etc/systemd/system/display-manager.service)")
	[[ -z $current || $current == greetd.service ]] || echo "  sudo systemctl disable $current"
	echo "  sudo systemctl enable greetd.service"
fi
