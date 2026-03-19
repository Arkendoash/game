## CharCreate.gd
## Character creation screen.
## Left: video preview. Right: style icons. Bottom: name input.

extends Control

# ---------------------------------------------------------------------------
# Node paths
# ---------------------------------------------------------------------------

@onready var _video_player  : VideoStreamPlayer = $Layout/MainRow/Left/VideoPlayer
@onready var _label_path    : Label             = $Layout/MainRow/Left/InfoOverlay/InfoVBox/LabelPath
@onready var _label_desc    : Label             = $Layout/MainRow/Left/InfoOverlay/InfoVBox/LabelDesc
@onready var _male_grid     : GridContainer     = $Layout/MainRow/Right/Scroll/ScrollVBox/InnerVBox/MaleSection/MaleGrid
@onready var _female_grid   : GridContainer     = $Layout/MainRow/Right/Scroll/ScrollVBox/InnerVBox/FemaleSection/FemaleGrid
@onready var _name_input    : LineEdit          = $Bottom/NameBar/NameInput
@onready var _btn_create    : Button            = $Bottom/BtnCreate
@onready var _btn_back      : Button            = $Bottom/BtnBack
@onready var _label_title   : Label             = $Layout/MainRow/Left/InfoOverlay/InfoVBox/LabelTitle

# ---------------------------------------------------------------------------
# Styles — each has a video path placeholder
# ---------------------------------------------------------------------------

const MALE_STYLES := [
	{
		"symbol":  "☯",
		"label":   "Demon Path",
		"path":    "Demon Venerable Path",
		"desc":    "Blood & time Gu. Cold, calculating, utterly ruthless.",
		"video":   "res://assets/videos/male_demon.ogv",
		"bg":      Color(0.20, 0.02, 0.02, 1.0),
		"sym_col": Color(1.00, 0.20, 0.20, 1.0),
		"accent":  Color(0.55, 0.05, 0.05, 1.0),
	},
	{
		"symbol":  "⛰",
		"label":   "Strength Path",
		"path":    "Iron Flesh Strength Path",
		"desc":    "Body tempering and raw force. Immovable as a mountain.",
		"video":   "res://assets/videos/male_strength.ogv",
		"bg":      Color(0.18, 0.10, 0.02, 1.0),
		"sym_col": Color(0.90, 0.65, 0.20, 1.0),
		"accent":  Color(0.55, 0.35, 0.10, 1.0),
	},
	{
		"symbol":  "⚡",
		"label":   "Sword Path",
		"path":    "Lightning Sword Path",
		"desc":    "Unmatched sword speed. Strike before thought forms.",
		"video":   "res://assets/videos/male_sword.ogv",
		"bg":      Color(0.02, 0.08, 0.22, 1.0),
		"sym_col": Color(0.40, 0.80, 1.00, 1.0),
		"accent":  Color(0.20, 0.50, 0.90, 1.0),
	},
	{
		"symbol":  "🐺",
		"label":   "Enslave Path",
		"path":    "Wolf Enslavement Path",
		"desc":    "Command beast armies. Strength through domination.",
		"video":   "res://assets/videos/male_enslave.ogv",
		"bg":      Color(0.04, 0.12, 0.04, 1.0),
		"sym_col": Color(0.30, 0.80, 0.30, 1.0),
		"accent":  Color(0.15, 0.45, 0.15, 1.0),
	},
]

const FEMALE_STYLES := [
	{
		"symbol":  "🌸",
		"label":   "Illusion Path",
		"path":    "Flower Charm Path",
		"desc":    "Wisdom and illusion Gu. Bend reality and minds alike.",
		"video":   "res://assets/videos/female_illusion.ogv",
		"bg":      Color(0.20, 0.05, 0.18, 1.0),
		"sym_col": Color(1.00, 0.55, 0.85, 1.0),
		"accent":  Color(0.70, 0.30, 0.60, 1.0),
	},
	{
		"symbol":  "✦",
		"label":   "Healing Path",
		"path":    "Life Force Path",
		"desc":    "Life Gu mastery. Sustain allies, drain enemies.",
		"video":   "res://assets/videos/female_healing.ogv",
		"bg":      Color(0.02, 0.18, 0.10, 1.0),
		"sym_col": Color(0.40, 1.00, 0.70, 1.0),
		"accent":  Color(0.20, 0.65, 0.45, 1.0),
	},
	{
		"symbol":  "❄",
		"label":   "Frost Path",
		"path":    "Ice Jade Defensive Path",
		"desc":    "Unbreakable ice defenses. Counter with frozen fury.",
		"video":   "res://assets/videos/female_frost.ogv",
		"bg":      Color(0.04, 0.12, 0.22, 1.0),
		"sym_col": Color(0.75, 0.95, 1.00, 1.0),
		"accent":  Color(0.50, 0.80, 0.95, 1.0),
	},
	{
		"symbol":  "🌀",
		"label":   "Wind Path",
		"path":    "Jade Sparrow Wind Path",
		"desc":    "Unmatched evasion and speed. Strike and vanish.",
		"video":   "res://assets/videos/female_wind.ogv",
		"bg":      Color(0.18, 0.16, 0.02, 1.0),
		"sym_col": Color(1.00, 0.95, 0.40, 1.0),
		"accent":  Color(0.75, 0.70, 0.20, 1.0),
	},
]

# ---------------------------------------------------------------------------
# State
# ---------------------------------------------------------------------------

var _selected_gender : String = ""
var _selected_index  : int    = -1
var _all_panels      : Array  = []
var _video_timer     : SceneTreeTimer = null

