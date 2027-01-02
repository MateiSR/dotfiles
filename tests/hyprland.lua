-- Runs the Hyprland config in $HOME against a stand-in for the hl API and calls
-- every bind and event handler, which "Hyprland --verify-config" never does.
-- The API is built from the stubs of the installed Hyprland, so a function that
-- does not exist there is an error here too.
local home = os.getenv("HOME")
package.path = home .. "/.config/hypr/?.lua;" .. package.path

local classes, class = {}, nil
for line in io.lines("/usr/share/hypr/stubs/hl.meta.lua") do
	local name = line:match("^%-%-%-@class (%S+)")
	if name then
		class = {}
		classes[name] = class
	end
	local field, type = line:match("^%-%-%-@field (%S+) (.+)")
	if field and class then
		class[field] = type
	end
end

local function build(class_name)
	local namespace = {}
	for field, type in pairs(classes[class_name]) do
		namespace[field] = type:find("Namespace$") and build(type) or function()
			return {}
		end
	end
	return namespace
end
hl = build("HL.API")

local left = { name = "DP-5", width = 2560, height = 1440, scale = 1, transform = 0 }
local right = { name = "HDMI-A-2", width = 1920, height = 1080, scale = 1.5, transform = 1 }
local layout, monitor, window
local zoom = 1
local unplugged = false
local callbacks, bound, submap = {}, {}, ""

function hl.config(values)
	layout = values.general and values.general.layout or layout
	zoom = values.cursor and values.cursor.zoom_factor or zoom
end
function hl.get_config(key)
	local value = ({ ["general.layout"] = layout, ["cursor.zoom_factor"] = zoom, ["binds.scroll_event_delay"] = 300 })[key]
	assert(value, "the stand-in does not know " .. key)
	return value
end
function hl.get_active_monitor()
	return monitor
end
function hl.get_active_window()
	return window
end
function hl.get_monitor(direction)
	return direction == "l" and monitor == right and left or direction == "r" and monitor == left and right or nil
end
function hl.get_monitors()
	return unplugged and { left } or { right, left }
end
-- Without a monitor that is connected, the real one turns every monitor off.
function hl.dsp.dpms(options)
	local name = options.monitor
	assert(name == left.name or name == right.name and not unplugged, "dpms for a monitor that is not there")
	return {}
end
function hl.dispatch(dispatcher)
	assert(dispatcher, "hl.dispatch() got nothing")
end
-- Prints every command that a bind or handler runs, for the check in static.sh.
function hl.exec_cmd(command)
	io.write(command, "\0")
end
function hl.dsp.exec_cmd(command)
	hl.exec_cmd(command)
	return {}
end
function hl.on(_, handler)
	table.insert(callbacks, handler)
end
function hl.define_submap(name, define)
	submap = name
	define()
	submap = ""
end
function hl.bind(keys, action)
	local id = submap .. ":" .. keys:upper():gsub("%s", "")
	assert(action, keys .. " is bound to nothing")
	assert(not bound[id], keys .. " is bound twice")
	bound[id] = true
	if type(action) == "function" then
		table.insert(callbacks, action)
	end
	return { set_enabled = function() end }
end

dofile(home .. "/.config/hypr/hyprland.lua")

for _, active in ipairs({ left, right }) do
	for _, floating in ipairs({ "none", false, true }) do
		for _, name in ipairs({ "master", "dwindle" }) do
			for _, callback in ipairs(callbacks) do
				monitor, layout = active, name
				window = floating ~= "none" and { floating = floating, monitor = active } or nil
				callback(active)
			end
		end
	end
end

-- Immersive mode on and off, and again with only the primary left.
if immersive_toggle then
	for _, gone in ipairs({ false, true }) do
		unplugged = gone
		for _ = 1, 2 do
			immersive_toggle()
			immersive_apply()
			for _, callback in ipairs(callbacks) do
				callback(left)
			end
		end
	end
end
