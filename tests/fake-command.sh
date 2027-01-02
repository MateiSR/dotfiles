#!/usr/bin/env bash
# Stands in for the commands install.sh would change the system with. It logs
# every call to $LOG and imitates only what install.sh looks at afterwards.
set -euo pipefail

name=$(basename -- "$0")
echo "$name $*" >> "$LOG"

case "$name $*" in
	"pacman-conf --repo-list")
		printf '%s\n' "${REPOS:-core extra multilib}" | tr ' ' '\n'
		;;
	"pacman -Sp -dd "*)
		if [[ " $* " == *" ${MISSING:-none} "* ]]; then
			echo "error: target not found: $MISSING" >&2
			exit 1
		fi
		;;
	# What the real one says on a system with pending upgrades.
	"pacman -Sp "*)
		echo "error: failed to prepare transaction (could not satisfy dependencies)" >&2
		exit 1
		;;
	"pacman -Q hyprland") echo "hyprland 0.57.2-5" ;;
	"pacman -Q "*) exit 1 ;;
	curl*)
		grep -oE 'arg\[\]=[^&]+' <<<"$*" | sed 's/arg\[\]=//' | grep -vx "${MISSING:-none}" | sed 's/.*/{"Name":"&"}/'
		;;
	"git clone "*)
		dir=${*: -1}
		mkdir -p "$dir/stereo"
		echo "${*: -2:1}" > "$dir/origin"
		;;
	"git -C "*" remote get-url origin") cat "$2/origin" ;;
	makepkg*) ln -s "$0" "$(dirname -- "$0")/paru" ;;
	"rustup default") [[ -e $HOME/.rustup ]] ;;
	"rustup default stable") mkdir "$HOME/.rustup" ;;
	"noctalia config validate "*) echo "${NOCTALIA_SAYS:-Config is valid}" ;;
	"noctalia msg "*) exit 1 ;;
	"magick "*) file=${*: -1}; touch "${file#PNG32:}" ;;
	"fc-query "*) echo "14 Bold" ;;
	"sudo install "*|"sudo sed "*|"sudo cp "*|"sudo rm "*)
		set -- "${@//\/etc\//$HOME/fake-etc/}"
		set -- "${@//\/boot\//$HOME/fake-boot/}"
		"${@//\/var\/lib\//$HOME/fake-lib/}"
		;;
esac
