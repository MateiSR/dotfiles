# Patched ironbar

Hyprland 0.57 dropped integer IDs for special workspaces: events look like
`createworkspacev2>>special:magic,special:magic` and `hyprctl -j` omits `id`.
ironbar 0.19.1 (hyprland crate 0.4.0-beta.3) fails to parse that and its event
listener exits, freezing the workspaces module on `SUPER + A`.

Separately, tray icons go missing. The `system-tray` crate (0.8.9) sets up newly
registered items one at a time, so an app that registers but does not answer D-Bus
blocks every app that registers after it until it answers or exits. Reproduce with
a script that calls `RegisterStatusNotifierItem` and then sleeps: no later item
shows until it exits.

`./build.sh` builds ironbar 0.19.1 with both crates patched (a missing workspace ID
becomes `0`; each tray item is set up in its own task) and installs it to
`~/.local/bin/ironbar`, which shadows `/usr/bin/ironbar`.

Once a packaged ironbar handles both, go back to it:

    rm ~/.local/bin/ironbar && rm -rf ~/.local/src/ironbar-patched
