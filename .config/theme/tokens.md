# Design System Tokens — Ink

Single source of truth for MangoWM, Waybar, Foot, Rofi, Mako, Swaylock, and GTK.
Surfaces use tonal elevation and `1px`/`2px` hairline borders on a `4px` grid. No blur. Only floating things (menus, notifications, floating dialogs) get a soft drop shadow; tiled windows and the bar stay flat.

## Color Palette

**Ink** is modelled on Linear's dark theme; the values were taken from linear.app's own stylesheet (2026-11-29). It replaced
"Neutral Gray" (`#161616` canvas, `#1c1c1c` surfaces), whose flat mid-dark greys and dusty hues read as dated. A
near-black canvas, panels one step lighter and lit from the top, white-alpha hairlines, and text in four cool greys.

UI chrome is grey; colour is reserved for the accent and the state tokens below. The one colour accent (default indigo
`#6f7bbc`) is used only for "you are here": the bar's active workspace, the focused window border and the menus' text
cursor. It can be switched in Settings → Accent colour (`.local/bin/accent`) to blue `#4f84ba`, teal `#0d9298`,
violet `#8e70b0` or graphite `#808080`. All five are one family: the same OKLCH lightness and chroma (L 0.60, C 0.10;
4.8–5.3:1 on `#08090a`, above the 3:1 minimum for markers) with hues spaced around the wheel. Deep rather than light,
like Linear's indigo, so a marker never outshouts the text. Green/amber/red are never accents. Status colours appear only while their state lasts. The
screenshot pen uses `state_danger`.

| Token             | `#RRGGBB` | Linear token          | Role                                                                 |
| ----------------- | --------- | --------------------- | -------------------------------------------------------------------- |
| `bg_canvas`       | `#08090a` | `bg-primary`          | Desktop (mango `root_color`), terminal and editor bg, lock screen, login; the transparent bar shows it |
| `bg_surface`      | `#0f1011` | `bg-panel`            | Menus, notifications, tooltips, jump letters (floating overlays)     |
| `bg_surface_top`  | `#151618` | —                     | Top of the menus' vertical gradient (`#151618` → `#0f1011`)          |
| `bg_elevated`     | `#232326` | `bg-tertiary`         | Hover and selection bg in GTK/Qt and the terminal, unfocused window border |
| `bg_selected`     | white 5%  | `bg-translucent`      | Selected menu row                                                    |
| `border_hairline` | white 8%  | `border-translucent-strong` | Menu frame and dividers (where alpha works)                    |
| `border_subtle`   | `#23252a` | `border-primary`      | Solid hairline where alpha doesn't work (terminal selection, fzf)    |
| `border_muted`    | `#2a2b30` | —                     | Solid overlay borders: notifications, tooltips, jump letters, login box |
| `border_focus`    | `#6f7bbc` | —                     | Focused window border (= the accent)                                 |
| `text_primary`    | `#f7f8f8` | `text-primary`        | Titles, the selected menu row, typed text, bar text                  |
| `text_secondary`  | `#d0d6e0` | `text-secondary`      | Menu item names, notification body, key glyphs in hints, GTK selection |
| `text_tertiary`   | `#8a8f98` | `text-tertiary`       | Descriptions (Regular weight), icons, bar date, inactive window titles |
| `text_quaternary` | `#62666d` | `text-quaternary`     | Placeholders, key hints, empty workspaces                            |

GTK3/GTK4 apps (adw-gtk3-dark, libadwaita) get the same surfaces through `.config/gtk-{3,4}.0/gtk.css`: window and
header bar `bg_surface`, content `bg_canvas`, sidebar `#0b0c0d`, popovers and dialogs `bg_surface_top`, selection
`text_secondary` with `bg_canvas` text. One colour sits outside the palette: mango draws the Alt+Tab switcher panel in a
hard-coded `0x17171ceb`, and the title bar under it copies that value so the two read as one piece.

