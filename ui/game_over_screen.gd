extends Control


@onready var _retry_battle_button: Button = %RetryBattleButton
@onready var _return_to_title_button: Button = %ReturnToTitleButton


func _ready() -> void:
	_retry_battle_button.pressed.connect(_on_retry_battle_button_pressed)
	_return_to_title_button.pressed.connect(_on_return_to_title_button_pressed)
	_retry_battle_button.mouse_entered.connect(_on_mouse_entered)
	_return_to_title_button.mouse_entered.connect(_on_mouse_entered)
	_retry_battle_button.focus_entered.connect(_on_mouse_entered)
	_return_to_title_button.focus_entered.connect(_on_mouse_entered)
	_retry_battle_button.grab_focus.call_deferred()
	
	AudioManager.play_music(load("uid://deelrbm26oxxf"), -18.0)


func _on_retry_battle_button_pressed() -> void:
	TransitionLayer.load_next_scene_from_file("uid://dsh8y6ogu1sfl")


func _on_return_to_title_button_pressed() -> void:
	TransitionLayer.load_next_scene_from_file("uid://dix75hobg1j0r")


func _on_mouse_entered() -> void:
	AudioManager.play_audio(load("uid://c8ltryiqtxybg"), &"SFX", -6.0)
