hl.config({
	input = {
		sensitivity = -0.2,
		accel_profile = "flat",
	},

	general = {
		-- gaps_in counts per window edge, so windows sit 8px apart, same as gaps_out.
		gaps_in = 4,
		gaps_out = 8,
		border_size = 1,
		resize_on_border = true,

		col = {
			active_border = "rgb(5A5A5F)",
			inactive_border = "rgb(1C1C1F)",
		},

		layout = "master",
		allow_tearing = true,
	},

	decoration = {
		rounding = 8,
		shadow = { enabled = false },
		blur = { enabled = false },
	},

	dwindle = {
		preserve_split = true,
	},

	master = {
		mfact = 0.5,
	},

	misc = {
		background_color = "rgb(000000)",
		disable_hyprland_logo = true,
		force_default_wallpaper = 0,

		focus_on_activate = true,
		initial_workspace_tracking = false,
		allow_session_lock_restore = true,
	},

	xwayland = {
		force_zero_scaling = true,
	},
})
