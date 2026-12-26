extends CanvasLayer


## A [code]CanvasLayer[/code] autoload that displays NPC and event dialogue with a
## talking blip sound effect.


signal _line_advanced


const CHARS_PER_SECOND := 30.0


## [code]is_active[/code] should be treated as read only and is set to true right
## before the first line of dialogue is shown and is set to false after the last line
## of dialogue is dismissed. The player reads it to block movement and interaction.
var is_active := false


var _line_tween: Tween
var _line_finished := false


@onready var _label: Label = %Label
@onready var _audio_stream_player: AudioStreamPlayer = %AudioStreamPlayer


func _ready() -> void:
	visible = false


# Chose `_input` to prevent propagating interact events to the player, which would
# cause the press that would dismiss the last line of dialogue to also reach the player's
# `_unhandled_input` and start the dialogue again.
func _input(event: InputEvent) -> void:
	if TransitionLayer.is_active:
		return

	if event.is_action_pressed("interact") and not event.is_echo() and is_active:
		if _line_finished:
			_line_advanced.emit()
		else:
			_line_tween.kill()
			_label.visible_ratio = 1.0
			_line_finished = true
		get_viewport().set_input_as_handled()


## Displays dialogue line by line, advancing on interact press.[br][br]
##
## When the interact event is pressed while a line is still revealing, the line becomes
## fully revealed. When the interact event is pressed while a line is fully revealed,
## advances to the next line. Callers should await this function before running subsequent
## code. Returns immediately if a transition or dialogue is currently active. Callers
## should guard against this by awaiting the transition to finish or checking if dialogue
## is active.
func show_dialogue(lines: Array[String]) -> void:
	if is_active or TransitionLayer.is_active:
		return

	is_active = true
	visible = true

	for line in lines:
		_show_line(line)
		await _line_advanced

	is_active = false
	visible = false


func _show_line(line: String) -> void:
	_label.visible_characters = 0
	_label.text = line
	_line_finished = false
	var total_chars := _label.get_total_character_count()
	var duration := total_chars / CHARS_PER_SECOND

	if _line_tween and _line_tween.is_valid():
		_line_tween.kill()

	_line_tween = create_tween()
	_line_tween.tween_method(
		func(x: int) -> void:
			_label.visible_characters = x
			# Play a talking blip sound effect every third character, skipping spaces.
			if x > 0 and x % 3 == 0 and _label.text[x - 1] != " ":
				_audio_stream_player.play()
	, 0, total_chars, duration
	)
	_line_tween.tween_callback(
		func() -> void:
			_line_finished = true
	)
