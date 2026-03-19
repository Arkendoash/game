## GameManager.gd
## Global singleton — owns the game state machine and shared runtime data.

extends Node

signal state_changed(new_state: GameState)

enum GameState {
	MAIN_MENU,
	CHAR_CREATE,
	LOAD_GAME,
	SETTINGS,
	CAMPAIGN,
	COMBAT,
	TOWER,
	CULTIVATE,
	INVENTORY,
	GU_CODEX,
}

var current_state : GameState  = GameState.MAIN_MENU
var new_game_data : Dictionary = {}   # populated by CharCreate screen

func transition_to(new_state: GameState) -> void:
	if new_state == current_state:
		return
	current_state = new_state
	state_changed.emit(new_state)
	SceneManager.load_state(new_state)

func go_new_game()  -> void: transition_to(GameState.CHAR_CREATE)
func go_load_game() -> void: transition_to(GameState.LOAD_GAME)
func go_settings()  -> void: transition_to(GameState.SETTINGS)
func go_campaign()  -> void: transition_to(GameState.CAMPAIGN)

func quit_game() -> void:
	get_tree().quit()
