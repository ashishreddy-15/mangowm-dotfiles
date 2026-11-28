# UI/UX Audit v2: "A Desktop I Can Just Use"

Audit date: 2026-11-28. Previous audit: [ui-ux-audit.md](ui-ux-audit.md). All of its items are done.

## Guiding principle

The first audit was about how things **look** (borders, pills, tonal steps). That work is finished, and the theme is frozen.
This audit is about how things **behave**. It checks every item against one question:

> *Would someone coming from Windows or macOS be surprised, stuck, or lose work here?*

The rules:

- **Fewer things to remember.** If a feature needs a shortcut you will forget, cut it or put it in a menu.
- **Click works too.** Anything you use weekly should be clickable in the bar, not only reachable by key or terminal.
- **No traps.** No single keypress should destroy work or leave the desktop in a state you can't explain.
- **No ricing.** No new visual effects, widgets or eye-candy. Choose boring, familiar defaults.

**Status (2026-11-28):** all P0–P3 items applied and validated with screenshots
(bar, Settings menu, shortcut sheet, battery warnings, screenshot notification) and
`mango -p` config check. Three items need packages installed first:
`sudo pacman -S --needed network-manager-applet loupe wdisplays`
(Wi-Fi tray menu, image viewer, display settings).

Changes beyond the original plan: Waybar's `network` module was removed because
`nm-applet` in the tray replaces it (one Wi-Fi icon, not two). A Settings gear was
added to the bar next to Power. `SUPER+s` scratchpad was removed along with minimize,
because nothing could put windows into it anymore. `SUPER+Shift+N` (restore minimized)
was kept as a safety net for apps that have their own minimize button.

Findings were checked against the live session (`mango 0.18.6`, running processes, `xdg-mime`, `pacman -Q`).

---

## P0: Broken or dangerous (fix first)

- [x] **Middle-click is taken over by the window manager**
  - **Finding:** [keybinds.conf](../mango/conf.d/keybinds.conf) has `mousebind=NONE,btn_middle,togglemaximizescreen,0`. A modifier-free mouse bind is consumed by the compositor, so middle-click no longer pastes, opens a link in a new tab, or closes a browser tab. Instead it maximizes the window.
  - **Test:** middle-click a link in Brave. If the window maximizes instead of opening a tab, this is the cause.
  - **Fix:** delete the line. `SUPER+m` already maximizes.

- [x] **"Show in folder" opens kitty instead of the file manager**
  - **Finding:** `xdg-mime query default inode/directory` returns `kitty-open.desktop`. Any "Open folder" or "Show in folder" action (browser downloads, VS Code, file dialogs) opens a terminal you don't use. `~/.config/mimeapps.list` is also not in this repo, so the fix would be lost on a reinstall.
  - **Fix:** add `.config/mimeapps.list` to the repo with `inode/directory=org.gnome.Nautilus.desktop`. Also add image and PDF defaults (see P2).

- [x] **`SUPER+SHIFT+q` ends the whole session instantly**
  - **Finding:** it sits one modifier away from `SUPER+q` (close window). It has no confirmation, so every unsaved file is lost. The power menu already offers Logout *with* confirmation.
  - **Fix:** delete `bind=SUPER+SHIFT,q,quit`. Log out through `SUPER+x`.

- [x] **Keys that make windows "disappear" or behave strangely**
  - **Finding:** these binds put a window into a hidden state. There is no taskbar or indicator to show it, and the way back is a shortcut you won't remember:
    | Key | What it does | Why it's a trap |
    | --- | --- | --- |
    | `SUPER+n` | minimize | No taskbar, so the window just vanishes. Restoring it needs `SUPER+SHIFT+n` |
    | `SUPER+g` | global (sticky) | The window then follows you to every workspace |
    | `SUPER+p` | overlay | The window stays above everything |
    | `SUPER+SHIFT+t` | float *all* windows | The whole layout falls apart |
    | `SUPER+SHIFT+f` | fake fullscreen | Looks broken |
    | `SUPER+=` / `SUPER+-` / `SUPER+SHIFT+g` | change or toggle gaps | Layout drifts and never resets |
  - **Fix:** delete all of them. `SUPER+s` scratchpad can stay if you use it. Otherwise delete it too.

