local machine = require("machine")
local split = require("plugins").split

local mod = "SUPER"
local screenshot = "~/.config/dotfiles/scripts/gs_zipline.sh"

local function is_master()
	return hl.get_config("general.layout") == "master"
end

hl.bind(mod .. " + Q", hl.dsp.exec_cmd("kitty"))
hl.bind(mod .. " + E", hl.dsp.exec_cmd("nautilus"))
hl.bind(mod .. " + Z", hl.dsp.exec_cmd("zen-browser"))
hl.bind(mod .. " + R", hl.dsp.exec_cmd("vicinae toggle"))
hl.bind(mod .. " + SEMICOLON", hl.dsp.exec_cmd("vicinae vicinae://launch/core/search-emojis"))
hl.bind(mod .. " + SHIFT + C", hl.dsp.exec_cmd("hyprpicker -a"))
hl.bind("XF86Calculator", hl.dsp.exec_cmd("qalculate-gtk"))
hl.bind("Print", hl.dsp.exec_cmd(screenshot))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(screenshot .. " --upload"))

-- Pin the bar above the windows, or let it hide again. Saved settings, because the temporary
-- bar-reserve-toggle ends up inverted once Noctalia recreates the bar.
hl.bind(
	mod .. " + X",
	hl.dsp.exec_cmd([[
		pinned=$(noctalia msg config-get bar.default.reserve_space)
		if [ "$pinned" = true ]; then pin=false hide=true; else pin=true hide=false; fi
		noctalia msg config-set bar.default "{ reserve_space = $pin, smart_auto_hide = $hide }"
	]])
)
hl.bind(mod .. " + W", hl.dsp.exec_cmd("noctalia msg panel-toggle wallpaper"))
hl.bind("CTRL + ALT + DELETE", hl.dsp.exec_cmd("noctalia msg panel-toggle session"))
hl.bind("XF86ScreenSaver", hl.dsp.exec_cmd("noctalia msg session lock"))
hl.bind(mod .. " + M", hl.dsp.exit())

local when_locked = { locked = true }
local held_when_locked = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("noctalia msg volume-up"), held_when_locked)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("noctalia msg volume-down"), held_when_locked)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("noctalia msg volume-mute"), when_locked)
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("noctalia msg mic-mute"), when_locked)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("noctalia msg brightness-up"), held_when_locked)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("noctalia msg brightness-down"), held_when_locked)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), when_locked)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), when_locked)
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), when_locked)

hl.bind(mod .. " + C", hl.dsp.window.close())
hl.bind("ALT + F4", hl.dsp.window.close())
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + GRAVE", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

-- Float at 70% of the screen, centered; press again to tile.
hl.bind(mod .. " + V", function()
	local window = hl.get_active_window()
	if not window then
		return
	end

	hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
	if not window.floating then
		return
	end

	-- width and height are physical pixels before rotation.
	local monitor = window.monitor
	local width, height = monitor.width / monitor.scale, monitor.height / monitor.scale
	if monitor.transform % 2 == 1 then
		width, height = height, width
	end
	hl.dispatch(hl.dsp.window.resize({ x = math.floor(width * 0.7), y = math.floor(height * 0.7) }))
	hl.dispatch(hl.dsp.window.center())
end)

hl.bind(mod .. " + H", hl.dsp.focus({ direction = "l" }))
hl.bind(mod .. " + L", hl.dsp.focus({ direction = "r" }))
hl.bind(mod .. " + J", function()
	hl.dispatch(is_master() and hl.dsp.layout("cyclenext") or hl.dsp.window.cycle_next())
end)
hl.bind(mod .. " + K", function()
	hl.dispatch(is_master() and hl.dsp.layout("cycleprev") or hl.dsp.window.cycle_next({ next = false }))
end)

hl.bind(mod .. " + SHIFT + H", hl.dsp.window.resize({ x = -100, y = 0, relative = true }))
hl.bind(mod .. " + SHIFT + J", hl.dsp.window.resize({ x = 0, y = 100, relative = true }))
hl.bind(mod .. " + SHIFT + K", hl.dsp.window.resize({ x = 0, y = -100, relative = true }))
hl.bind(mod .. " + SHIFT + L", hl.dsp.window.resize({ x = 100, y = 0, relative = true }))
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind(mod .. " + Space", function()
	local layout, label = "master", "Master"
	if is_master() then
		layout, label = "dwindle", "Dwindle"
	end
	hl.config({ general = { layout = layout } })
	hl.exec_cmd("noctalia msg osd-show layout-grid " .. label .. " Layout")
end)
hl.bind(mod .. " + O", function()
	if not is_master() then
		hl.dispatch(hl.dsp.layout("togglesplit"))
	end
end)

for i = 1, 5 do
	local workspace = tostring(i)
	hl.bind(mod .. " + " .. workspace, split and split.workspace(workspace) or hl.dsp.focus({ workspace = workspace }))
	hl.bind(
		mod .. " + SHIFT + " .. workspace,
		split and split.move_to_workspace_silent(workspace) or hl.dsp.window.move({ workspace = workspace })
	)
end
hl.bind(mod .. " + mouse_down", split and split.cycle_workspaces("next") or hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", split and split.cycle_workspaces("prev") or hl.dsp.focus({ workspace = "e-1" }))

hl.bind(mod .. " + A", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + A", hl.dsp.window.move({ workspace = "special:magic" }))

-- Moving to a monitor that does not exist pops up an error.
local function move_to_monitor(direction)
	return function()
		if hl.get_monitor(direction) then
			hl.dispatch(hl.dsp.window.move({ monitor = direction }))
		end
	end
end
hl.bind(mod .. " + CTRL + H", move_to_monitor("l"))
hl.bind(mod .. " + CTRL + L", move_to_monitor("r"))
hl.bind(mod .. " + SHIFT + ALT + bracketleft", hl.dsp.workspace.move({ monitor = "l" }))
hl.bind(mod .. " + SHIFT + ALT + bracketright", hl.dsp.workspace.move({ monitor = "r" }))

if machine.primary and machine.secondary then
	hl.bind("ALT + TAB", function()
		local on_primary = hl.get_active_monitor().name == machine.primary
		hl.dispatch(hl.dsp.focus({ monitor = on_primary and machine.secondary or machine.primary }))
	end)
end

hl.bind(mod .. " + F12", hl.dsp.submap("passthru"))
hl.define_submap("passthru", function()
	hl.bind(mod .. " + Escape", hl.dsp.submap("reset"))
end)
