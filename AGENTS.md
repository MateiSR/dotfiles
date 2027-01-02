# Working on these dotfiles

This repo is a live `$HOME`: `bootstrap.sh` links it with GNU Stow, so an edit to a
linked file takes effect at once, on the machine it is made on. `README.md` explains
the setup itself. Follow `.claude/rules/` too, whichever agent you are.
`CLAUDE.md` only imports this file.

## Commands

```sh
tests/run.sh              # every check; says what it skipped for lack of a program
./bootstrap.sh --dry-run  # what would be linked, moved or removed
./install.sh --dry-run    # package names, checkouts and every action
```

Run `tests/run.sh` before each commit. A check that would have caught a bug belongs in
`tests/` in the same commit as the fix.

## Rules

- Existing keybinds are muscle memory. Do not move or drop one without being asked.
  New binds need a free key and a `description`, which the cheat sheet (`Super+/`) shows.
- Colors have one source, the palette Noctalia makes from the wallpaper. Never write a
  color into a config. Terminal programs use the 16 ANSI colors, plus 16 for the
  background and 111 for the accent. Neovim, Hyprland and graphical apps get a template
  in `.config/noctalia/templates`. Only the boot menu has fixed grays, from
  `palettes/oled.json`, because no palette exists that early.
- The default fonts come from `.config/fontconfig`. Name a font in an app's config only if
  the app ignores them.
- Pure black is a choice per machine, so a change has to look right with
  `pure_black_dark` on and off. Put text on `surface*` roles, not on `hover`, which is
  a strong color in many palettes.
- The look is flat and quiet: hairline borders, one accent for toggles and selections. No
  gradients, glow, blur, floating pills or decorative icons.
- Windows are as round as Noctalia's panels, and the focused one has a lighter gray
  border, not the accent. A lone window fills the screen without gap, border or corners.
- A Noctalia template must write to an untracked path. Its output and hooks follow
  symlinks, so a tracked path would change this repo at runtime.
- Monitors, scaling, VRR, HDR and GPU settings belong in `machine.lua`, Noctalia settings
  per monitor in `zz-machine.toml`. Git ignores both. The fields of `machine.lua` are
  a contract with existing machines: add, do not rename.
- Never enable or disable a display manager from a script.
- A new file or directory at the root is linked into `$HOME` only if the first rule of
  `.stow-local-ignore` names it.

## Traps

- Hyprland is configured through its Lua API only, Noctalia through the v5 TOML keys.
  Most examples online use `hyprland.conf` or Noctalia v4 (Quickshell, JSON).
- `noctalia config validate` exits 0 on unknown keys and wrong values; read its output.
  It does not notice unknown widget names at all.
- A palette without its `terminal` block is silently replaced by the built-in one.
- `Hyprland --verify-config` never runs `hl.on` handlers or function binds.
  `tests/hyprland.lua` does.
- `nvim --headless` exits 0 on Lua errors, and `fish -n a b` checks only `a`.
- Changes made in the Noctalia settings window, and `noctalia msg config-set`, land in
  `~/.local/state/noctalia/settings.toml` and win over this repo.
