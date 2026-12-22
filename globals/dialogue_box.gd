extends CanvasLayer


signal line_advanced


@onready var _label: Label = %Label
@onready var _audio_stream_player: AudioStreamPlayer = %AudioStreamPlayer


const CHARS_PER_SECOND := 30.0


var is_active := false


var _line_tween: Tween
var _line_finished := false


func _ready() -> void:
	visible = false


func _input(event: InputEvent) -> void:
	if TransitionLayer.is_active:
		return
	
	if event.is_action_pressed("interact") and not event.is_echo() and is_active:
		if _line_finished:
			line_advanced.emit()
		else:
			_line_tween.kill()
			_label.visible_ratio = 1.0
			_line_finished = true
		get_viewport().set_input_as_handled()


func show_dialogue(lines: Array[String]) -> void:
	if is_active or TransitionLayer.is_active:
		return
	
	is_active = true
	visible = true
	
	for line in lines:
		show_line(line)
		await line_advanced
	
	is_active = false
	visible = false


func show_line(line: String) -> void:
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
			if x > 0 and x % 3 == 0 and _label.text[x - 1] != " ":
				_audio_stream_player.play()
	, 0, total_chars, duration
	)
	_line_tween.tween_callback(
		func() -> void:
			_line_finished = true
	)
