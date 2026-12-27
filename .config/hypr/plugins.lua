local machine = require("machine")

if hl.plugin.csgo_vulkan_fix then
	hl.plugin.csgo_vulkan_fix.vkfix_app({ app = "cs2", w = 1920, h = 1080 })
end

-- Hyprland --verify-config runs without an instance; install.sh sets DOTFILES_VERIFY_CONFIG
-- to get the same from inside a running session.
local instance = os.getenv("HYPRLAND_INSTANCE_SIGNATURE")
if not machine.plugins or not instance or os.getenv("DOTFILES_VERIFY_CONFIG") == "1" then
	return {}
end

package.path = package.path .. ";" .. os.getenv("HOME") .. "/.config/hypr/plugins/split-monitor-workspaces/lua/?.lua"

local installed, split = pcall(require, "split-monitor-workspaces")
if not installed then
	return {}
end

-- setup() needs the monitors, which do not exist yet while the config loads for the first time.
-- The marker tells the reload in execs.lua, and every later one, that the session is up.
local marker = os.getenv("XDG_RUNTIME_DIR") .. "/hypr/" .. instance .. "/.started"

hl.on("hyprland.start", function()
	io.open(marker, "w"):close()
end)

local started = io.open(marker)
if started then
	started:close()
	split.setup({
		workspace_count = 10,
		monitor_priority = { machine.primary, machine.secondary },
	})

	-- The plugin keeps all ten workspaces of a monitor open. Let 6 to 10 close when they are
	-- empty, so the bar shows them only while they are in use.
	local function close_empty_extras()
		for _, names in pairs(require("globals").monitor_workspace_map) do
			for i = 6, #names do
				hl.workspace_rule({ workspace = names[i], persistent = false })
			end
		end
	end
	hl.on("config.reloaded", close_empty_extras)
	hl.on("monitor.added", close_empty_extras)

	hl.on("config.reloaded", split.grab_rogue_windows())
end

return { split = split }
