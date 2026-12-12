extends Control


@onready var _play_again_button: SoundButton = %PlayAgainButton


@export var ending_music: AudioStream


func _ready() -> void:
	_play_again_button.pressed.connect(_on_play_again_button_pressed)
	_play_again_button.focus_silently()
	
	AudioManager.play_music(ending_music)


func _on_play_again_button_pressed() -> void:
	GameState.start_new_game()
