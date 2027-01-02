-- Rendered by Noctalia from the wallpaper. It is missing before its first start.
local themed, colors = pcall(require, "noctalia")
if not themed then
	colors = { active_border = "rgb(8E8E93)", inactive_border = "rgb(2A2A2E)", background = "rgb(000000)" }
end

hl.config({
	input = {
		sensitivity = -0.2,
		accel_profile = "flat",
		repeat_delay = 300,
		repeat_rate = 40,
		-- Back to the window used before, not to whichever is next to it.
		focus_on_close = 2,
	},

	general = {
		-- gaps_in counts per window edge, so windows sit 4px apart, same as gaps_out.
		gaps_in = 2,
		gaps_out = 4,
		border_size = 1,
		resize_on_border = true,
		snap = { enabled = true, respect_gaps = true },

		col = {
			active_border = colors.active_border,
			inactive_border = colors.inactive_border,
		},

		layout = "master",
		allow_tearing = true,
	},

	decoration = {
		-- As round as Noctalia's panels, with a curve that eases into the edge as on macOS.
		rounding = 12,
		rounding_power = 3,
		shadow = { enabled = false },
		blur = { enabled = false },
	},

	dwindle = {
		preserve_split = true,
	},

	master = {
		mfact = 0.5,
	},

	binds = {
		-- Super+click without moving the mouse leaves a tiled window in place.
		drag_threshold = 10,
		-- The scratchpad closes when you switch workspace instead of following along.
		hide_special_on_workspace_change = true,
		-- The number of the current workspace goes back to the previous one on this monitor.
		workspace_back_and_forth = 2,
	},

	misc = {
		background_color = colors.background,
		disable_hyprland_logo = true,
		force_default_wallpaper = 0,

		focus_on_activate = true,
		initial_workspace_tracking = false,
		allow_session_lock_restore = true,
	},

	cursor = {
		hide_on_key_press = true,
	},

	ecosystem = {
		no_update_news = true,
		no_donation_nag = true,
	},

	xwayland = {
		force_zero_scaling = true,
	},
})
