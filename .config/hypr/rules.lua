-- Show special workspaces at 80% of a 1080p screen.
hl.workspace_rule({ workspace = "s[true]", gaps_out = { top = 102, right = 192, bottom = 102, left = 192 } })

-- A lone tiled window fills the screen: no gap, border or round corners.
local lone = "w[tv1]s[false]"
hl.workspace_rule({ workspace = lone, gaps_out = 0 })
hl.window_rule({
	name = "lone-window",
	match = { float = false, workspace = lone },
	border_size = 0,
	rounding = 0,
})

-- Noctalia animates its own surfaces.
hl.layer_rule({
	name = "noctalia-no-anim",
	match = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$" },
	no_anim = true,
})

-- An animated overlay would end up in the screenshot. "selection" is slurp, which the portal runs.
hl.layer_rule({
	name = "screenshot-tools-no-anim",
	match = { namespace = "^(selection|hyprpicker)$" },
	no_anim = true,
})

hl.window_rule({
	name = "noctalia-settings",
	match = { class = "^(dev\\.noctalia\\.Noctalia)$" },
	float = true,
	size = { "monitor_w * 0.5625", "monitor_h * 0.85" },
})

-- Hyprland floats dialogs at any size they ask for, even off the screen. Smaller ones keep
-- their size. This runs once, when the window opens, so resizing by hand is not limited.
local dialog = {
	size = { "min(window_w, monitor_w * 0.6)", "min(window_h, monitor_h * 0.7)" },
	center = true,
}

-- X11 is left out because its menus are floating windows too.
hl.window_rule({
	name = "dialogs",
	match = { float = true, xwayland = false },
	size = dialog.size,
	center = dialog.center,
})

-- The file picker of every app that uses the portal. It only says that it is a dialog after
-- Hyprland has given it the size of a tile, so it has to float from the start.
hl.window_rule({
	name = "file-picker",
	match = { class = "^xdg-desktop-portal-gtk$" },
	float = true,
	size = dialog.size,
	center = dialog.center,
})

-- Small apps that are nicer floating. Dialogs do not belong here, the rules above have them.
local small_apps = {
	"org\\.pulseaudio\\.pavucontrol",
	"nm-connection-editor",
	"blueman-manager",
	"nwg-look",
	"qt5ct",
	"qt6ct",
	"com\\.sidevesh\\.Luminance",
	"hyprland-share-picker",
}
hl.window_rule({
	name = "small-apps",
	match = { class = "^(" .. table.concat(small_apps, "|") .. ")$" },
	float = true,
})

-- Apps may not maximize themselves over the other windows.
hl.window_rule({
	name = "no-maximize",
	match = { class = ".*" },
	suppress_event = "maximize",
})

hl.window_rule({
	name = "picture-in-picture",
	match = { title = "^Picture.in.[Pp]icture$" },
	float = true,
	pin = true,
	keep_aspect_ratio = true,
	move = { "monitor_w - window_w - 16", "monitor_h - window_h - 16" },
})

-- While 1Password is locked, its Quick Access opens empty behind the system prompt and grows
-- without end. It stops while it is invisible, and it closes by itself when it loses focus.
hl.window_rule({
	name = "1password-quick-access",
	match = { class = "^com\\.onepassword\\.OnePassword$", title = "^Quick Access.*$" },
	opacity = "1 0",
})

hl.window_rule({
	name = "1password-not-shared",
	match = { class = "^(1[Pp]assword|com\\.onepassword\\.OnePassword)$" },
	no_screen_share = true,
})

-- A controller does not count as activity, so games keep the screen from locking themselves.
hl.window_rule({
	name = "cs2-tearing",
	match = { class = "^(cs2)$" },
	immediate = true,
	idle_inhibit = "fullscreen",
})

hl.window_rule({
	name = "steam-games-fullscreen",
	match = { class = "^(steam_app_.*)$" },
	fullscreen = true,
	idle_inhibit = "fullscreen",
})

hl.window_rule({
	name = "libreoffice-no-fullscreen",
	match = { class = "^(libreoffice-writer|soffice|Soffice)$" },
	fullscreen_state = "0 0",
	suppress_event = "fullscreen maximize fullscreenoutput",
})

-- Hyprland 0.57 offers HDR to every fullscreen window and Chromium follows it, so SDR video
-- switched the monitor to HDR. This also blocks real HDR video in these browsers.
hl.window_rule({
	name = "chromium-no-auto-hdr",
	match = { class = "^(vivaldi-stable|chromium|google-chrome|brave-browser|microsoft-edge)$" },
	no_auto_hdr = true,
})
