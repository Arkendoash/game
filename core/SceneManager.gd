## SceneManager.gd
## Global singleton (autoload) that handles scene loading and transitions.
## Plays a short fade-out → swap scene → fade-in for every screen change.

extends CanvasLayer

# ---------------------------------------------------------------------------
# Scene map — GameState → .tscn path
# ---------------------------------------------------------------------------

const SCENE_MAP: Dictionary = {
	GameManager.GameState.MAIN_MENU:   "res://ui/screens/main_menu/MainMenu.tscn",
	GameManager.GameState.CHAR_CREATE: "res://ui/screens/char_create/CharCreate.tscn",
	GameManager.GameState.LOAD_GAME:   "res://ui/screens/load_game/LoadGame.tscn",
	GameManager.GameState.SETTINGS:    "res://ui/screens/settings/Settings.tscn",
	GameManager.GameState.CAMPAIGN:    "res://ui/screens/campaign/Campaign.tscn",
	GameManager.GameState.COMBAT:      "res://ui/screens/combat/Combat.tscn",
	GameManager.GameState.TOWER:       "res://ui/screens/tower/Tower.tscn",
	GameManager.GameState.CULTIVATE:   "res://ui/screens/cultivate/Cultivate.tscn",
	GameManager.GameState.INVENTORY:   "res://ui/screens/inventory/Inventory.tscn",
	GameManager.GameState.GU_CODEX:    "res://ui/screens/gu_codex/GuCodex.tscn",
}

# ---------------------------------------------------------------------------
# Private
# ---------------------------------------------------------------------------

var _fade: ColorRect
var _tween: Tween

const FADE_DURATION := 0.25


# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

func _ready() -> void:
	layer = 100  # always on top of everything

	# Build the fade overlay in code — no child node needed in the scene
	_fade = ColorRect.new()
	_fade.color = Color(0.016, 0.012, 0.039, 0.0)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)


# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

func load_state(state: GameManager.GameState) -> void:
	var path: String = SCENE_MAP.get(state, "")
	if path.is_empty():
		push_warning("SceneManager: no scene registered for state %d" % state)
		return
	_transition_to(path)


# ---------------------------------------------------------------------------
# Internal
# ---------------------------------------------------------------------------

func _transition_to(scene_path: String) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()

	# Fade out
	_tween.tween_property(_fade, "color:a", 1.0, FADE_DURATION)\
		  .set_ease(Tween.EASE_IN)

	# Swap scene
	_tween.tween_callback(func():
		get_tree().change_scene_to_file(scene_path)
	)

	# Fade in
	_tween.tween_property(_fade, "color:a", 0.0, FADE_DURATION)\
		  .set_ease(Tween.EASE_OUT)
