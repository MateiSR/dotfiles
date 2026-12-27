#!/usr/bin/env bash
# Save and copy a screenshot. With --upload, send it to Zipline and copy the URL instead.
set -euo pipefail

# Started from a keybind, so stderr alone would go unseen.
fail() {
	printf 'error: %s\n' "$1" >&2
	notify-send --urgency=critical Screenshot "$1"
	exit 1
}

case ${1:-} in
"" | --upload) ;;
*)
	printf 'usage: %s [--upload]\n' "$0" >&2
	exit 2
	;;
esac

config="$HOME/.config/dotfiles/scripts/gs_zipline_conf.sh"
[[ -f $config ]] || fail "$config is missing. Run bootstrap.sh."
# shellcheck source=/dev/null
source "$config"

mkdir -p "$(dirname "$FILE")"
"$SCREENSHOT_SCRIPT" -save "$FILE" -copy

[[ ${1:-} == --upload ]] || exit 0
[[ -n $KEY && -n $DOMAIN ]] || fail "Not uploaded: set KEY and DOMAIN in $config"

# The header comes from a file descriptor to keep the key out of the process list.
url=$(
	curl --fail --silent --show-error \
		--header @<(printf 'authorization: %s\n' "$KEY") \
		--form "file=@$FILE" "https://$DOMAIN/api/upload" |
		jq -er '.files[0].url | strings | select(. != "")'
) || fail "Upload to $DOMAIN failed. The screenshot is in $FILE"

printf '%s' "$url" | wl-copy
printf 'URL copied to clipboard: %s\n' "$url"
