## MainMenu.gd
## Controller for the Main Menu screen.

extends Control

@onready var _btn_new_game  : Button = $Center/VBox/BtnNewGame
@onready var _btn_load_game : Button = $Center/VBox/BtnLoadGame
@onready var _btn_settings  : Button = $Center/VBox/BtnSettings
@onready var _btn_quit      : Button = $Center/VBox/BtnQuit
@onready var _title         : Label  = $Center/VBox/Title
@onready var _label_version : Label  = $LabelVersion

func _ready() -> void:
	_label_version.text = "v" + ProjectSettings.get_setting("application/config/version", "0.1.0")
	_btn_new_game.pressed.connect(GameManager.go_new_game)
	_btn_load_game.pressed.connect(GameManager.go_load_game)
	_btn_settings.pressed.connect(GameManager.go_settings)
	_btn_quit.pressed.connect(GameManager.quit_game)
	_btn_load_game.disabled = not SaveManager.has_any_save()
	_play_entrance_animation()

func _play_entrance_animation() -> void:
	# Fade the whole screen in
	modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.6).set_ease(Tween.EASE_OUT)

	# Gently pulse the title
	var glow := create_tween().set_loops()
	glow.tween_property(_title, "modulate:a", 0.7, 2.0).set_ease(Tween.EASE_IN_OUT)
	glow.tween_property(_title, "modulate:a", 1.0, 2.0).set_ease(Tween.EASE_IN_OUT)
