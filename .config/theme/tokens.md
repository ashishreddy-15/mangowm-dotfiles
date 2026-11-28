# Design System Tokens — Neutral Gray

Single source of truth for MangoWM, Waybar, Foot, Rofi, Mako, Swaylock, and GTK.
Surfaces use tonal elevation and `1px`/`2px` hairline borders on a `4px` grid. No blur. Only floating things (menus, notifications, floating dialogs) get a soft drop shadow; tiled windows and the bar stay flat.

## Color Palette

Neutral greys (no colour tint); colour is reserved for the semantic state tokens below.
The accent is light grey, but menu search matches are white and the screenshot pen uses `state_danger`.

| Token            | `#RRGGBB` | `0xRRGGBBAA` (Mango) | `RRGGBBAA` (Swaylock)      | Role                                      |
| ---------------- | --------- | -------------------- | ---------------------------- | ----------------------------------------- |
| `bg_canvas`      | `#161616` | `0x161616ff`         | `161616ff`                   | Root backdrop, terminal bg, bar pill, lockscreen bg |
| `bg_surface`     | `#1c1c1c` | `0x1c1c1cff`         | `1c1c1cff`                   | Launcher, notification, tooltip bg (floating overlays) |
| `bg_elevated`    | `#2e2e2e` | `0x2e2e2eff`         | `2e2e2eff`                   | Active pills, hover states, selection bg  |
| `bg_subtle`      | `#333333` | `0x333333ff`         | `333333ff`                   | Hairline borders, terminal selection bg   |
| `border_subtle`  | `#333333` | `0x333333ff`         | `333333ff`                   | UI hairline border (unfocused windows use `bg_elevated` #2e2e2e) |
| `border_muted`   | `#474747` | `0x474747ff`         | `474747ff`                   | Floating overlay borders (Rofi, Mako, tooltips, active pill), idle lock ring |
| `border_focus`   | `#8d8d8d` | `0x8d8d8dff`         | `8d8d8dff`                   | Focused window border (mid-grey: visible, not glaring) |
| `text_primary`   | `#f0f0f0` | `0xf0f0f0ff`         | `f0f0f0ff`                   | Primary text (WCAG AAA on `bg_surface`)   |
| `text_secondary` | `#a8a8a8` | `0xa8a8a8ff`         | `a8a8a8ff`                   | Window titles, inactive tabs, sublabels   |
| `text_muted`     | `#6f6f6f` | `0x6f6f6fff`         | `6f6f6fff`                   | Placeholders, counters, muted status      |
| `accent`         | `#c6c6c6` | `0xc6c6c6ff`         | `c6c6c6ff`                   | Active focus cue, prompt, match highlight |
| `accent_dim`     | `#8d8d8d` | `0x8d8d8dff`         | `8d8d8dff`                   | Secondary accent highlight                |

### Semantic State Tokens (Reserved Strictly for State Changes)

| Token           | `#RRGGBB` | `0xRRGGBBAA` | `RRGGBBAA` | Usage                                         |
| --------------- | --------- | ------------ | ---------- | --------------------------------------------- |
| `state_ok`      | `#89aa61` | `0x89aa61ff` | `89aa61ff` | Charging, maximized window, lock verifying    |
| `state_warn`    | `#d4a054` | `0xd4a054ff` | `d4a054ff` | Battery warning, caps lock active             |
| `state_danger`  | `#c95d47` | `0xc95d47ff` | `c95d47ff` | Urgent, critical battery, error, disconnected |
| `state_info`    | `#7393b3` | `0x7393b3ff` | `7393b3ff` | Scratchpad window, lock cleared               |
| `state_global`  | `#a87ca0` | `0xa87ca0ff` | `a87ca0ff` | Global/sticky window border                   |
| `state_overlay` | `#5fa38b` | `0x5fa38bff` | `5fa38bff` | Overlay window border                         |

## Typography

- **UI Chrome** (Waybar, Rofi, Mako, Swaylock, GTK): `Inter` (`tnum` enabled in Waybar CSS)
  - Sizes are **whole pixels** (fractional sizes and letter-spacing put glyphs between pixels, which looks blurry):
    Rofi `15px` Medium (11.25pt at fixed 96 DPI) · Waybar `14px` / 500 · Mako `13px` Medium (hierarchy via weight and colour, never `size="92%"`)
  - Shell UI uses **grayscale** smoothing (per-program rule in `fontconfig/fonts.conf`); browser/terminal keep RGB subpixel
- **Terminal / Monospace** (`foot`): `Maple Mono NF` at `11.5pt`

## Spatial & Motion System

- **Grid unit**: `4px` (`6px` window gaps, `12x10` terminal pad, `12,14` toast pad)
- **Corner radius**: `6px` for MangoWM windows, Waybar pills and Mako (`0px` when single window in MangoWM); Rofi menus `12px` with an `8px` selection pill and a hairline under the search field, no row dividers (Spotlight/Raycast-style)
- **Menu icons**: light-grey (`#c6c6c6`) recolours of Adwaita symbolic icons in `.local/share/icons/mango-menu/`, padded to ~60% of row height
- **Borders**: `2px` compositor windows (`0px` when single), `1px` UI surfaces
- **Display scaling**: `1.25` on the 14" `1920x1200` laptop (`eDP-1`, ~162 PPI; 1.5 felt too big), `1.0` on the 27" `2560x1440` (`HDMI-A-1`, ~108 PPI)
- **Animations**: `200ms` open/move, `180ms` tag switch, `140ms` close (`0.16, 1.0, 0.3, 1.0` ease-out; `0.4, 0.0, 1.0, 1.0` ease-in close)
