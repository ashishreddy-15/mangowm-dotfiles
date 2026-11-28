# UI/UX Audit & Follow-Up Plan

Follow-up polish items identified across the MangoWM setup to align every surface with macOS / Windows / Material Design UI/UX consistency while keeping idle RAM, CPU, and GPU overhead minimal.

---

## 1. Z-Depth Separation on Floating Surfaces (Zero-GPU Cost)

- [x] **Elevate floating overlay borders to `border_muted` (`#4a433b`)**
  - **Finding:** [fuzzel.ini](../fuzzel/fuzzel.ini) and [mako/config](../mako/config) currently use `#332e29` (`1px`) borders — the same tone as unfocused tiled window borders and the docked Waybar bottom hairline. Without blur or drop shadows, floating overlays visually merge into dark terminal/editor windows beneath them.
  - **Fix:** Step floating overlay borders (`fuzzel.ini`, `mako/config`, Waybar `tooltip`) up one tonal step to `#4a433b` while keeping docked/tiled inactive surfaces at `#332e29`.

---

## 2. Waybar Layout Stability, Clipping & State Cues

- [x] **Fix `#workspaces button.active` rounded-pill underline clipping**
  - **Finding:** In [waybar/style.css](../waybar/style.css), `#workspaces button.active` applies `box-shadow: inset 0 -2px #c9b890` inside `border-radius: 6px`, which clips against the rounded corners in GTK3.
  - **Fix:** Replace the inset bottom shadow with a clean tonal pill (`border: 1px solid #4a433b` or tinted active pill fill / `#c9b890` text).

- [x] **Eliminate horizontal width jitter on `pulseaudio` and `network`**
  - **Finding:** In [waybar/config.jsonc](../waybar/config.jsonc), muting audio changes `{volume}%` → `Muted` (shifting neighboring modules left/right), and clicking `network` toggles `format-alt` (`ifname: ip/cidr`) inline, expanding the bar unpredictably.
  - **Fix:** Keep `pulseaudio` muted text width-consistent (`󰖁 {volume}%` dimmed in `#756e65`) and remove inline `format-alt` expansion on `network` (keep SSID/IP cleanly in the tooltip).

- [x] **Add a zero-polling Do Not Disturb indicator & clean up `power-profiles-daemon`**
  - **Finding:** Toggling `SUPER+Alt+n` ([toggle-dnd](../../.local/bin/toggle-dnd)) gives no persistent indicator that notifications are suppressed, and `power-profiles-daemon` displays raw internal `CPU driver` / `Platform driver` strings without a click-to-cycle binding.
  - **Fix:** Add a signal-driven `custom/dnd` module refreshed via `pkill -SIGRTMIN+8 waybar` inside `toggle-dnd` (`0%` idle CPU), simplify the `power-profiles-daemon` tooltip, and keep Waybar's native click-to-cycle profile behavior.

---

## 3. Idle Dim Bug, Fullscreen Safety & Perceptual Brightness

- [x] **Prevent `swayidle` from brightening a dim screen**
  - **Finding:** [autostart.conf](../mango/conf.d/autostart.conf) currently runs `brightnessctl -s set 20%` after 4 minutes — if you are already working at `5%–15%` brightness, idle *increases* screen brightness.
  - **Fix:** Replace the inline command with a small `idle-dim` script that only dims when current brightness exceeds `20%` (or halves current brightness above the `1%` floor).

- [x] **Inhibit idle when a window is fullscreen**
  - **Finding:** [behavior.conf](../mango/conf.d/behavior.conf) sets `idle_inhibit_when_fullscreen=0`, allowing auto-dim/lock/DPMS during fullscreen video playback or calls.
  - **Fix:** Set `idle_inhibit_when_fullscreen=1`.

- [x] **Use finer perceptual brightness steps at low backlight levels**
  - **Finding:** Flat `5%` linear steps in [osd-control](../../.local/bin/osd-control) feel abrupt below `20%` on a laptop backlight.
  - **Fix:** Use `2%` steps below `20%` (and `5%` steps above `20%`), respecting the `1%` minimum floor.

---

## 4. Spatial Alignment, OSD Placement & Power Safety

- [x] **Align Mako `outer-margin` to MangoWM's `6px` outer gap grid**
  - **Finding:** MangoWM outer gaps are `6px` ([appearance.conf](../mango/conf.d/appearance.conf)), while Mako uses `outer-margin=10,12,0,0` ([mako/config](../mako/config)), leaving misaligned edges.
  - **Fix:** Set Mako `outer-margin=6,6,0,0` to align flush with tiled windows.

