extends Control


@onready var _play_button: SoundButton = %PlayButton


@export var title_music: AudioStream


func _ready() -> void:
	_play_button.pressed.connect(_on_play_button_pressed)
	_play_button.focus_silently()
	
	AudioManager.play_music(title_music)


func _on_play_button_pressed() -> void:
	GameState.start_new_game()
