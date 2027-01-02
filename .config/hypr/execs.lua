local machine = require("machine")

local commands = {
	"hypridle",
	-- Noctalia would also claim org.freedesktop.ScreenSaver, but does not tell hypridle about
	-- inhibitors. hypridle has to own the name, or the screen locks while a browser plays video.
	-- The loop brings the shell and its lock screen back after a crash, until the session ends.
	"gdbus wait --session --timeout 5 org.freedesktop.ScreenSaver;"
		.. " while ! noctalia && hyprctl version > /dev/null; do sleep 1; done",
	"vicinae server",
	"systemctl --user start gnome-keyring-daemon.service",
	"1password --silent",

	"gsettings set org.gnome.desktop.interface font-name 'Inter 11'",
	"gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 10'",
	"gsettings set org.gnome.desktop.sound theme-name modern-minimal-ui-sounds",
	"gsettings set org.gnome.desktop.wm.preferences button-layout ':close'",
	-- Outside Plasma, KDE apps ignore the qt6ct colors and turn light without this.
	"kwriteconfig6 --file kdeglobals --group UiSettings --key ColorScheme noctalia",

	-- plugins.lua sets up split-monitor-workspaces on this reload, even without hyprpm.
	"hyprpm reload -n; hyprctl reload",
}

hl.on("hyprland.start", function()
	for _, command in ipairs(commands) do
		hl.exec_cmd(command)
	end

	if machine.primary then
		hl.exec_cmd("xrandr --output " .. machine.primary .. " --primary")
	end

	for _, command in ipairs(machine.autostart or {}) do
		hl.exec_cmd(command)
	end
end)
