-- Hyprland copies both cursor values to gsettings, so GTK apps follow them too.
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "22")

hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
-- The qt5ct plugin answers to this name as well.
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

-- Mesa defaults to 1 GB, which non-Steam games fill up and then recompile shaders.
hl.env("MESA_SHADER_CACHE_MAX_SIZE", "12G")
