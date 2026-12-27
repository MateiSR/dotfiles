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
	"pacman -Sp "*)
		if [[ " $* " == *" ${MISSING:-none} "* ]]; then
			echo "error: target not found: $MISSING" >&2
			exit 1
		fi
		;;
	"pacman -Q hyprland") echo "hyprland 0.57.2-5" ;;
	"pacman -Q "*) exit 1 ;;
	curl*)
		grep -oE 'arg\[\]=[^&]+' <<<"$*" | sed 's/arg\[\]=//' | grep -vx "${MISSING:-none}" | sed 's/.*/{"Name":"&"}/'
		;;
	"git clone "*)
		dir=${*: -1}
		mkdir -p "$dir/bin"
		echo "${*: -2:1}" > "$dir/origin"
		ln -s "$0" "$dir/bin/install_plugins"
		ln -s "$0" "$dir/bin/update_plugins"
		;;
	"git -C "*" remote get-url origin") cat "$2/origin" ;;
	makepkg*) ln -s "$0" "$(dirname -- "$0")/paru" ;;
	"hyprpm list")
		if grep -q "^hyprpm enable csgo-vulkan-fix" "$LOG"; then
			printf '  │ Plugin csgo-vulkan-fix\n  └─ enabled: true\n'
		fi
		;;
	"noctalia config validate "*) echo "${NOCTALIA_SAYS:-Config is valid}" ;;
	"noctalia msg "*) exit 1 ;;
	"sudo install "*|"sudo sed "*) "${@//\/etc\//$HOME/fake-etc/}" ;;
esac