- [x] **Move `[category=osd]` to `bottom-center`**
  - **Finding:** Top-center OSD overlays (`outer-margin=44,0,0,0`) sit directly over browser tabs and top application toolbars.
  - **Fix:** Anchor `[category=osd]` at `bottom-center` (`outer-margin=0,0,28,0`), matching macOS / GNOME / Windows OSD placement.

- [x] **Add confirmation guard for destructive actions in `power-menu`**
  - **Finding:** Selecting `Reboot` or `Shutdown` in [power-menu](../../.local/bin/power-menu) executes immediately on a single keypress.
  - **Fix:** Prompt a minimal `No / Yes` confirmation step (`Logout`, `Reboot`, `Shutdown`) via `fuzzel-toggle` before calling `mmsg` / `systemctl`.

---

## 5. Input Ergonomics & Floating Window Rules

- [x] **Tune keyboard repeat rate and delay**
  - **Finding:** [input.conf](../mango/conf.d/input.conf) uses stock `repeat_delay=600` and `repeat_rate=25`, which feels sluggish for keyboard-driven navigation and terminal editing.
  - **Fix:** Set `repeat_delay=280` and `repeat_rate=40`.

- [x] **Expand floating `window_rule` coverage**
  - **Finding:** [rules.conf](../mango/conf.d/rules.conf) floats audio/theme tools but lacks common system dialogs and Picture-in-Picture windows.
  - **Fix:** Add `window_rule=is_floating:1,...` rules for polkit agents, `blueman-manager`, `file-roller`, `zenity`, and Picture-in-Picture windows (by `title`).

---

## 6. Cross-Toolkit Cohesion (GTK Accent, Qt, Fontconfig, Swaylock)

- [x] **Override Adwaita blue accents in GTK3 & GTK4**
  - **Finding:** `adw-gtk3-dark` uses default blue (`#3584e4`) highlights and focus rings that clash with the Warm Charcoal & Sand (`#c9b890`) system accent.
  - **Fix:** Add lightweight `gtk-3.0/gtk.css` and `gtk-4.0/gtk.css` `@define-color accent_bg_color` / `accent_fg_color` (`#161412` for WCAG AAA contrast) / `accent_color` overrides.

- [x] **Theme Qt5 & Qt6 apps via `qt5ct` / `qt6ct`**
  - **Finding:** Both `qt5ct` and `qt6ct` are installed, but have no config or `QT_QPA_PLATFORMTHEME` environment variable in MangoWM, leaving Qt apps unstyled.
  - **Fix:** Add `env=QT_QPA_PLATFORMTHEME,qt6ct` in MangoWM and matching Warm Charcoal + `Inter` palette configs for `qt5ct`/`qt6ct`.

- [x] **Add `.config/fontconfig/fonts.conf` system font aliases**
  - **Finding:** Browsers and Electron apps fall back to generic system `sans-serif`/`monospace` aliases instead of `Inter` and `Maple Mono NF`.
  - **Fix:** Add `.config/fontconfig/fonts.conf` mapping `sans-serif` → `Inter`, `monospace` → `Maple Mono NF`, with `Noto Color Emoji` fallback and slight hinting.

- [x] **Polish Swaylock ring interior**
  - **Finding:** [swaylock/config](../swaylock/config) uses semi-transparent `1d1a17e6` over solid `#161412` (`color=161412`), creating an unnecessary subtle alpha blend.
  - **Fix:** Set `inside-*-color=1d1a17ff` for crisp, high-contrast ring states.

---

## 7. Additional UX Fixes Applied

- [x] **Autostart Polkit authentication agent** (`polkit-gnome-authentication-agent-1` in [autostart.conf](../mango/conf.d/autostart.conf)) so privileged GUI operations prompt cleanly instead of silently failing.
- [x] **Enable lockscreen hardware keys** (`bindl=` on `XF86Audio*`, `XF86MonBrightness*`, media keys in [keybinds.conf](../mango/conf.d/keybinds.conf)).
- [x] **Eliminate `battery` width jitter & style `.power-saver`** (removed `format-alt` from `battery` in [waybar/config.jsonc](../waybar/config.jsonc), added `#power-profiles-daemon.power-saver` in `#89aa61` and `window#waybar.empty #window` collapse in [waybar/style.css](../waybar/style.css)).
- [x] **Align Swappy defaults** ([swappy/config](../swappy/config)) with `~/Pictures/Screenshots`, `Inter`, `#c9b890` custom color, and `early_exit=true`.
