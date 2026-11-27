# Patched ironbar

Hyprland 0.57 dropped integer IDs for special workspaces: events look like
`createworkspacev2>>special:magic,special:magic` and `hyprctl -j` omits `id`.
ironbar 0.19.1 (hyprland crate 0.4.0-beta.3) fails to parse that and its event
listener exits, freezing the workspaces module on `SUPER + A`.

`./build.sh` builds ironbar 0.19.1 with the crate patched to treat a missing ID
as `0` and installs it to `~/.local/bin/ironbar`, which shadows `/usr/bin/ironbar`.

Once a packaged ironbar handles this, go back to it:

    rm ~/.local/bin/ironbar && rm -rf ~/.local/src/ironbar-patched
