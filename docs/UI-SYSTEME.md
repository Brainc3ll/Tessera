# Options UI: fixed values and traps

Read this before touching the options window, the style workshop or a widget. Claude keeps it up to
date when a value changes. Code is the truth: grep the name, then read 30 lines.

## One widget, one builder
- Lists: `Tools.CreateDropdown` (the game's list with its arrows). The style workshop uses the same
  builder through `Tools.TryArrows` / `Tools.ConnectArrows`; without the game template it falls back to
  `Skin.ArrowButton`. Never a private copy.
- Buttons, fields, sliders, images: `ns.Skin.*` (`Options/OptionsSkin.lua`), repainted by `Skin.Paint` / `Skin.Repaint`.
- Boxes that fold: `flow.fold = true`; sign drawn with `Skin.Image(head, "right" / "down", 16, ...)`, never + or -.

## Sizes
- Navigation list: `NAV_W = 176`, line height 32, page icons 32 px shown at 16 (`NAV_ICON`).
- Blocks page: `ENABLED_W = 96`, `HIDE_W = 112`; the block list takes the rest (`math.max(170, FULL_W - ENABLED_W - HIDE_W - 20)`).
- Style workshop: a slider is `w - 36` wide (room for its value text); lists use the same width so the arrows line up.
- Block icons: 64 px `.tga` in `Media/Icons/`, drawn by `tools/make_block_icons.py` (line, line white, color by category in `Core/DrawnIcons.lua`).

## Window looks
- Bronze (default): atlases `heavybronze-frame-basic`, `heavybronze-horz-cornerbracket-TL/BR`; button face `common-dropdown-c-button` (+ `-hover-1`, `-pressed-1`, `-pressedhover-1`, `-disabled`). Palette flag `bronze`.
- Stone and metal: `windowLook = "stone"`. High contrast turns both off.
- Test all three (and `ns.sv.windowLook`) after any widget change; the mock has a bronze scenario.

## Traps we already fell into
- `SetTexture` on a game region keeps the old atlas texcoords: call `SetTexCoord(0, 1, 0, 1)` (cut slider arrow).
- A template texture changes texture, never alpha.
- Layers of the bronze frame need inset 0 (not 8), or the frame looks shifted.
- Sample blocks (style workshop) must set `f.key`, or drawn icons do not follow the Icons choice.
- Lua limits: 200 locals per file, 60 upvalues per function (`tools/check_locals.py` stops at 160 / 50).

## Before a test zip
Run the checklist of the `tessera-ui-polish` skill: critique (what looks off), audit (`mock_run`, `prepush`), polish (long German and Portuguese labels, text twice as big, no mouse), then ask for a cropped screenshot of the exact spot.
