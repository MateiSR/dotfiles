local machine = require("machine")
local split = require("plugins").split

local mod = "SUPER"
local scripts = "~/.config/dotfiles/scripts/"

-- The descriptions are what Super+/ lists. An action is a dispatcher, a function or a shell command.
local function bind(keys, description, action, options)
	local described = { description = description }
	for name, value in pairs(options or {}) do
		described[name] = value
	end
	hl.bind(keys, type(action) == "string" and hl.dsp.exec_cmd(action) or action, described)
end

local function is_master()
	return hl.get_config("general.layout") == "master"
end

bind(mod .. " + slash", "Search these keybinds", scripts .. "keybinds.sh")
bind(mod .. " + Q", "Terminal", "kitty")
bind(mod .. " + E", "Files", "nautilus")
bind(mod .. " + Z", "Browser", "zen-browser")
bind(mod .. " + R", "Launcher", "vicinae toggle")
bind(mod .. " + semicolon", "Emoji picker", "vicinae vicinae://launch/core/search-emojis")
bind(mod .. " + SHIFT + V", "Clipboard history", "vicinae vicinae://launch/clipboard/history")
bind(mod .. " + SHIFT + Space", "Search 1Password", "1password --quick-access")
bind(mod .. " + SHIFT + C", "Pick a color", "hyprpicker -a")
bind("XF86Calculator", "Calculator", "qalculate-gtk")

bind("Print", "Screenshot a region", "noctalia msg screenshot-region")
bind("ALT + Print", "Screenshot the window", "noctalia msg screenshot-window")
bind("CTRL + Print", "Screenshot the monitor", "noctalia msg screenshot-fullscreen")
bind(
	"SHIFT + Print",
	"Screenshot a region and upload it",
	"noctalia msg screenshot-region --pipe-to-command --pipe-command " .. scripts .. "upload.sh"
)
bind(mod .. " + Print", "Screenshot a region and draw on it", "noctalia msg screenshot-region --annotate")
bind(
	mod .. " + CTRL + Print",
	"Copy the text in a region",
	"noctalia msg screenshot-region --no-save-to-file --no-copy-to-clipboard --pipe-to-command --pipe-command "
		.. scripts
		.. "ocr.sh"
)
bind(mod .. " + SHIFT + Print", "Start or stop recording the screen", scripts .. "record.sh")

-- Saved settings, because the temporary bar-reserve-toggle ends up inverted once Noctalia
-- recreates the bar.
bind(
	mod .. " + X",
	"Pin the bar of this monitor or let it hide",
	[[
		bar=bar.default.monitor.$(hyprctl monitors -j | jq -r '.[] | select(.focused).name')
		if [ "$(noctalia msg config-get $bar.auto_hide)" = false ]; then hide=true; else hide=false; fi
		noctalia msg config-set $bar "{ auto_hide = $hide, smart_auto_hide = false, reserve_space = true }"
	]]
)
bind(mod .. " + W", "Change wallpaper", "noctalia msg panel-toggle wallpaper")
bind(mod .. " + I", "Keep the screen awake", "noctalia msg caffeine-toggle")
bind("CTRL + ALT + Delete", "Lock, log out, power off", "noctalia msg panel-toggle session")
bind("XF86ScreenSaver", "Lock", "noctalia msg session lock")
bind(mod .. " + M", "Quit Hyprland", hl.dsp.exit())

local when_locked = { locked = true }
local held_when_locked = { locked = true, repeating = true }
bind("XF86AudioRaiseVolume", "Volume up", "noctalia msg volume-up", held_when_locked)
bind("XF86AudioLowerVolume", "Volume down", "noctalia msg volume-down", held_when_locked)
bind("XF86AudioMute", "Mute", "noctalia msg volume-mute", when_locked)
bind("XF86AudioMicMute", "Mute the microphone", "noctalia msg mic-mute", when_locked)
bind("XF86MonBrightnessUp", "Brightness up", "noctalia msg brightness-up", held_when_locked)
bind("XF86MonBrightnessDown", "Brightness down", "noctalia msg brightness-down", held_when_locked)
bind("XF86AudioPlay", "Play or pause", "playerctl play-pause", when_locked)
bind("XF86AudioNext", "Next track", "playerctl next", when_locked)
bind("XF86AudioPrev", "Previous track", "playerctl previous", when_locked)

