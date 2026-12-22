extends Control

@onready var _label: Label = %Label
@onready var _buttons_container: VBoxContainer = %ButtonsContainer
@onready var _retry_battle_button: SoundButton = %RetryBattleButton
@onready var _return_to_title_button: SoundButton = %ReturnToTitleButton


@export var game_over_music: AudioStream


func _ready() -> void:
	_retry_battle_button.pressed.connect(_on_retry_battle_button_pressed)
	_return_to_title_button.pressed.connect(_on_return_to_title_button_pressed)
	_retry_battle_button.focus_silently()
	
	AudioManager.play_music(game_over_music)
	
	_label.modulate.a = 0.0
	_buttons_container.modulate.a = 0.0
	for button in _buttons_container.get_children():
		button.disabled = true
	
	if TransitionLayer.is_active:
		await TransitionLayer.finished
	
	var label_tween := create_tween()
	label_tween.tween_property(_label, "modulate:a", 1.0, 1.0)
	await label_tween.finished
	var buttons_tween := create_tween()
	buttons_tween.tween_property(_buttons_container, "modulate:a", 1.0, 1.0)
	await buttons_tween.finished
	for button in _buttons_container.get_children():
		button.disabled = false


func _on_retry_battle_button_pressed() -> void:
	TransitionLayer.load_next_scene_from_file(GameState.BATTLE_SCENE)


func _on_return_to_title_button_pressed() -> void:
	TransitionLayer.load_next_scene_from_file(GameState.TITLE_SCENE)
