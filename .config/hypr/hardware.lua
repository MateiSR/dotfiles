local machine = require("machine")

for _, monitor in ipairs(machine.monitors or {}) do
	hl.monitor(monitor)
end

for _, name in ipairs(machine.disabled_devices or {}) do
	hl.device({ name = name, enabled = false })
end

if machine.screen_shader then
	hl.config({ decoration = { screen_shader = machine.screen_shader } })
end

-- hypridle calls this. The picture gets darker, not the backlight: most monitors have none
-- to control, and a fixed level would light up a panel that is already darker.
function idle_dim(on)
	local shader = on and os.getenv("HOME") .. "/.config/hypr/shaders/dim.glsl" or machine.screen_shader or ""
	hl.config({ decoration = { screen_shader = shader } })
end

if machine.gpu == "nvidia" then
	hl.env("LIBVA_DRIVER_NAME", "nvidia")
	hl.env("GBM_BACKEND", "nvidia-drm")
	hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
	hl.env("NVD_BACKEND", "direct")

	hl.config({ cursor = { no_hardware_cursors = true } })
end