bind(mod .. " + Tab", "Switch window", "noctalia msg window-switcher hold")
bind(mod .. " + C", "Close window", hl.dsp.window.close())
bind("ALT + F4", "Close window", hl.dsp.window.close())
bind(mod .. " + P", "Pseudotile", hl.dsp.window.pseudo())
bind(mod .. " + grave", "Fullscreen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

bind(mod .. " + V", "Float at 70% or tile", function()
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

bind(mod .. " + H", "Focus left", hl.dsp.focus({ direction = "l" }))
bind(mod .. " + L", "Focus right", hl.dsp.focus({ direction = "r" }))
bind(mod .. " + J", "Focus next window", function()
	hl.dispatch(is_master() and hl.dsp.layout("cyclenext") or hl.dsp.window.cycle_next())
end)
bind(mod .. " + K", "Focus previous window", function()
	hl.dispatch(is_master() and hl.dsp.layout("cycleprev") or hl.dsp.window.cycle_next({ next = false }))
end)

bind(mod .. " + SHIFT + H", "Narrower", hl.dsp.window.resize({ x = -100, y = 0, relative = true }))
bind(mod .. " + SHIFT + J", "Taller", hl.dsp.window.resize({ x = 0, y = 100, relative = true }))
bind(mod .. " + SHIFT + K", "Shorter", hl.dsp.window.resize({ x = 0, y = -100, relative = true }))
bind(mod .. " + SHIFT + L", "Wider", hl.dsp.window.resize({ x = 100, y = 0, relative = true }))
bind(mod .. " + mouse:272", "Move window", hl.dsp.window.drag(), { mouse = true })
bind(mod .. " + mouse:273", "Resize window", hl.dsp.window.resize(), { mouse = true })

bind(mod .. " + Space", "Switch between master and dwindle", function()
	local layout, label = "master", "Master"
	if is_master() then
		layout, label = "dwindle", "Dwindle"
	end
	hl.config({ general = { layout = layout } })
	hl.exec_cmd("noctalia msg osd-show layout-grid " .. label .. " Layout")
end)
bind(mod .. " + O", "Rotate the split (dwindle)", function()
	if not is_master() then
		hl.dispatch(hl.dsp.layout("togglesplit"))
	end
end)

bind(mod .. " + Return", "Swap with the main window", function()
	hl.dispatch(hl.dsp.layout(is_master() and "swapwithmaster" or "swapsplit"))
end)
bind(mod .. " + equal", "Split evenly", function()
	hl.dispatch(hl.dsp.layout(is_master() and "mfact exact 0.5" or "splitratio 1 exact"))
end)

for i = 1, 10 do
	local workspace, key = tostring(i), tostring(i % 10)
	bind(
		mod .. " + " .. key,
		"Workspace " .. workspace,
		split and split.workspace(workspace) or hl.dsp.focus({ workspace = workspace })
	)
	bind(
		mod .. " + SHIFT + " .. key,
		"Move window to workspace " .. workspace,
		split and split.move_to_workspace_silent(workspace) or hl.dsp.window.move({ workspace = workspace })
	)
end
-- Not split.cycle_workspaces, which would also stop at every unused workspace from 6 to 10.
bind(mod .. " + mouse_down", "Next workspace", hl.dsp.focus({ workspace = split and "m+1" or "e+1" }))
bind(mod .. " + mouse_up", "Previous workspace", hl.dsp.focus({ workspace = split and "m-1" or "e-1" }))

bind(mod .. " + A", "Scratchpad", hl.dsp.workspace.toggle_special("magic"))
bind(mod .. " + SHIFT + A", "Move window to the scratchpad", hl.dsp.window.move({ workspace = "special:magic" }))

-- Moving to a monitor that does not exist pops up an error.
local function move_to_monitor(direction)
	return function()
		if hl.get_monitor(direction) then
			hl.dispatch(hl.dsp.window.move({ monitor = direction }))
		end
	end
end
bind(mod .. " + CTRL + H", "Move window to the left monitor", move_to_monitor("l"))
bind(mod .. " + CTRL + L", "Move window to the right monitor", move_to_monitor("r"))
bind(
	mod .. " + SHIFT + ALT + bracketleft",
	"Move workspace to the left monitor",
	hl.dsp.workspace.move({ monitor = "l" })
)
bind(
	mod .. " + SHIFT + ALT + bracketright",
	"Move workspace to the right monitor",
	hl.dsp.workspace.move({ monitor = "r" })
)

if machine.primary and machine.secondary then
	-- The connected monitors: the primary, the secondary, then any other.
	local function monitors()
		local rank, names = { [machine.primary] = 1, [machine.secondary] = 2 }, {}
		for _, monitor in ipairs(hl.get_monitors()) do
			table.insert(names, monitor.name)
		end
		table.sort(names, function(a, b)
			local rank_a, rank_b = rank[a] or 3, rank[b] or 3
			return rank_a < rank_b or rank_a == rank_b and a < b
		end)
		return names
	end

	-- Immersive mode keeps every monitor but the primary off until Alt+Tab focuses it. Its
	-- state is a file, because a reload starts a new Lua state: "on" or "off", then the
	-- primary, whose bar has the button. The file exists only while there are other monitors.
	local state = os.getenv("XDG_RUNTIME_DIR") .. "/immersive"
	local function immersive()
		local file = io.open(state)
		local value = file and file:read("l")
		return value, file and file:close()
	end
	local function set_immersive(value)
		local file = assert(io.open(state, "w"))
		file:write(value, "\n", machine.primary)
		file:close()
		hl.exec_cmd("noctalia msg plugin matei/immersive:widget all refresh")
	end

	local function light_others(focused)
		local on = immersive() == "on"
		for _, name in ipairs(monitors()) do
			if name ~= machine.primary then
				local action = on and name ~= focused and "disable" or "enable"
				hl.dispatch(hl.dsp.dpms({ action = action, monitor = name }))
			end
		end
	end
	-- Global for hypridle, which turns every monitor back on.
	function immersive_apply()
		light_others(hl.get_active_monitor().name)
	end
	-- Global for the button in the bar.
	function immersive_toggle()
		local value = immersive()
		if value then
			set_immersive(value == "on" and "off" or "on")
			immersive_apply()
		end
	end

	-- A monitor is still listed while it is being removed.
	local function monitors_changed(removed)
		local others = 0
		for _, name in ipairs(monitors()) do
			if name ~= machine.primary and name ~= removed then
				others = others + 1
			end
		end
		if others == 0 then
			os.remove(state)
		elseif not immersive() then
			set_immersive("off")
		end
	end
	monitors_changed()
	hl.on("monitor.added", function()
		monitors_changed()
	end)
	hl.on("monitor.removed", function(monitor)
		monitors_changed(monitor.name)
	end)

	bind("ALT + Tab", "Focus the next monitor", function()
		local names, active = monitors(), hl.get_active_monitor().name
		for i, name in ipairs(names) do
			if name == active then
				local next = names[i % #names + 1]
				hl.dispatch(hl.dsp.focus({ monitor = next }))
				light_others(next)
			end
		end
	end)
	bind(mod .. " + SHIFT + I", "Keep the other monitors dark", immersive_toggle)
end

bind(mod .. " + F12", "Send all keys to the window", hl.dsp.submap("passthru"))
hl.define_submap("passthru", function()
	bind(mod .. " + Escape", "Stop sending all keys to the window", hl.dsp.submap("reset"))
end)
