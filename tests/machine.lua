-- Every field of machine.lua with a real value, so the config that reads them is checked.
return {
	monitors = {
		{ output = "DP-5", mode = "preferred", position = "0x0", scale = "1", vrr = 2, bitdepth = 10 },
		{ output = "HDMI-A-2", mode = "preferred", position = "auto", scale = "1" },
	},
	primary = "DP-5",
	secondary = "HDMI-A-2",
	gpu = "nvidia",
	plugins = true,
	disabled_devices = { "dualsense-wireless-controller-touchpad" },
	screen_shader = os.getenv("HOME") .. "/.config/hypr/shaders/custom.glsl",
	autostart = { "true" },
}
