# Design System Tokens — Neutral Gray

Single source of truth for MangoWM, Waybar, Foot, Rofi, Mako, Swaylock, and GTK.
Surfaces use tonal elevation and `1px`/`2px` hairline borders on a `4px` grid. No blur. Only floating things (menus, notifications, floating dialogs) get a soft drop shadow; tiled windows and the bar stay flat.

## Color Palette

Neutral greys (no colour tint); colour is reserved for the semantic state tokens below.
UI chrome is grey. The one colour accent (default `state_info` blue `#7393b3`) is used only for "you are here": the bar's active workspace, the focused window border and the selected menu row. It can be switched in Settings → Accent colour (`.local/bin/accent`) to teal `#579b9b`, lavender `#9588bf`, slate `#8491a2` or graphite `#9a9a9a`; all sit at 5.6–6.4:1 on `#161616`, and green/amber/red are never accents. Status colours appear only while their state lasts. The screenshot pen uses `state_danger`.

| Token            | `#RRGGBB` | `0xRRGGBBAA` (Mango) | `RRGGBBAA` (Swaylock)      | Role                                      |
| ---------------- | --------- | -------------------- | ---------------------------- | ----------------------------------------- |
| `bg_canvas`      | `#161616` | `0x161616ff`         | `161616ff`                   | Root backdrop, terminal bg, lockscreen bg; the transparent bar shows it |
| `bg_surface`     | `#1c1c1c` | `0x1c1c1cff`         | `1c1c1cff`                   | Launcher, notification, tooltip bg (floating overlays) |
| `bg_elevated`    | `#2e2e2e` | `0x2e2e2eff`         | `2e2e2eff`                   | Hover states, selection bg                |
| `bg_subtle`      | `#333333` | `0x333333ff`         | `333333ff`                   | Hairline borders, terminal selection bg   |
| `border_subtle`  | `#333333` | `0x333333ff`         | `333333ff`                   | UI hairline border (unfocused windows use `bg_elevated` #2e2e2e) |
| `border_muted`   | `#474747` | `0x474747ff`         | `474747ff`                   | Floating overlay borders (Rofi, Mako, tooltips), idle lock ring |
| `border_focus`   | `#7393b3` | `0x7393b3ff`         | `7393b3ff`                   | Focused window border (= `state_info`, the accent) |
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
| `state_info`    | `#7393b3` | `0x7393b3ff` | `7393b3ff` | The accent: active workspace, focused window and scratchpad border, selected menu row (18% tint), lock cleared |
| `state_global`  | `#a87ca0` | `0xa87ca0ff` | `a87ca0ff` | Global/sticky window border                   |
| `state_overlay` | `#5fa38b` | `0x5fa38bff` | `5fa38bff` | Overlay window border                         |

### Reading Surfaces (Terminal & Editor)

Where you read for hours (foot, Neovim `colors/mono.lua`, zsh colours) the text is softer than the UI's `text_primary`
and the ANSI colours are muted: each keeps its desktop hue above, with less saturation, at even brightness on
`bg_canvas` (regular 6.5:1, bright 8.5:1). Status colours in the UI (bar, notifications) stay vivid on purpose.

| Token          | Value     | Contrast on `#161616` | Usage                                              |
| -------------- | --------- | --------------------- | -------------------------------------------------- |
| `read_text`    | `#c8c8c8` | 10.8:1                | Terminal foreground, Neovim `Normal`               |
| `read_bright`  | `#e0e0e0` | 13.7:1                | Neovim functions (bold)                            |
| `read_dim`     | `#808080` | 4.6:1                 | ANSI bright black (dim terminal text)              |

| ANSI     | Regular   | Bright    | From            |
| -------- | --------- | --------- | --------------- |
| red      | `#cb8c7f` | `#d7a79d` | `state_danger`  |
| green    | `#89a46a` | `#a4b98c` | `state_ok`      |
| yellow   | `#b79665` | `#c8ae89` | `state_warn`    |
| blue     | `#849eb7` | `#a1b4c8` | `state_info`    |
| magenta  | `#b391ac` | `#c4abc0` | `state_global`  |
| cyan     | `#73a694` | `#93baad` | `state_overlay` |

Neovim keeps its own six muted code hues (keyword, type, field, string, constant, annotation; about 7:1 each) and
uses `state_danger` / `state_warn` for diagnostics.

## Typography

- **UI Chrome** (Waybar, Rofi, Mako, Swaylock, GTK): `Inter` (`tnum` enabled in Waybar CSS)
  - Sizes are **whole pixels** (fractional sizes and letter-spacing put glyphs between pixels, which looks blurry):
    Rofi `15px` Medium (11.25pt at fixed 96 DPI) · Waybar `14px` / 500 · Mako `13px` Medium (hierarchy via weight and colour, never `size="92%"`)
  - Shell UI uses **grayscale** smoothing (per-program rule in `fontconfig/fonts.conf`); browser/terminal keep RGB subpixel
- **Terminal / Monospace** (`foot`): `Maple Mono NF` at `11.5pt`

## Spatial & Motion System

- **Grid unit**: `4px` (`6px` window gaps, `12x10` terminal pad, `12,14` toast pad)
- **Corner radius**: `6px` for MangoWM windows, Waybar hover highlights and Mako (`0px` when single window in MangoWM); Rofi menus `12px` with an `8px` selection pill and a hairline under the search field, no row dividers (Spotlight/Raycast-style)
- **Menu icons**: light-grey (`#c6c6c6`) recolours of Adwaita symbolic icons in `.local/share/icons/mango-menu/`, padded to ~60% of row height
- **Borders**: `2px` compositor windows (`0px` when single), `1px` UI surfaces
- **Display scaling**: `1.25` on the 14" `1920x1200` laptop (`eDP-1`, ~162 PPI; 1.5 felt too big), `1.0` on the 27" `2560x1440` (`HDMI-A-1`, ~108 PPI)
- **Animations**: `200ms` open/move, `180ms` tag switch, `140ms` close (`0.16, 1.0, 0.3, 1.0` ease-out; `0.4, 0.0, 1.0, 1.0` ease-in close)
