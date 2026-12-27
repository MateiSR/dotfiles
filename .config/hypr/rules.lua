-- Show special workspaces at 80% of a 1080p screen.
hl.workspace_rule({ workspace = "s[true]", gaps_out = { top = 102, right = 192, bottom = 102, left = 192 } })

-- Noctalia animates its own surfaces.
hl.layer_rule({
	name = "noctalia-no-anim",
	match = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$" },
	no_anim = true,
})

-- An animated overlay would end up in the screenshot. "selection" is slurp.
hl.layer_rule({
	name = "screenshot-tools-no-anim",
	match = { namespace = "^(wayfreeze|selection|hyprpicker)$" },
	no_anim = true,
})

hl.window_rule({
	name = "noctalia-settings",
	match = { class = "^(dev\\.noctalia\\.Noctalia)$" },
	float = true,
	size = { "monitor_w * 0.5625", "monitor_h * 0.85" },
})

local dialogs = {
	"org\\.pulseaudio\\.pavucontrol",
	"nm-connection-editor",
	"blueman-manager",
	"nwg-look",
	"qt5ct",
	"qt6ct",
	"com\\.sidevesh\\.Luminance",
	"xdg-desktop-portal-gtk", -- file picker
	"hyprland-share-picker",
}
hl.window_rule({
	name = "dialogs",
	match = { class = "^(" .. table.concat(dialogs, "|") .. ")$" },
	float = true,
	center = true,
})

hl.window_rule({
	name = "picture-in-picture",
	match = { title = "^Picture.in.[Pp]icture$" },
	float = true,
	pin = true,
	keep_aspect_ratio = true,
})

hl.window_rule({
	name = "cs2-tearing",
	match = { class = "^(cs2)$" },
	immediate = true,
})

hl.window_rule({
	name = "steam-games-fullscreen",
	match = { class = "^(steam_app_.*)$" },
	fullscreen = true,
})

hl.window_rule({
	name = "libreoffice-no-fullscreen",
	match = { class = "^(libreoffice-writer|soffice|Soffice)$" },
	fullscreen_state = "0 0",
	suppress_event = "fullscreen maximize fullscreenoutput",
})