- [x] **Polkit agent isn't running in this session**
  - **Finding:** `autostart.conf` launches `polkit-gnome-authentication-agent-1`, but no such process exists. The line was added at 11:19 and the session started at 10:02. Until you re-login, GUI actions that need your password (btrfs-assistant, Nautilus "Open as admin", kernel manager) fail without any message.
  - **Fix:** log out and back in. No config change needed.

- [x] **No low-battery warning**
  - **Finding:** the only warning is the Waybar battery text changing colour at 30% / 15%. In fullscreen, or when you're not looking at the bar, the laptop simply shuts off. Windows and macOS show a popup.
  - **Fix:** a small `battery-alert` script that sends a `normal` notification at 15% and a `critical` one (sticky, shown even in DND) at 7%. It should react to `upower --monitor` events instead of polling, so idle cost is near zero. (`poweralertd` does the same job, but it's AUR-only.)

---

## P1: Usable without memorizing (discoverability)

- [x] **No way to see your shortcuts**
  - **Finding:** `keybinds.conf` has around 115 bindings and none of them are visible anywhere. A forgotten shortcut is a missing feature.
  - **Fix:** `SUPER+/` opens a Fuzzel list of the essential ~20 shortcuts (`Super+Space  Apps`, `Super+Q  Close window`, …). Choosing a line runs that action, like a command palette. It's one static script, reuses Fuzzel, and costs nothing when idle.

- [x] **The bar is display-only; nothing important is clickable**
  - **Finding:** compared with the Windows taskbar or the macOS menu bar:
    - no **Apps / Start** button (the launcher is key-only)
    - no **power** button (`SUPER+x` only)
    - clicking **network** does nothing
    - no **Bluetooth** indicator, although `blueman` and `bluez` are installed and enabled
  - **Fix** in [waybar/config.jsonc](../waybar/config.jsonc), reusing the existing pill styling:
    - `custom/launcher` (far left, single icon) → `app-menu`
    - `bluetooth` module → click opens `blueman-manager`. This uses Waybar's built-in module, so no extra process.
    - `network` → click opens the Wi-Fi picker (next item)
    - `custom/power` (far right, single icon) → `power-menu`

- [x] **No GUI way to join a new Wi-Fi network**
  - **Finding:** NetworkManager is running, but there is no applet and no picker. A new café or office Wi-Fi currently means typing `nmcli`.
  - **Fix:** install `network-manager-applet` and autostart `nm-applet --indicator`. It puts the familiar Wi-Fi menu in the tray (~15 MB RAM, idle when unused). Point Waybar's `network` click at `nm-connection-editor` for advanced settings.

- [x] **Settings are scattered across different apps and keys**
  - **Finding:** sound is `pavucontrol` (bar click), appearance is `nwg-look` (no entry point), Bluetooth is `blueman` (no entry point), power profile is a bar click, and displays are config-file only.
  - **Fix:** `SUPER+i` (same key as Windows) opens a single Fuzzel **Settings** menu: *Wi-Fi · Bluetooth · Sound · Displays · Appearance · Power profile · Night light on/off · Clear clipboard history*. Each entry launches the existing GUI tool, so you only have one shortcut to remember.

- [x] **A new monitor or projector means editing a config file**
  - **Finding:** [monitors.conf](../mango/conf.d/monitors.conf) hard-codes `eDP-1` and `HDMI-A-1`. A meeting-room projector or a different office monitor has no GUI arrangement tool.
  - **Fix:** install `wdisplays` (drag-and-drop monitor layout, like Windows Display Settings) and list it under *Displays* in the Settings menu. Keep `monitors.conf` for your two known screens. Check first that mango 0.18 supports `wlr-output-management`; if it doesn't, skip this item.

---

## P2: Behave the way Windows/macOS hands expect

- [x] **Focus follows the mouse, so typing goes to the wrong window**
  - **Finding:** [behavior.conf](../mango/conf.d/behavior.conf) sets `sloppy_focus=1` and `warp_cursor=1`. Moving the mouse across a window steals keyboard focus, and focusing by keyboard jumps the pointer. Both surprise people coming from Windows or macOS.
  - **Fix:** `sloppy_focus=0` (click to focus) and `warp_cursor=0` (the pointer stays where you left it).

- [x] **Trackpad gestures don't match muscle memory**
  - **Finding:** 3-finger swipe moves focus between windows, which no mainstream desktop does, and it's easy to trigger by accident. Workspace switching needs 4 fingers.
  - **Fix:** make it match macOS and Windows: **3-finger left/right switches workspace, 3-finger up opens overview, 3-finger down closes it.** Remove the 4-finger binds.

- [x] **Region screenshots aren't saved anywhere**
  - **Finding:** `Print` (the screenshot you'll use most) only copies to the clipboard. Copy anything else and the screenshot is gone. Windows and macOS both save the file *and* copy it.
  - **Fix:** in [screenshot](../../.local/bin/screenshot), make `region` save to `~/Pictures/Screenshots` like `full` already does, and keep the clipboard copy.

- [x] **Images open in the browser; there is no image viewer**
  - **Finding:** `image/png` → `brave-origin.desktop`, and no image viewer is installed. (PDF in Brave is fine.)
  - **Fix:** install `loupe` (the standard GNOME image viewer; it matches Nautilus and has no configuration) and set it as the default for `image/*` in the new `mimeapps.list`.

- [x] **Clicking the clock changes its width**
  - **Finding:** `clock` still has `format-alt`. This is the same width-jitter problem v1 fixed for network and battery.
  - **Fix:** remove `format-alt`. The tooltip calendar is enough.

---

## P3: Less to maintain

- [x] **Trim keybinds to a core set**
  - **Finding:** besides the traps above, rarely used binds add noise to the cheat sheet and to `keybinds.conf`:
    - `SUPER+CTRL+1-9` tag-silent (9 binds)
    - `SUPER+ALT+hjkl/arrows` move floating window by 50 px (8 binds; dragging with `SUPER` + left-drag is easier)
    - `SUPER+ALT+[ ]` and `SUPER+SHIFT+[ ]` adjacent-tag moves (4 binds). They also put three unrelated meanings on the `[` key, which is already brightness.
  - **Fix:** delete them. That leaves about 70 binds, and the ones you actually use stay.

- [x] **Remove redundant `tag_rule` lines**
  - **Finding:** [rules.conf](../mango/conf.d/rules.conf) sets `layout_name:tile` on tags 1–9 one by one. `circle_layout=tile` is already the only layout.
  - **Fix:** delete the 9 lines.

- [x] **Theme is frozen; colours are duplicated across files**
  - **Finding:** [tokens.md](tokens.md) documents the palette, but each hex value is copied by hand into ~12 files. That's fine as long as the theme doesn't change. It is a reason **not** to keep tweaking colours.
  - **Fix:** no code change. Treat the look as done; future work goes into behaviour.

---

## Optional (only if you want it)

- **Night light:** `wlsunset` is installed but unused. It's easier on the eyes for late coding. Put it in the Settings menu as an on/off toggle rather than always-on.
- **Clipboard privacy:** `cliphist` keeps everything you copy, including passwords from a password manager. The Settings-menu *Clear clipboard history* entry covers this.

## Deliberately not recommended

No wallpaper engine, no blur or shadows, no animated widgets, no system-stats modules (CPU/RAM graphs), no dock, and no custom notification centre. Each adds something to look at or maintain without making the desktop easier to use.

## Already good (keep as-is)

Idle dim → lock → screen off chain · fullscreen idle-inhibit · DND with bar indicator · OSD for volume/brightness · power-menu confirmation · floating dialogs · media keys work on lock screen · polkit autostart line · consistent fonts across GTK/Qt/browser.
