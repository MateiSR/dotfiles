#!/usr/bin/env bash
# Search the keybinds of the running Hyprland. The descriptions come from keybindings.lua.
# Volume, media and other labelled keys (XF86...) are left out.
set -euo pipefail

hyprctl binds -j |
	jq -r '
		{
			slash: "/", semicolon: ";", grave: "`", bracketleft: "[", bracketright: "]",
			"mouse:272": "left drag", "mouse:273": "right drag",
			mouse_down: "wheel down", mouse_up: "wheel up"
		} as $names
		| def held(bit; name): select(.modmask / bit % 2 >= 1) | name;
		.[] | select(.key | startswith("XF86") | not)
		| [held(64; "Super"), held(4; "Ctrl"), held(8; "Alt"), held(1; "Shift"), $names[.key] // .key] as $keys
		| "\(.description)  ·  \($keys | join(" + "))"
	' |
	vicinae dmenu --placeholder Keybinds --no-section --no-footer >/dev/null
