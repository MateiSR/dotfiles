local vars = require("vars")
local machine = require("machine")
local mod = vars.mod
local current_layout = "master"

hl.bind(mod .. " + Q", hl.dsp.exec_cmd(vars.terminal))
hl.bind(mod .. " + C", hl.dsp.window.close())
hl.bind(mod .. " + M", hl.dsp.exit())
hl.bind(mod .. " + E", hl.dsp.exec_cmd(vars.file_manager))
hl.bind(mod .. " + P", hl.dsp.window.pseudo())

hl.bind(mod .. " + R", hl.dsp.exec_cmd("vicinae toggle"))
hl.bind(mod .. " + X", hl.dsp.exec_cmd("ironbar bar main toggle-visible"))
hl.bind("CTRL + ALT + DELETE", hl.dsp.exec_cmd("wlogout"))
hl.bind(mod .. " + SEMICOLON", hl.dsp.exec_cmd("vicinae vicinae://extensions/vicinae/vicinae/search-emojis"))

hl.bind(mod .. " + W", hl.dsp.exec_cmd("waypaper"))
hl.bind(mod .. " + Z", hl.dsp.exec_cmd(vars.browser))

hl.bind(mod .. " + H", hl.dsp.focus({ direction = "l" }))
hl.bind(mod .. " + J", function()
	hl.dispatch(current_layout == "master" and hl.dsp.layout("cyclenext") or hl.dsp.window.cycle_next())
end)
hl.bind(mod .. " + K", function()
	hl.dispatch(current_layout == "master" and hl.dsp.layout("cycleprev") or hl.dsp.window.cycle_next({ prev = true }))
end)
hl.bind(mod .. " + L", hl.dsp.focus({ direction = "r" }))
hl.bind(mod .. " + O", function()
	if current_layout == "dwindle" then
		hl.dispatch(hl.dsp.layout("togglesplit"))
	end
end)

hl.bind(mod .. " + SHIFT + H", hl.dsp.window.resize({ x = -100, y = 0, relative = true }))
hl.bind(mod .. " + SHIFT + J", hl.dsp.window.resize({ x = 0, y = 100, relative = true }))
hl.bind(mod .. " + SHIFT + K", hl.dsp.window.resize({ x = 0, y = -100, relative = true }))
hl.bind(mod .. " + SHIFT + L", hl.dsp.window.resize({ x = 100, y = 0, relative = true }))

hl.bind(mod .. " + V", function()
	local monitor = hl.get_active_monitor()
	if not monitor then
		return
	end

	-- width/height are pre-rotation; swap for portrait (odd transform)
	local w, h = monitor.width, monitor.height
	if monitor.transform % 2 == 1 then
		w, h = h, w
	end

	hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
	hl.dispatch(hl.dsp.window.resize({
		x = math.floor(w * 0.7),
		y = math.floor(h * 0.7),
		relative = false,
	}))
	hl.dispatch(hl.dsp.window.center())
end)

hl.bind(mod .. " + Space", function()
	current_layout = current_layout == "master" and "dwindle" or "master"
	hl.config({ general = { layout = current_layout } })
	local label = current_layout:sub(1, 1):upper() .. current_layout:sub(2)
	hl.dispatch(hl.dsp.exec_cmd("swayosd-client --custom-message '" .. label .. " Layout'"))
end)

local split = machine.plugins and _G.split_monitor_workspaces
-- Hyprland raises a runtime error when nothing lies that way, so gate on it
local function move_to_monitor(dir)
	return function()
		local active = hl.get_active_monitor()
		if not active then
			return
		end
		for _, monitor in ipairs(hl.get_monitors()) do
			if dir == "l" and monitor.x < active.x or dir == "r" and monitor.x > active.x then
				hl.dispatch(hl.dsp.window.move({ monitor = dir }))
				return
			end
		end
	end
end

hl.bind(mod .. " + CTRL + H", move_to_monitor("l"))
hl.bind(mod .. " + CTRL + L", move_to_monitor("r"))

for i = 1, 5 do
	local workspace = tostring(i)
	hl.bind(mod .. " + " .. workspace, split and split.workspace(workspace) or hl.dsp.focus({ workspace = workspace }))
	hl.bind(
		mod .. " + SHIFT + " .. workspace,
		split and split.move_to_workspace_silent(workspace) or hl.dsp.window.move({ workspace = workspace })
	)
end

if split then
	hl.bind(mod .. " + mouse_down", split.cycle_workspaces("next"))
	hl.bind(mod .. " + mouse_up", split.cycle_workspaces("prev"))
else
	hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
	hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
end

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind(mod .. " + SHIFT + ALT + bracketleft", hl.dsp.workspace.move({ monitor = "l" }))
hl.bind(mod .. " + SHIFT + ALT + bracketright", hl.dsp.workspace.move({ monitor = "r" }))

hl.bind("SUPER + SHIFT + C", hl.dsp.exec_cmd("hyprpicker -a"))

hl.bind("Print", hl.dsp.exec_cmd(vars.screenshot_script))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(vars.screenshot_script .. " --upload"))

hl.bind(mod .. " + GRAVE", hl.dsp.window.fullscreen(2))

hl.bind("ALT + F4", hl.dsp.window.close())

hl.bind("SUPER + A", hl.dsp.workspace.toggle_special("magic"))
hl.bind("SUPER + SHIFT + A", hl.dsp.window.move({ workspace = "special:magic" }))

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("swayosd-client --brightness raise"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness lower"))
hl.bind("XF86Calculator", hl.dsp.exec_cmd("qalculate-gtk"))
hl.bind("XF86ScreenSaver", hl.dsp.exec_cmd("hyprlock"))

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("swayosd-client --output-volume raise"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("swayosd-client --output-volume lower"))
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"))
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"))

hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))

-- hl.bind("Caps_Lock", hl.dsp.exec_cmd("swayosd-client --caps-lock"), { release = true })
-- hl.bind("Caps_Lock", hl.dsp.exec_cmd("swayosd-client --caps-lock"), { release = true, non_consuming = true })

hl.define_submap("passthru", function()
	hl.bind("SUPER + Escape", hl.dsp.submap("reset"))
end)

hl.bind("SUPER + F12", hl.dsp.submap("passthru"))
