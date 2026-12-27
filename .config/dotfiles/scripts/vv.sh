#!/usr/bin/env bash
# Open the "dev" zellij session, creating it first if needed. -r recreates it, -k kills it.
set -euo pipefail

session=dev

case ${1:-} in
-r | -k) zellij delete-session --force "$session" >/dev/null 2>&1 || true ;;
# Leaves a running session alone, but clears what zellij saved of an ended one.
"") zellij delete-session "$session" >/dev/null 2>&1 || true ;;
*)
	printf 'usage: %s [-r|-k]\n' "$0" >&2
	exit 2
	;;
esac

if [[ ${1:-} == -k ]]; then
	exit
elif [[ -n ${ZELLIJ:-} ]]; then
	exec zellij action switch-session "$session" --layout "$session"
else
	exec zellij attach --create "$session" options --default-layout "$session"
fi
