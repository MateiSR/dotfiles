#!/usr/bin/env bash
# Open the "dev" tmux session, creating it first if needed. -r recreates it, -k kills it.
set -euo pipefail

session="dev"
# "=" matches the exact name; a plain target would also match "development".
target="=$session"

case ${1:-} in
-r) tmux kill-session -t "$target" 2>/dev/null || true ;;
-k)
	tmux kill-session -t "$target" 2>/dev/null || true
	exit
	;;
"") ;;
*)
	printf 'usage: %s [-r|-k]\n' "$0" >&2
	exit 2
	;;
esac

if ! tmux has-session -t "$target" 2>/dev/null; then
	tmux new-session -d -s "$session" -n editor
	tmux send-keys -t "$target:editor" nvim Enter
	tmux new-window -d -t "$target:" -n console
	tmux new-window -d -t "$target:" -n top
	tmux send-keys -t "$target:top" btop Enter
fi

if [[ -n ${TMUX:-} ]]; then
	exec tmux switch-client -t "$target"
fi
exec tmux attach-session -t "$target"
