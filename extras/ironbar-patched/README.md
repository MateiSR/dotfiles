# Patched ironbar

Hyprland 0.57 dropped integer IDs for special workspaces: events look like
`createworkspacev2>>special:magic,special:magic` and `hyprctl -j` omits `id`.
ironbar 0.19.1 (hyprland crate 0.4.0-beta.3) fails to parse that and its event
listener exits, freezing the workspaces module on `SUPER + A`.

It also loses tray icons: with more than one bar, the tray's 16-slot event channel
overflows, and its receive loops exit on the resulting lag error instead of
carrying on. Apps that register after that never appear until the bar is rebuilt.

`./build.sh` builds ironbar 0.19.1 with both fixed (a missing workspace ID becomes
`0`; the tray loops survive lag and get a larger channel) and installs it to
`~/.local/bin/ironbar`, which shadows `/usr/bin/ironbar`.

Once a packaged ironbar handles both, go back to it:

    rm ~/.local/bin/ironbar && rm -rf ~/.local/src/ironbar-patched
