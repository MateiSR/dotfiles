package.path = package.path .. ";" .. os.getenv("HOME") .. "/.config/dotfiles/?.lua"

hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")

-- machine.lua is optional, and may call hl itself without returning settings.
-- Errors inside any module are shown by Hyprland's own require, which then carries on.
local found, machine = pcall(require, "machine")
if not found or type(machine) ~= "table" then
	package.loaded["machine"] = {}
end

require("env")
require("general")
require("animations")
require("rules")
require("hardware")
require("keybindings")
require("execs")
