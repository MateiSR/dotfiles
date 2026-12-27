#!/usr/bin/env bash
# Upload the screenshot that Noctalia pipes in to Zipline and copy its URL.
set -euo pipefail

# Started from a keybind, so stderr alone would go unseen.
fail() {
	printf 'error: %s\n' "$1" >&2
	notify-send --urgency=critical "Screenshot not uploaded" "$1"
	exit 1
}

config="$HOME/.config/dotfiles/scripts/gs_zipline_conf.sh"
[[ -f $config ]] || fail "$config is missing. Run bootstrap.sh."
# shellcheck source=/dev/null
source "$config"
[[ -n $KEY && -n $DOMAIN ]] || fail "Set KEY and DOMAIN in $config"

# The header comes from a file descriptor to keep the key out of the process list.
name=$(basename -- "$NOCTALIA_SCREENSHOT_PATH")
url=$(
	curl --fail --silent --show-error \
		--header @<(printf 'authorization: %s\n' "$KEY") \
		--form "file=@-;filename=$name;type=image/png" "https://$DOMAIN/api/upload" |
		jq -er '.files[0].url | strings | select(. != "")'
) || fail "The upload to $DOMAIN failed."

printf '%s' "$url" | wl-copy
notify-send "URL copied" "$url"
