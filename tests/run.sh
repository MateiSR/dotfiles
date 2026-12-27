#!/usr/bin/env bash
# Runs every check the installed tools allow and says which ones it skipped.
set -uo pipefail

REPO=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
export REPO
cd "$REPO" || exit

# Nothing may touch the real home directory or a running session.
TMP=$(mktemp -d)
trap 'rm -rf -- "$TMP"' EXIT
export HOME=$TMP/home XDG_RUNTIME_DIR=$TMP/runtime
mkdir -m 700 "$HOME" "$XDG_RUNTIME_DIR"
unset HYPRLAND_INSTANCE_SIGNATURE WAYLAND_DISPLAY DISPLAY
unset XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_CACHE_HOME
# Inside a session, zellij acts on that session instead of checking its config.
unset "${!ZELLIJ@}"

passed=0 failed=0 skipped=0

# check NAME "REQUIRED TOOLS" COMMAND...
# The command runs in a subshell and fails at the first command that fails.
check() {
	local name=$1 tools=$2 tool output
	shift 2
	for tool in $tools; do
		if ! command -v "$tool" >/dev/null; then
			skip "$name" "$tool is not installed"
			return
		fi
	done
	output=$(
		exec 2>&1
		set -eE
		trap 'echo "failed: $BASH_COMMAND (${BASH_SOURCE[0]##*/}:$LINENO)"' ERR
		"$@"
	)
	# shellcheck disable=SC2181 # testing the assignment directly would disable set -e inside it
	if (($? == 0)); then
		echo "ok    $name"
		passed=$((passed + 1))
	else
		echo "FAIL  $name"
		tail -n 20 <<<"$output" | sed 's/^/      /'
		failed=$((failed + 1))
	fi
}

# absent GREP_ARGUMENTS: fails and prints the lines if anything matches.
absent() {
	if grep -E "$@"; then return 1; fi
}

skip() {
	echo "skip  $1: $2"
	skipped=$((skipped + 1))
}

source tests/static.sh
source tests/bootstrap.sh
source tests/install.sh

echo
echo "$passed passed, $failed failed, $skipped skipped"
((failed == 0))
