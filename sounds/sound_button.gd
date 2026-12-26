class_name SoundButton
extends Button


## A button that plays hover and confirm sounds, with two silencing options


var _silent_grab := false
var _silent_press := false


func _ready() -> void:
	pressed.connect(_on_button_pressed)
	mouse_entered.connect(_on_button_mouse_entered)
	focus_entered.connect(_on_button_mouse_entered)


## Mutes the confirm sound, used for the back buttons which play a decline sound instead.
## The hover sound still plays.
func silence_press() -> void:
	_silent_press = true


## Grabs focus without playing a hover/focus sound.
func focus_silently() -> void:
	_silent_grab = true
	grab_focus.call_deferred()
	# Wait a frame so grab_focus isn't called after _silent_grab is set to false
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
