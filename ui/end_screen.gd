extends Control


@onready var _play_again_button: SoundButton = %PlayAgainButton
@onready var _background: Control = %Background


@export var ending_music: AudioStream


func _ready() -> void:
	_play_again_button.pressed.connect(_on_play_again_button_pressed)
	_play_again_button.focus_silently()
	
	AudioManager.play_music(ending_music)
	
	while (true):
		_background.position = Vector2.ZERO
		var tween := create_tween()
		tween.tween_property(_background, "position:x", -2476.0, 15.0)
		await tween.finished


func _on_play_again_button_pressed() -> void:
	GameState.start_new_game()
