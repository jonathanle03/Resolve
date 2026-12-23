class_name SoundButton
extends Button


var _silent_grab := false
var _silent_press := false


func _ready() -> void:
	pressed.connect(_on_button_pressed)
	mouse_entered.connect(_on_button_mouse_entered)
	focus_entered.connect(_on_button_mouse_entered)


func silence_press() -> void:
	_silent_press = true


func focus_silently() -> void:
	_silent_grab = true
	grab_focus.call_deferred()
	await get_tree().process_frame
	_silent_grab = false


func _on_button_pressed() -> void:
	if _silent_press:
		return

	AudioManager.play_audio(AudioManager.CONFIRM_SOUND)


func _on_button_mouse_entered() -> void:
	if _silent_grab:
		return

	AudioManager.play_audio(AudioManager.HOVER_SOUND)
