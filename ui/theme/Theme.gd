## Theme.gd
## Central design token store.
## Access from any script: Theme.COLOR_GOLD, Theme.FONT_SIZE_TITLE, etc.
## This is a plain GDScript class — not a Godot Theme resource —
## so tokens are just constants you import or reference statically.

class_name RITheme
extends RefCounted

# ---------------------------------------------------------------------------
# Colour palette
# ---------------------------------------------------------------------------

const COLOR_BG_DEEP     := Color(0.016, 0.012, 0.039, 1.0)   # #04030a
const COLOR_BG_PANEL    := Color(0.059, 0.039, 0.094, 1.0)   # #0f0a18
const COLOR_BORDER      := Color(0.314, 0.235, 0.110, 1.0)   # #503c1c

const COLOR_GOLD        := Color(0.788, 0.659, 0.298, 1.0)   # #c9a84c
const COLOR_GOLD_BRIGHT := Color(0.910, 0.788, 0.416, 1.0)   # #e8c96a
const COLOR_GOLD_DIM    := Color(0.510, 0.392, 0.176, 1.0)   # #82642d

const COLOR_CRIMSON     := Color(0.753, 0.098, 0.169, 1.0)   # #c0192b
const COLOR_BLOOD       := Color(0.478, 0.000, 0.063, 1.0)   # #7a0010

const COLOR_JADE        := Color(0.102, 0.608, 0.541, 1.0)   # #1a9b8a
const COLOR_JADE_BRIGHT := Color(0.149, 0.788, 0.702, 1.0)   # #26c9b3

const COLOR_TEXT        := Color(0.847, 0.800, 0.745, 1.0)   # #d8ccbe
const COLOR_TEXT_DIM    := Color(0.549, 0.486, 0.431, 1.0)   # #8c7c6e
const COLOR_TEXT_MUTED  := Color(0.314, 0.275, 0.353, 1.0)   # #50465a

# Mob tier colours
const COLOR_COMMON      := Color(0.604, 0.690, 0.784, 1.0)
const COLOR_ELITE       := Color(0.788, 0.659, 0.298, 1.0)
const COLOR_BOSS        := Color(0.878, 0.188, 0.314, 1.0)

# ---------------------------------------------------------------------------
# Font sizes
# ---------------------------------------------------------------------------

const FONT_SIZE_TITLE_CN := 64
const FONT_SIZE_TITLE_EN := 20
const FONT_SIZE_SUBTITLE  := 13
const FONT_SIZE_MENU_BTN  := 15
const FONT_SIZE_BODY      := 13
const FONT_SIZE_CAPTION   := 11

# ---------------------------------------------------------------------------
# Spacing
# ---------------------------------------------------------------------------

const MARGIN_SCREEN  := 48
const MARGIN_PANEL   := 32
const GAP_MENU_BTN   := 8
const BTN_HEIGHT     := 52
