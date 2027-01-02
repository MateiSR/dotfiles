-- Hyprland owns immersive mode: see keybindings.lua. Its state file holds "on" or "off",
-- then the primary monitor, and exists only while there are other monitors.
local state = noctalia.getenv("XDG_RUNTIME_DIR") .. "/immersive"

local function show()
  local value, primary = unpack(string.split(noctalia.fileExists(state) and noctalia.readFile(state) or "", "\n"))
  local on = value == "on"
  barWidget.setVisible(primary == barWidget.outputName())
  barWidget.setGlyph(on and "device-desktop-off" or "device-desktop")
  barWidget.setGlyphColor(on and "primary" or "on_surface")
  barWidget.setTooltip(noctalia.tr(on and "on" or "off"))
end

-- Hyprland sends "refresh" after each change.
function onIpc()
  show()
end

function onClick()
  noctalia.runAsync({ "hyprctl", "eval", "immersive_toggle()" }, show)
end

show()
