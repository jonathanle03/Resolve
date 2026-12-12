extends Control


@onready var _play_again_button: Button = %PlayAgainButton


func _ready() -> void:
	_play_again_button.pressed.connect(_on_play_again_button_pressed)
	_play_again_button.mouse_entered.connect(_on_mouse_entered)
	_play_again_button.focus_entered.connect(_on_mouse_entered)
	_play_again_button.grab_focus.call_deferred()
	
	AudioManager.play_music(load("uid://dpb7k2g4swg2f"), -18.0)


func _on_play_again_button_pressed() -> void:
	GameState.start_new_game()


func _on_mouse_entered() -> void:
	AudioManager.play_audio(load("uid://c8ltryiqtxybg"), &"SFX", -6.0)
