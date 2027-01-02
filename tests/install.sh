# shellcheck shell=bash
# Runs the real install.sh with fake system commands. Sourced by run.sh.

FAKED=(Hyprland curl fc-query flatpak git grub-mkfont hyprctl hyprpm magick makepkg noctalia noctalia-greeter noctalia-greeter-apply-appearance pacman pacman-conf rustup sudo systemctl)

fake_system() {
	local name bin
	new_home
	bin=$HOME.bin
	mkdir "$bin"
	for name in "${FAKED[@]}"; do
		ln -s "$REPO/tests/fake-command.sh" "$bin/$name"
	done
	export PATH=$bin:$PATH LOG=$bin/log
	# Hides an installed paru until the fake makepkg has "built" one, so that the
	# real one never runs.
	# shellcheck disable=SC2329 # install.sh calls it
	command() {
		[[ $* != "-v paru" || -e ${LOG%/*}/paru ]] && builtin command "$@"
	}
	export -f command
	: > "$LOG"
	mkdir -p "$HOME/fake-etc/greetd" "$HOME/fake-etc/pam.d" "$HOME/fake-lib/noctalia-greeter" "$HOME/fake-boot/grub"
	echo stock > "$HOME/fake-boot/grub/grub.cfg"
	echo stock > "$HOME/fake-etc/greetd/config.toml"
	echo stock > "$HOME/fake-lib/noctalia-greeter/greeter.toml"
	echo "auth include system-local-login" > "$HOME/fake-etc/pam.d/greetd"
}

packages() {
	(cd Paclists/Hyprland && sort -u "${@/%/_paclist.txt}" | paste -sd ' ')
}

DEFAULT_LISTS=(Apps Coding Fonts Hyprland MMedia Net Print)

# installs "OPTIONS" EXTRA_LISTS..., with $ADDED after the packages of the lists.
installs() {
	local options=$1
	shift
	# shellcheck disable=SC2086 # options are separate words
	./install.sh $options
	grep -Fx "sudo pacman -Syu --needed $(packages "${DEFAULT_LISTS[@]}" "$@")${ADDED:-}" "$LOG"
	grep -Fx "paru -S --needed paru $(packages AUR)" "$LOG"
	: > "$LOG"
}

install_uses_the_lists_of_each_option() {
	fake_system
	installs ""
	installs "--gpu amd" Drivers_common Drivers_amd
	installs "--gpu intel" Drivers_common Drivers_intel
	installs "--with-xorg" Xorg
	installs "--with-archiso" ArchISO
	installs "--with-greeter" Greeter
	installs "--with-grub-theme" Grub
	installs "--gpu amd --with-xorg --with-greeter" Drivers_common Drivers_amd Xorg Greeter
}

install_adds_the_nvidia_module_unless_one_is_prebuilt() {
	local module
	fake_system
	# A system with two kernels, the headers of one, and the module in $MODULE.
	# shellcheck disable=SC2329 # install.sh calls it
	pacman() {
		case $* in
			"-Qq NVIDIA-MODULE") [[ -n $MODULE ]] && echo "$MODULE" ;;
			"-Qqo /usr/lib/modules/"*) printf '%s\n' linux linux-cachyos ;;
			"-T linux-headers linux-cachyos-headers") echo linux-cachyos-headers; return 127 ;;
			*) command pacman "$@" ;;
		esac
	}
	export -f pacman
	for module in "" nvidia-open-dkms; do
		MODULE=$module ADDED=" nvidia-open-dkms linux-cachyos-headers" installs "--gpu nvidia" Drivers_common Drivers_nvidia
	done
	MODULE=linux-cachyos-nvidia-open installs "--gpu nvidia" Drivers_common Drivers_nvidia
}

install_full_run() {
	fake_system
	./install.sh
	grep "^makepkg " "$LOG"
	[[ -L $HOME/.config/hypr/hyprland.lua ]]
	grep -E "^git clone .*--branch release/0.57.x .*/split-monitor-workspaces$" "$LOG"
	grep -E "^git clone .*/modern-minimal-ui-sounds$" "$LOG"
	[[ $(readlink "$HOME/.local/share/sounds/modern-minimal-ui-sounds/stereo/screen-capture.oga") == camera-shutter.ogg ]]
	cmp system/1password/custom_allowed_browsers "$HOME/fake-etc/1password/custom_allowed_browsers"
	grep "^noctalia config validate" "$LOG"
	grep "^Hyprland --verify-config" "$LOG"
	./install.sh
	# Once, and before the makepkg that needs it.
	[[ $(grep -Eo "^(rustup default stable|makepkg)" "$LOG" | paste -sd ,) == "rustup default stable,makepkg" ]]
}

install_dry_run_changes_nothing() {
	fake_system
	snapshot > "$TMP/before"
	./install.sh --dry-run --gpu nvidia --with-xorg --with-archiso --with-greeter --with-grub-theme
	diff "$TMP/before" <(snapshot)
	absent -v '^(pacman-conf --repo-list|pacman -Sp |pacman -[QT]|curl |rustup default$)' "$LOG"
}

install_reports_all_problems_before_any_change() {
	local output
	fake_system
	mkdir -p "$HOME/.config/hypr/hyprland.lua"
	snapshot > "$TMP/before"
	if output=$(REPOS="core extra" MISSING=vicinae-bin ./install.sh 2>&1); then false; fi
	grep "enable \[multilib\]" <<<"$output"
	grep "not in the AUR: vicinae-bin" <<<"$output"
	grep "hyprland.lua" <<<"$output"
	if output=$(MISSING=noctalia ./install.sh 2>&1); then false; fi
	grep "target not found: noctalia" <<<"$output"
	diff "$TMP/before" <(snapshot)
	absent -v '^(pacman-conf --repo-list|pacman -Sp |curl )' "$LOG"
}

install_rejects_bad_config() {
	fake_system
	if NOCTALIA_SAYS="WARN unknown setting" ./install.sh; then false; fi
}

install_warns_about_a_session_without_lock() {
	fake_system
	HYPRLAND_INSTANCE_SIGNATURE=old ./install.sh | tail -n 5 | grep "cannot lock"
}

install_greeter_twice() {
	local etc lib
	fake_system
	etc=$HOME/fake-etc
	lib=$HOME/fake-lib/noctalia-greeter
	./install.sh --with-greeter
	./install.sh --with-greeter
	cmp system/greetd/config.toml "$etc/greetd/config.toml"
	[[ $(cat "$etc"/greetd/config.toml.*) == stock ]]
	cmp system/greetd/greeter.toml "$lib/greeter.toml"
	[[ $(cat "$lib"/greeter.toml.*) == stock ]]
	[[ $(grep -c pam_gnome_keyring "$etc/pam.d/greetd") == 2 ]]
	[[ $(head -n 1 "$etc/pam.d/greetd") == "auth include system-local-login" ]]
	grep "^sudo noctalia-greeter-apply-appearance --setup-system" "$LOG"
	grep "^sudo noctalia-greeter passwordless-sync enable $(id -un)$" "$LOG"
	absent systemctl "$LOG"
}

install_grub_theme_twice() {
	local boot
	fake_system
	boot=$HOME/fake-boot/grub
	./install.sh --with-grub-theme
	touch "$boot/themes/dotfiles/stale.png"
	echo generated > "$boot/grub.cfg"
	./install.sh --with-grub-theme
	[[ -f $boot/themes/dotfiles/theme.txt && ! -e $boot/themes/dotfiles/stale.png ]]
	[[ $(< "$boot/grub.cfg.orig") == stock ]]
	cmp system/grub/dotfiles.cfg "$HOME/fake-etc/default/grub.d/dotfiles.cfg"
	[[ $(grep -cFx "sudo grub-mkconfig -o /boot/grub/grub.cfg" "$LOG") == 2 ]]
	absent grub-install "$LOG"
}

if ((EUID == 0)); then
	skip "install.sh" "it does not run as root"
else
	check "install uses the lists of each option" "stow diff" install_uses_the_lists_of_each_option
	check "install adds the NVIDIA module unless one is prebuilt" "stow diff" install_adds_the_nvidia_module_unless_one_is_prebuilt
	check "install runs to the end, twice" "stow diff" install_full_run
	check "install --dry-run changes nothing" "stow diff" install_dry_run_changes_nothing
	check "install reports all problems before any change" "stow diff" install_reports_all_problems_before_any_change
	check "install fails on a Noctalia config warning" "stow diff" install_rejects_bad_config
	check "install warns about a session that cannot lock" "stow diff jq" install_warns_about_a_session_without_lock
	check "install --with-greeter is repeatable and enables nothing" "stow diff" install_greeter_twice
	check "install --with-grub-theme is repeatable" "stow diff" install_grub_theme_twice
fi
