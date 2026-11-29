# mangowm-dotfiles

A calm, near-black [MangoWM](https://github.com/DreamMaoMao/mangowm) desktop on CachyOS (Arch). It's built to feel as
easy as Windows or macOS: one quiet bar, one app menu, a settings menu and a power menu, and every shortcut can be
searched with `Super + /`. These are plain, hand-written configs, linked into `~` with GNU Stow.

![Desktop: transparent bar, fastfetch and Neovim side by side](screenshots/desktop.png)

## What's inside

| Part | Tool | Highlights |
|---|---|---|
| Window manager | mango | Tiling with gaps, small 6 px corners (square when a window is alone), focus follows mouse, trackpad gestures, soft shadows only on floating windows |
| Bar | waybar | Transparent and full width, in two fixed groups: workspaces on the left; privacy, status, tray, battery and the date and time on the right, clock at the very edge. No pills; the active workspace sits in square brackets in the accent colour. On the external monitor the zones sit in a centred 30 cm column, the same reach as the laptop |
| Privacy dots | `bar-privacy` | Amber dot while an app uses the microphone, green while the camera is on, red while recording the screen (click to stop); event-driven, no idle cost |
| Screen recording | `screen-record` (wf-recorder) | `Super + Alt + R`, drag a region; again (or click the red dot) to stop. GPU-encoded MP4 in `~/Videos/Recordings` |
| Status | `bar-status` | Plain glyphs, hidden until something needs attention (warnings in amber first): hot CPU, low disk, offline, Bluetooth connected, Awake mode, Do Not Disturb (with how many notifications you missed), updates available. Click to see the missed notifications or install the updates |
| Updates | `update-check` + systemd timer | Counts available updates every 4 hours with `checkupdates` (never touches the real package database) |
| Menus | rofi | Modelled on Linear's command menu: a near-black panel lit from the top, a tall search field, thin Lucide icons, names that brighten when selected. Apps menu (icon, name, description), a settings menu that shows live status, power, clipboard and shortcut menus; press the same key again to close |
| Notifications | mako | Top-right on the laptop; on the external monitor at the right edge of the bar's 30 cm column, under the clock, so they appear where you look. The volume and brightness popup sits under the bar |
| Terminal | foot | Maple Mono NF, softer text and muted colours for long reading |
| Shell | zsh | No framework (about 0.03 s to start): autosuggestions, syntax highlighting, fzf, a two-line prompt |
| Editor | Neovim | lazy.nvim, Java through intellij-lsp, DAP, neotest; colour scheme matches the terminal |
| Accent colour | `accent` | One colour for "you are here" only (active workspace, focused window, the menus' text cursor). Settings → Accent colour: Indigo (default), Blue, Teal, Violet or Graphite; one family at the same depth, never green, amber or red (those mean status) |
| Night light | `night-light` (wlsunset) | Warm screen every evening, 19:00–06:30 with a 30-minute fade; Settings → Night light switches between Automatic, On now and Off |
| Idle and lock | swayidle, swaylock | Dim at 4 min, lock at 5, screen off at 6; **Awake mode** pauses all three |
| System info | fastfetch | No logo; system, hardware (with usage bars), desktop and dev sections (Java, Maven, Node) |
| Java | SDKMAN | Temurin 25 and Maven, put on PATH without SDKMAN's slow shell setup |

![Menus: apps, settings with live status, and power](screenshots/menus.png)

All colours come from one palette, **Ink**, documented in [`.config/theme/tokens.md`](.config/theme/tokens.md): Linear's
dark theme (near-black `#08090a`, panels one step lighter, white hairlines, four cool text greys), with colour only for
the accent and status. Corners follow one small scale: 6 px for windows, menus and notifications, 4 px for things
inside them. The terminal and editor keep softer text colours for reading.

## Keys

`Super` is the Windows key. **`Super + /` opens a searchable list of every shortcut**; pick one to run it.

| Keys | Does |
|---|---|
| `Super + Space` | Apps |
| `Super + Enter` / `E` | Terminal / Files |
| `Super + I` | Settings: Wi-Fi, Bluetooth, sound, displays, appearance, accent colour, power mode, night light, Awake mode |
| `Super + V` | Clipboard history |
| `Super + X` | Power: lock, sleep, log out, restart, shut down |
| `Super + Esc` | Lock |
| `Super + Q` | Close window |
| `Super + F` / `M` / `T` | Fullscreen / maximize / float or tile |
| `Super + O` | Overview of all windows (or swipe up with 3 fingers) |
| `Super + Tab` | Next window |
| `Super + arrows` (or `H J K L`) | Move focus (`+ Shift`: move the window, `+ Ctrl`: resize it) |
| `Super + 1 … 9` | Go to a workspace (`+ Shift`: send the window there) |
| `Super + ,` / `.` | Focus the other monitor (`+ Shift`: send the window there) |
| `Print` / `Shift + Print` / `Super + Print` | Screenshot an area / annotate it / the whole screen |
| `Super + Alt + N` | Do Not Disturb on/off |
| `Super + Alt + A` | Awake mode on/off (no dim, lock or screen-off; closing the lid still locks) |
| `Super + Alt + R` | Record a region of the screen; again to stop |
| `Super + [` / `]` | Brightness of the focused monitor |

## Install

Everything except one font comes from the CachyOS repositories:

```sh
sudo pacman -S --needed mangowm waybar rofi foot mako swayidle swaylock wlopm \
  brightnessctl ddcutil cliphist wl-clipboard grim slurp swappy wlsunset \
  network-manager-applet blueman bluez-utils pavucontrol wireplumber playerctl \
  power-profiles-daemon upower libnotify jq polkit-gnome nautilus nwg-look wdisplays \
  qt5ct qt6ct adw-gtk-theme inter-font ttf-meslo-nerd stow \
  zsh zsh-autosuggestions zsh-syntax-highlighting zsh-history-substring-search zsh-completions \
  fzf eza bat fd ripgrep tealdeer pkgfile micro fastfetch \
  neovim gcc make tree-sitter-cli npm
```

- **Font:** [Maple Mono NF](https://github.com/subframe7536/maple-font/releases) goes in `~/.local/share/fonts`, then
  run `fc-cache -f`. Bar and menu icons come from a "Propo" Nerd Font, which gives each icon its real
  width: `ttf-meslo-nerd` (above) or `ttf-nerd-fonts-symbols`.
- **Java (optional):** install [SDKMAN](https://sdkman.io) with `curl -s "https://get.sdkman.io?rcupdate=false" | bash`,
  then `sdk install java 25.0.5.1+2-tem` and `sdk install maven`. `.zshrc` picks them up; there's no need to let SDKMAN
  edit it.
- **"Command not found" hints (optional):** `sudo pkgfile -u` once, then
  `sudo systemctl enable --now pkgfile-update.timer`.

Then link the configs and log in to MangoWM:

```sh
git clone https://github.com/ashishreddy-15/mangowm-dotfiles.git ~/mangowm
cd ~/mangowm
stow -n -v .   # dry run: shows what would be linked
stow -v .      # link everything into ~
chsh -s /usr/bin/zsh
```

Stow refuses to overwrite real files. If it reports a conflict, move that file aside and run it again. Don't run
`stow -D .` first, because that removes every link before the new ones are made.

> **nwg-look:** its own config (`.config/nwg-look/config`, stowed) has `export-gtk4-symlinks` off. With it on,
> pressing *Apply* in Settings → Appearance swaps `~/.config/gtk-4.0/gtk.css` for a link into the theme, which drops
> the Ink colours from GTK4 apps (and its import of `libadwaita.css` fails, so they fall back to stock Adwaita).

## Login screen (Ly)

[Ly](https://codeberg.org/fairyglade/ly) replaces SDDM: a calm text-mode login in the same Ink palette, with
a big clock above the login box and your user remembered, so the cursor starts in the password field. The key hints
are hidden, but the keys still work: F1 shuts down, F2 restarts, F3 sleeps, F7 shows the password. Its config is `system/ly/config.ini` (a system file, so it's copied with sudo, not stowed).

```sh
sudo pacman -S --needed ly terminus-font
sudo install -m 644 ~/mangowm/system/ly/config.ini /etc/ly/config.ini
echo 'FONT=ter-v24n' | sudo tee -a /etc/vconsole.conf   # readable console text on a 1920x1200 panel
sudo systemctl disable sddm.service
sudo systemctl enable ly@tty2.service                    # takes effect at the next boot
```

If Ly ever fails to start, press `Ctrl + Alt + F3`, log in on that console, and switch back with
`sudo systemctl disable ly@tty2.service && sudo systemctl enable sddm.service && reboot`.

## Layout

```text
.config/
  mango/conf.d/   window manager, split by topic: keybinds, rules, appearance, monitors…
  waybar/         bar: config.jsonc (one bar per monitor) + modules.jsonc (shared) + style.css
  rofi/           menu theme
  foot/ mako/ swaylock/ fastfetch/ gtk-3.0/ gtk-4.0/ qt5ct/ qt6ct/ fontconfig/
  nvim/           Neovim (see its own README)
  theme/          tokens.md: the palette and type scale every config copies from
.local/bin/       menus (app, settings, power, clipboard, shortcuts), bar-status, idle and awake,
                  screenshot, volume and brightness popup
.local/share/     menu icons; .desktop files that hide clutter from the app menu
system/           files installed with sudo (Ly login screen), not stowed
.zshrc
```

`monitors.conf` describes this laptop (1920×1200 at scale 1) and a 2560×1440 external monitor on its right; change it
for your screens. The bar fits its contents (no fixed width); its height per monitor is in
`.config/waybar/config.jsonc`.
