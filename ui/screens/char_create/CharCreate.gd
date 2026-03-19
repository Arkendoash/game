## CharCreate.gd
## Simple character creation: select gender + enter name.

extends Control

# ---------------------------------------------------------------------------
# Node paths
# ---------------------------------------------------------------------------

@onready var _btn_male   : Button   = $Center/Card/GenderSection/GenderRow/BtnMale
@onready var _btn_female : Button   = $Center/Card/GenderSection/GenderRow/BtnFemale
@onready var _name_input : LineEdit = $Center/Card/NameSection/NameInput
@onready var _btn_create : Button   = $Center/Card/BottomRow/BtnCreate
@onready var _btn_back   : Button   = $Center/Card/BottomRow/BtnBack

# ---------------------------------------------------------------------------
# Style constants
# ---------------------------------------------------------------------------

# Unselected button style — dark transparent
const STYLE_DEFAULT := {
	"bg":     Color(0.06, 0.05, 0.10, 1.0),
	"border": Color(0.25, 0.20, 0.12, 1.0),
}
# Male selected style — blue tint
const STYLE_MALE_SEL := {
	"bg":     Color(0.05, 0.10, 0.25, 1.0),
	"border": Color(0.40, 0.65, 1.00, 1.0),
}
# Female selected style — pink tint
const STYLE_FEMALE_SEL := {
	"bg":     Color(0.22, 0.05, 0.14, 1.0),
	"border": Color(1.00, 0.50, 0.75, 1.0),
}

# ---------------------------------------------------------------------------
# State
# ---------------------------------------------------------------------------

var _selected_gender : String = ""   # "male" | "female"

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

func _ready() -> void:
	_apply_button_style(_btn_male,   STYLE_DEFAULT)
	_apply_button_style(_btn_female, STYLE_DEFAULT)

	_btn_male.pressed.connect(_on_male_pressed)
	_btn_female.pressed.connect(_on_female_pressed)
	_btn_create.pressed.connect(_on_create_pressed)
	_btn_back.pressed.connect(_on_back_pressed)

	_play_entrance()

# ---------------------------------------------------------------------------
# Gender selection
# ---------------------------------------------------------------------------

func _on_male_pressed() -> void:
	_selected_gender = "male"
	_apply_button_style(_btn_male,   STYLE_MALE_SEL)
	_apply_button_style(_btn_female, STYLE_DEFAULT)

func _on_female_pressed() -> void:
	_selected_gender = "female"
	_apply_button_style(_btn_female, STYLE_FEMALE_SEL)
	_apply_button_style(_btn_male,   STYLE_DEFAULT)

# ---------------------------------------------------------------------------
# Button styling
# ---------------------------------------------------------------------------

func _apply_button_style(btn: Button, style: Dictionary) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = style["bg"]
	sb.border_color = style["border"]
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left   = 12
	sb.content_margin_right  = 12
	sb.content_margin_top    = 12
	sb.content_margin_bottom = 12
	btn.add_theme_stylebox_override("normal",   sb)
	btn.add_theme_stylebox_override("hover",    sb)
	btn.add_theme_stylebox_override("pressed",  sb)
	btn.add_theme_stylebox_override("focus",    sb)

# ---------------------------------------------------------------------------
# Create character
# ---------------------------------------------------------------------------

func _on_create_pressed() -> void:
	var name_text := _name_input.text.strip_edges()
	if name_text.is_empty() or _selected_gender.is_empty():
		_shake_missing()
		return

	GameManager.new_game_data = {
		"name":   name_text,
		"gender": _selected_gender,
	}
	GameManager.go_campaign()


func _on_back_pressed() -> void:
	GameManager.transition_to(GameManager.GameState.MAIN_MENU)


# Shake hint when user tries to proceed without filling in required fields
func _shake_missing() -> void:
	if _selected_gender.is_empty():
		_shake(_btn_male)
		_shake(_btn_female)
	if _name_input.text.strip_edges().is_empty():
		_shake(_name_input)


func _shake(node: Control) -> void:
	var original_x := node.position.x
	var t := create_tween()
	t.tween_property(node, "position:x", original_x + 8,  0.05)
	t.tween_property(node, "position:x", original_x - 8,  0.05)
	t.tween_property(node, "position:x", original_x + 4,  0.05)
	t.tween_property(node, "position:x", original_x,      0.05)

# ---------------------------------------------------------------------------
# Entrance animation
# ---------------------------------------------------------------------------

func _play_entrance() -> void:
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.5).set_ease(Tween.EASE_OUT)
