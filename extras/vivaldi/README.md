# Vivaldi

Noctalia renders `.config/noctalia/templates/vivaldi.css` to
`~/.config/vivaldi/mods/noctalia.css`. Vivaldi needs to be pointed at that
folder once per profile:

1. Start Noctalia once so the file exists.
2. Enable **Allow for using CSS modifications** in `vivaldi://experiments`.
3. Settings → Appearance → **Custom UI Modifications**: select
   `~/.config/vivaldi/mods`.
4. Pick a dark base theme and restart Vivaldi. It reads CSS mods only at startup.

The mod also hides the "press Escape to exit fullscreen" bubble, and with it
every other toast shown in fullscreen.