Menu icons are [Lucide](https://lucide.dev) (ISC licence, `.local/share/icons/mango-menu/LICENSE-lucide`), 1.75 px
strokes in `text_tertiary`; the accent swatches are plain colour dots.

### Semantic State Tokens (Reserved Strictly for State Changes)

| Token           | `#RRGGBB` | `0xRRGGBBAA` | `RRGGBBAA` | Usage                                         |
| --------------- | --------- | ------------ | ---------- | --------------------------------------------- |
| `state_ok`      | `#5ab66b` | `0x5ab66bff` | `5ab66bff` | Charging, camera in use, maximized window, lock verifying |
| `state_warn`    | `#e7a64c` | `0xe7a64cff` | `e7a64cff` | Battery warning, microphone in use, caps lock active |
| `state_danger`  | `#dc5e59` | `0xdc5e59ff` | `dc5e59ff` | Urgent, critical battery, error, recording, disconnected |
| `state_info`    | `#6f7bbc` | `0x6f7bbcff` | `6f7bbcff` | The accent: active workspace, focused window and scratchpad border, menu cursor, lock cleared |
| `state_global`  | `#a87ca0` | `0xa87ca0ff` | `a87ca0ff` | Global/sticky window border                   |
| `state_overlay` | `#5fa38b` | `0x5fa38bff` | `5fa38bff` | Overlay window border                         |

### Reading Surfaces (Terminal & Editor)

Where you read for hours (foot, Neovim `colors/mono.lua`, zsh colours) the background follows `bg_canvas`, but the
text is softer than the UI's `text_primary` and the ANSI colours are muted (unchanged from Neutral Gray, tuned for reading): each keeps its desktop hue above, with less saturation, at even brightness on
`#161616` (regular 6.5:1, bright 8.5:1; a little higher on `#08090a`). Status colours in the UI (bar, notifications) stay vivid on purpose.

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

- **UI Chrome** (Waybar, Rofi, Mako, Swaylock, GTK): `Inter` (`tnum` enabled in Waybar CSS); GTK and Qt apps use `Inter 11`
  - Sizes are **whole pixels** (fractional sizes and letter-spacing put glyphs between pixels, which looks blurry):
    Rofi `14px` Medium names and `12px` Regular descriptions (fixed 96 DPI) · Waybar `15px` / 500 (14 px on the external monitor) · Mako `13px` Medium (hierarchy via weight and colour, never `size="92%"`)
  - Shell UI uses **grayscale** smoothing (per-program rule in `fontconfig/fonts.conf`); browser/terminal keep RGB subpixel
- **Terminal / Monospace** (`foot`): `Maple Mono NF` at `11.5pt`

## Spatial & Motion System

- **Grid unit**: `4px` (`6px` window gaps, `12x10` terminal pad, `12,14` toast pad)
- **Corner radius**: one small scale, by role (crisp, barely eased corners; 12px was tried and read as too round):
  - `6px` for every surface: windows (square when a window is alone on its workspace), menus, notifications, the
    volume/brightness popup, bar tooltips
  - `4px` for things inside a surface: menu rows, bar hover highlights, overview jump letters
  - `2px` for small details: notification icons
  - Exceptions: the bar's active-workspace brackets are straight lines (`0`); mango draws the Alt+Tab switcher square,
    so its title bar is square too
- **Menus**: a 64px search field (no magnifier) with a hairline under it, no row dividers (Linear-style)
- **Menu icons**: Lucide line icons in `#8a8f98` (`.local/share/icons/mango-menu/`), 18px in Settings and Power
- **Borders**: `2px` compositor windows (`0px` when single), `1px` UI surfaces
- **Display scaling**: `1.25` on the 14" `1920x1200` laptop (`eDP-1`, ~162 PPI; 1.5 felt too big), `1.0` on the 27" `2560x1440` (`HDMI-A-1`, ~108 PPI)
- **Animations**: `200ms` open/move, `180ms` tag switch, `140ms` close (`0.16, 1.0, 0.3, 1.0` ease-out; `0.4, 0.0, 1.0, 1.0` ease-in close)
