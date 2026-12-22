class_name SoundButton
extends Button


var silent_grab := false
var silent_press := false


func _ready() -> void:
	pressed.connect(_on_button_pressed)
	mouse_entered.connect(_on_button_mouse_entered)
	focus_entered.connect(_on_button_mouse_entered)


func silence_press() -> void:
	silent_press = true


func focus_silently() -> void:
	silent_grab = true
	grab_focus.call_deferred()
	await get_tree().process_frame
	silent_grab = false


func _on_button_pressed() -> void:
	if silent_press:
		return
	
	AudioManager.play_audio(AudioManager.CONFIRM_SOUND)


func _on_button_mouse_entered() -> void:
	if silent_grab:
		return
	
	AudioManager.play_audio(AudioManager.HOVER_SOUND)