const COLOR_BORDER_DEFAULT  := Color(0.25, 0.10, 0.10, 1.0)
const COLOR_BORDER_SELECTED := Color(0.788, 0.659, 0.298, 1.0)
const COLOR_BG_DEFAULT      := Color(0.10, 0.03, 0.03, 1.0)

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

func _ready() -> void:
	_build_icons("male",   MALE_STYLES,   _male_grid)
	_build_icons("female", FEMALE_STYLES, _female_grid)
	_btn_create.pressed.connect(_on_create_pressed)
	_btn_back.pressed.connect(_on_back_pressed)
	_play_entrance()


# ---------------------------------------------------------------------------
# Icon builder
# ---------------------------------------------------------------------------

func _build_icons(gender: String, styles: Array, grid: GridContainer) -> void:
	for i in styles.size():
		var panel := _make_icon(gender, i, styles[i])
		grid.add_child(panel)
		_all_panels.append({"panel": panel, "gender": gender, "index": i})


func _make_icon(gender: String, index: int, style: Dictionary) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(120, 140)
	_style_panel(panel, false, style)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	# Symbol background
	var rect := ColorRect.new()
	rect.custom_minimum_size   = Vector2(80, 90)
	rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rect.color                 = style["bg"]
	rect.mouse_filter          = Control.MOUSE_FILTER_IGNORE

	# Accent glow
	var glow := ColorRect.new()
	glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	glow.color        = Color(style["accent"].r, style["accent"].g, style["accent"].b, 0.18)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.add_child(glow)

	# Symbol
	var sym := Label.new()
	sym.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sym.text                 = style["symbol"]
	sym.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sym.vertical_alignment   = VERTICAL_ALIGNMENT_CENTER
	sym.add_theme_font_size_override("font_size", 36)
	sym.add_theme_color_override("font_color", style["sym_col"])
	sym.mouse_filter         = Control.MOUSE_FILTER_IGNORE
	rect.add_child(sym)
	vbox.add_child(rect)

	# Label
	var lbl := Label.new()
	lbl.text                 = style["label"]
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", Color(0.788, 0.659, 0.298, 1))
	lbl.autowrap_mode        = TextServer.AUTOWRAP_WORD
	lbl.mouse_filter         = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(lbl)

	# Click overlay
	var btn := Button.new()
	btn.flat = true
	btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	btn.add_theme_stylebox_override("normal",  StyleBoxEmpty.new())
	btn.add_theme_stylebox_override("hover",   StyleBoxEmpty.new())
	btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	btn.add_theme_stylebox_override("focus",   StyleBoxEmpty.new())
	btn.pressed.connect(_on_icon_pressed.bind(panel, gender, index, style))
	panel.add_child(btn)

	return panel


func _style_panel(panel: PanelContainer, selected: bool, style: Dictionary) -> void:
	var sb             := StyleBoxFlat.new()
	sb.bg_color         = style["bg"] if selected else COLOR_BG_DEFAULT
	sb.border_color     = COLOR_BORDER_SELECTED if selected else COLOR_BORDER_DEFAULT
	sb.set_border_width_all(2 if selected else 1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left   = 4
	sb.content_margin_right  = 4
	sb.content_margin_top    = 6
	sb.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", sb)


# ---------------------------------------------------------------------------
# Video playback
# ---------------------------------------------------------------------------

func _play_video(path: String) -> void:
	# Stop any running video
	_video_player.stop()

	# Check if the file exists — if not show placeholder
	if not FileAccess.file_exists(path):
		_show_video_placeholder()
		return

	var stream := VideoStreamTheora.new()
	stream.file = path
	_video_player.stream    = stream
	_video_player.modulate  = Color(1, 1, 1, 1)
	_video_player.play()

	# Stop after 5 seconds and loop back
	if _video_timer:
		_video_timer = null
	_video_timer = get_tree().create_timer(5.0)
	_video_timer.timeout.connect(func():
		_video_player.stop()
		_video_player.play()   # loop
	)


func _show_video_placeholder() -> void:
	# Tween the placeholder panel to the accent color of selected style
	_video_player.modulate = Color(0.3, 0.05, 0.05, 1.0)


# ---------------------------------------------------------------------------
# Input handlers
# ---------------------------------------------------------------------------

func _on_icon_pressed(panel: PanelContainer, gender: String, index: int, style: Dictionary) -> void:
	# Deselect all
	for entry in _all_panels:
		var styles := MALE_STYLES if entry["gender"] == "male" else FEMALE_STYLES
		_style_panel(entry["panel"], false, styles[entry["index"]])

	# Select this
	_selected_gender = gender
	_selected_index  = index
	_style_panel(panel, true, style)

	# Play video
	_play_video(style["video"])

	# Update labels
	_label_title.text = style["path"]
	_label_path.text  = style["label"]
	_label_desc.text  = style["desc"]

	# Suggest name
	if _name_input.text.is_empty():
		_name_input.placeholder_text = style["path"].split(" ")[0] + " Cultivator"


func _on_create_pressed() -> void:
	var final_name := _name_input.text.strip_edges()
	if final_name.is_empty():
		final_name = _name_input.placeholder_text
	if final_name.is_empty():
		final_name = "Cultivator"

	GameManager.new_game_data = {
		"name":   final_name,
		"gender": _selected_gender if not _selected_gender.is_empty() else "male",
		"index":  _selected_index,
		"path":   _label_title.text,
	}
	GameManager.go_campaign()


func _on_back_pressed() -> void:
	GameManager.transition_to(GameManager.GameState.MAIN_MENU)


# ---------------------------------------------------------------------------
# Entrance
# ---------------------------------------------------------------------------

func _play_entrance() -> void:
	modulate.a = 0.0
	var tween  := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.5).set_ease(Tween.EASE_OUT)
