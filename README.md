# dotfiles

mateisr.com

Arch Linux with [Hyprland](https://hypr.land) and
[Noctalia](https://docs.noctalia.dev) as the desktop shell, fish, kitty and
Neovim. Dark, with the colors taken from the wallpaper and pure black as an option for
OLED panels.

![Neovim and two terminals, tiled](extras/screenshots/desktop.png)
![The main menu and the wallpaper picker](extras/screenshots/noctalia.jpg)

| Boot menu | Login screen |
| --- | --- |
| ![Boot menu with a countdown](extras/screenshots/boot-menu.png) | ![Login screen with the password and the session](extras/screenshots/login.png) |

## Install

Enable `[multilib]` in `/etc/pacman.conf`, then:

```sh
sudo pacman -S --needed git stow
git clone https://github.com/MateiSR/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh --gpu nvidia
```

| Option | Effect |
|---|---|
| `--gpu amd\|intel\|nvidia` | Install the matching graphics stack. Without it, drivers are left alone, but Zed needs a Vulkan driver: if there is none, pacman asks which one to install. |
| `--with-xorg` | Add the Xorg paclist |
| `--with-archiso` | Add the paclist of the Arch live image |
| `--with-greeter` | Install and configure greetd with the Noctalia greeter |
| `--with-grub-theme` | Install the boot menu theme, if the system boots with GRUB |
| `--dry-run` | Run the checks and print every action, change nothing |

The script first checks that every package name still exists, that the dotfiles
can be linked and that the plugin checkouts are clean. If anything is wrong it
lists all problems and stops before changing the system. It then links the
dotfiles, installs the paclists, the stable Rust toolchain if `rustup` has no default
one, `paru`, the AUR packages and the Hyprland plugins, downloads the sound theme, and
validates the Hyprland and Noctalia configs at the end.

Files in `$HOME` that are in the way move to `~/.local/state/dotfiles/backup`. Links and
directories in the way stop the script before it changes anything. `--gpu nvidia` keeps
an installed prebuilt module, such as the one of CachyOS, and otherwise installs
`nvidia-open-dkms` with the headers of every installed kernel.

Two things to know about the paclists: `rustup` replaces the `rust` package, so answer
yes if pacman asks to remove that, and Docker is installed but not started
(`sudo systemctl enable --now docker.socket`).

## Update

```sh
git pull --ff-only && ./bootstrap.sh
./install.sh --gpu nvidia
```

Always run `bootstrap.sh` directly after a pull. The pull changes the linked files
at once, but a file that is new in the repo has no link yet, and Hyprland loses its
keybinds if it reloads in between. `bootstrap.sh` links the files with stow,
removes links to files that left the repo, and reloads Hyprland and Noctalia.
`--dry-run` shows what it would do.

`install.sh` is only needed for new or updated packages and plugins.

## Layout

| Path | Content |
|---|---|
| `.config`, `.gitconfig` | Linked into `$HOME` |
| `.config/noctalia` | Bar, shell, theme, palette and app templates |
| `.config/hypr` | Hyprland, hypridle and the screen sharing portal |
| `.config/dotfiles` | Scripts, wallpapers and the examples of the machine-local files |
| `Paclists/Hyprland` | One package per line, sorted; one list per topic |
| `system/1password` | The extra browsers that 1Password may unlock, which `install.sh` copies to `/etc/1password` |
| `system/greetd` | The greetd and greeter configs that `--with-greeter` installs |
| `system/grub` | The boot menu theme and settings that `--with-grub-theme` installs |
| `extras/vivaldi` | Manual setup of the Vivaldi theme |
| `extras/zen` | Manual setup of the Zen theme |
| `extras/screenshots` | The pictures above |
| `extras/wallpapers` | The script that draws the black wallpapers |
| `tests` | Checks of the configs, the package lists and both scripts |

## Machine configuration

`bootstrap.sh` creates these from the examples and never overwrites them. Git
ignores them.

| File in `~/.config` | Content |
|---|---|
| `dotfiles/machine.lua` | Monitors, GPU, workspaces per monitor, input devices, autostart |
| `noctalia/zz-machine.toml` | Pure black for an OLED panel, a clock on the lock screen, any other Noctalia setting |
| `dotfiles/git.conf` | Git identity |
| `dotfiles/scripts/gs_zipline_conf.sh` | Zipline domain and upload key |

The comments in `machine.lua.example` explain every field, including the OLED
settings: VRR for fullscreen only, 10-bit color, HDR and grayscale text.

## Theme

Noctalia makes the colors from the wallpaper. Choose another one with `Super` `W`, and
the bar, window borders, kitty, Neovim, zellij, GTK, Qt and KDE apps, btop, Zathura, Zed, Vicinae,
Vivaldi, Zen, Discord and Spotifast follow. The browsers and open GTK windows, also those
from Flatpak, need a restart to pick it up. Telegram follows at once after you choose
`~/.config/telegram-desktop/noctalia.tdesktop-theme` in it, under Settings → Chat Settings →
Choose from file. The official Spotify client follows through Spicetify, after
`spicetify config current_theme noctalia color_scheme noctalia` and, for each new palette,
`spicetify apply`. Folder icons change at once: `folder-icons.sh` recolors the ones of Adwaita.
An open file dialog closes when the colors change.

- **OLED panel:** `pure_black_dark = true` in `~/.config/noctalia/zz-machine.toml` turns
  the backgrounds black and keeps the accents. The file has this and a black lock screen
  ready to uncomment. To switch back and forth, run
  `noctalia msg config-set theme.pure_black_dark true` (or `false`). That choice is
  saved and wins over the file.
- **Fixed colors:** the same file can select `palettes/oled.json` or a palette built into
  Noctalia, such as Catppuccin or Nord.
- **Another character:** `wallpaper_scheme` in `theme.toml` decides how strong the colors
  are. `noctalia theme IMAGE --scheme NAME` prints the result without changing anything.
  Wallpapers without any color use `m3-monochrome`, set per file in `shell.toml`.
- **Windows:** corners and gray borders in the style of macOS, 4px apart. The grays come
  from the wallpaper too. A lone window fills the screen without a border (`general.lua`
  and `rules.lua` in `.config/hypr`).

Terminal programs use the 16 terminal colors, where red, green and yellow keep their hue
with any wallpaper. Where a gray wallpaper makes the accent white, they use their blue
instead. The other apps get a file rendered from `.config/noctalia/templates`, registered
in `theme.toml`. The files appear when Noctalia starts for the first time.

Changes made in the Noctalia settings window go to
`~/.local/state/noctalia/settings.toml` and silently override the files in this
repo. Move a setting you want to keep into `.config/noctalia` and delete it there.
`Super` `X` saves its choice in the same file on purpose, so it survives a restart.

Night light runs from 21:30 to 09:00, set under `[location]` in `shell.toml`.

The fonts are Inter and JetBrainsMono Nerd Font. Apps that do not choose a font get them
from `.config/fontconfig/conf.d/50-default-fonts.conf`. The sounds are
[Modern Minimal UI Sounds](https://github.com/cadecomposer/modern-minimal-ui-sounds),
which `install.sh` downloads to `~/.local/share/sounds`.

## Keys

`Super` `/` searches all keybinds and what they do. They are defined in
`.config/hypr/keybindings.lua`. The ones to start with:

| Key | Action |
|---|---|
| `Super` `Q` / `E` / `B` / `R` | Terminal / files / default browser / launcher |
| `Super` `Shift` `Space` | Search 1Password |
| `Super` `D` | Dictate in any language, and again to paste the text. Runs locally, once the model is downloaded in the Dictation settings of Vicinae |
| `Super` `Shift` `V` | Clipboard history, which goes back one month |
| `Super` `C`, `V`, `` ` `` | Close, float, fullscreen |
| `Super` `H` `J` `K` `L` | Move the focus, also to the other monitor; with `Shift`, move the window; with `Alt`, resize it |
| `Super` `1` to `0` | Workspaces 1 to 10 of the current monitor; with `Shift`, move the window there. The current number goes back to the previous workspace. 6 to 10 exist only while in use |
| `Super` `Space` | Switch between the master and dwindle layouts |
| `Super` `X` | Pin the bar of the focused monitor, or let it hide |
| `Alt` `Tab` / `Super` `Tab` | Switch between the windows of this monitor / of all monitors |
| `Super` `Shift` `I` | Immersive mode: every monitor but the primary stays off until it gets the focus. Also a button in the primary's bar, next to caffeine |
| `Print` | Screenshot a region; `Shift` uploads it, `Super` draws on it, `Super` `Ctrl` copies its text |
| `Alt` `Print` / `Ctrl` `Print` | Screenshot the window / the monitor |
| `Super` `Shift` `Print` | Start or stop recording the screen |
| `Super` `Z` | Zoom into the screen around the mouse. The wheel changes the level, `Escape` leaves |
| `Super` `Escape` | Lock |
| `Ctrl` `Alt` `Delete` | Session menu, then `L` lock, `E` log out, `S` shut down, `U` suspend, `R` reboot |

## Terminal

kitty runs fish, zellij is the multiplexer, and `git diff` and lazygit go through delta.
All of them use the terminal colors.

- `vv` opens the `dev` session: Neovim, a console and btop in tabs. `vv -r` recreates
  it, `vv -k` ends it.
- zellij starts locked, so it leaves all keys but `Alt` ones to the programs. `Ctrl` `G`
  unlocks it.
- `Ctrl` `H` `J` `K` `L` moves between Neovim splits and on into the next zellij pane.
  The way back is `Alt` `H` `J` `K` `L`, as zellij cannot bind keys per program.
- `Ctrl` `R` searches the history, `Ctrl` `T` inserts a file, `Alt` `C` changes the directory.
- In the scroll mode of zellij (`Ctrl` `G`, then `S`), `[` and `]` jump between prompts and
  `C` copies the output of the last command.
- zellij saves its sessions. `zellij ls` also lists the ended ones, and
  `zellij attach NAME` restores one.

- LaTeX runs without `-shell-escape`. A project that needs it, for `minted` for example,
  has to ask for it in its `.latexmkrc`: `set_tex_cmds('-shell-escape %O %S');`

## 1Password

It starts in the background with the session, and Noctalia shows its system unlock
prompts. The rest is set in the app, once per machine:

1. Settings → Security: enable **Unlock using system authentication**. 1Password still
   asks for the account password after a restart.
2. Settings → Developer: enable **Use the SSH Agent** and **Integrate with 1Password CLI**.
3. Import the SSH keys, then let ssh use the agent in `~/.ssh/config`:

   ```
   Host *
     IdentityAgent ~/.1password/agent.sock
   ```
4. Restart the browsers, so that their extensions connect to the app.

If SSH approval prompts do not appear, disable **Use rich approval prompt** in the app.

## Greeter

`./install.sh --with-greeter` installs the Noctalia greeter, writes
`/etc/greetd/config.toml` (the old file stays next to it as a numbered backup)
and lets greetd unlock the GNOME keyring at login. It never enables or disables
a display manager. It prints the two `systemctl` commands for that, to run when
you are ready to reboot.

The login screen follows the wallpaper and colors by itself whenever they change.
For that, `--with-greeter` allows your user to run this one sync without a password.
The first sync comes with the next change. `noctalia msg greeter-sync` syncs at once,
but only if Noctalia started after the greeter was installed.
The greeter starts Hyprland by default; the list under the password has the other
desktops. Its settings are in
`system/greetd/greeter.toml`; the first version found is kept as
`/var/lib/noctalia-greeter/greeter.toml.orig`.

## Boot menu

`./install.sh --with-grub-theme` gives GRUB a black menu with the countdown where the lock
screen has its clock. It is drawn for the largest connected monitor and centered, so it
fits other resolutions too. The colors are fixed, as `/boot` belongs to root. The settings
are in `/etc/default/grub.d/dotfiles.cfg`; `/etc/default/grub` stays as it is. To go back:

```sh
sudo rm -r /etc/default/grub.d/dotfiles.cfg /boot/grub/themes/dotfiles
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

## Coming from the Ironbar and Matugen setup

Branch `v3` is the old setup. In a clean checkout of it:

```sh
dconf dump /org/gnome/desktop/interface/ > ~/v3-look.dconf
git fetch && git switch v4
./install.sh --dry-run --gpu nvidia
./install.sh --gpu nvidia
```

**From `git switch` until you log in again, the running session cannot lock its
screen**, not even before it suspends: its lock screen lost its config, and Noctalia
only starts with a new session. Stay at the machine and reboot when it is done: a new
login is enough for the desktop, but brightness of external monitors needs `i2c-dev`,
which `ddcutil` loads at boot.

To go back, log out afterwards as well:

```sh
git switch v3
stow --no-folding -S -d "$PWD" -t ~ .
./bootstrap.sh
dconf load /org/gnome/desktop/interface/ < ~/v3-look.dconf
```

This works as long as the old packages and themes below are still installed. It does
not remove the new packages or undo the system upgrade.

`bootstrap.sh` moves the files Matugen generated to
`~/.local/state/dotfiles/backup` and removes the links of the old programs.
All notifications now close after 6 seconds, critical ones too, and the bar shows
window titles instead of app names, VRAM only in percent, and workspaces without
numbers. The volume, network, Bluetooth and Luminance windows float, and Luminance is
no longer transparent. By hand:

- Choose the wallpaper again (`Super` `W`) and enable the `noctalia` theme in
  Vencord.
- An old `machine.lua` keeps working, but variable refresh rate is no longer
  forced on: add `vrr = 2` to each monitor, or
  `hl.config({ misc = { vrr = 2 } })` above the `return`.
- Uninstall what is no longer used. Leave out names that are not installed:

  ```sh
  sudo pacman -Rns ironbar swaync swayosd matugen awww hyprlock hyprpolkitagent \
      wlogout waypaper gtk-engine-murrine sassc tmux \
      ddcci-driver-linux-clemax-dkms-git
  ```

- Remove Oh My Fish and the tmux plugins:
  `rm -r ~/.local/share/omf ~/.config/omf ~/.tmux`.
- Remove the downloaded themes: `~/.local/share/themes/Orchis*`,
  `~/.local/share/icons/Tela*`, `~/.local/share/icons/Qogir-white-cursors`.
- SDDM keeps working with its last colors. After switching to greetd, remove
  `sddm`, `/etc/sddm.conf.d/*-dotfiles-*.conf`, `/var/lib/matugen-sddm`,
  `/usr/share/sddm/themes/sddm-astronaut-theme` and
  `~/.local/share/dotfiles/sources`.

## Tests

`tests/run.sh` checks syntax, package lists, templates and configs, and runs
`bootstrap.sh` and `install.sh` in temporary home directories with fake system
commands. It skips what the installed programs cannot check and says so. GitHub
runs it on Arch for every push, and once a week because packages and their config
keys change there. Widget names in the bar and what a keybind does are not checked.

## Claude Code

`.config/dotfiles/claude/statusline.sh` is the status line, and the
`agent-statusline` mod beside it makes the line follow the subagent whose
transcript is open and counts active agents. Point `~/.claude/settings.json`
at both, then restart Claude Code. It ignores the `env` line in a project's
`.claude/settings.json`, such as the one in this repo:

```json
"env": { "CLAUDE_CODE_PLUGIN_DIRS": "~/.config/dotfiles/claude/agent-statusline" },
"statusLine": { "type": "command", "command": "~/.config/dotfiles/claude/statusline.sh", "refreshInterval": 5 }
```

## License

[MIT](LICENSE), except for the wallpapers, which belong to the artists in
[CREDITS.md](.config/dotfiles/wallpapers/CREDITS.md).
