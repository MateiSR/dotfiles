#!/usr/bin/env bash
# Freeze the screen, let the user select a region, then save and/or copy it.
set -euo pipefail

usage() {
	printf 'usage: %s [-save <filepath>] [-copy]\n' "$0" >&2
	exit 2
}

save_to=""
copy=false
(($#)) || usage
while (($#)); do
	case $1 in
	-save)
		(($# >= 2)) || usage
		save_to=$2
		shift
		;;
	-copy) copy=true ;;
	*) usage ;;
	esac
	shift
done

image=$(mktemp)
# wayfreeze runs the command once the screen is frozen, so read returns at that point.
exec {frozen}< <(exec wayfreeze --after-freeze-cmd 'echo')
freeze_pid=$!
trap 'kill "$freeze_pid" 2>/dev/null || true; rm -f -- "$image"' EXIT
read -r -u "$frozen" || printf 'warning: wayfreeze failed, the screen is not frozen\n' >&2

region=$(slurp) || {
	printf 'error: screenshot cancelled\n' >&2
	exit 1
}
grim -g "$region" "$image"
kill "$freeze_pid" 2>/dev/null || true

if [[ -n $save_to ]]; then
	cp -- "$image" "$save_to"
	printf 'Screenshot saved to %s\n' "$save_to"
fi
if $copy; then
	wl-copy --type image/png <"$image"
	printf 'Screenshot copied to clipboard\n'
fi
