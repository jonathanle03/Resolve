extends CanvasLayer


## Autoload that fades to black, swaps the scene, and fades back in.


## Emitted when the transition fade in is completed, the same moment as [code]is_active[/code]
## is set to [code]false[/code].[br][br]
##
## Callers should await [code]finished[/code] only if [code]is_active[/code] is [code]true[/code],
## otherwise they would be awaiting until a future transition ends.
signal finished


const FADE_DURATION := 0.5
## The amount of time that the screen is black in between the fade out and fade in.
const TRANSITION_DELAY := 0.5


## [code]is_active[/code] should be treated as read only and is set to true before
## the fade out starts and is set to false when the fade in is completed.[br][br]
##
## Callers should block input when [code]is_active[/code] is true and await [code]finished[/code]
## to delay startups that require player input. A new transition is ignored, not queued,
## while a transition is currently active.
var is_active: bool


var _shader_mat: ShaderMaterial
var _fade_tween: Tween


@onready var _color_rect: ColorRect = %ColorRect


func _ready() -> void:
	visible = false
	assert(_color_rect.material, "Transition shader is not set")
	assert(_color_rect.material is ShaderMaterial, "Transition shader is not set correctly")
	_shader_mat = _color_rect.material as ShaderMaterial


## Fades out the screen to black, loads the next scene from a file path, and fades
## in the screen. Also fades out the music, so scenes will need to play new music.
## Does nothing if a transition is already active. Since scenes change while the screen
## is black, scenes can run their [code]_ready[/code] functions before the player
## can see the scene.
func load_next_scene_from_file(path: String) -> void:
	await _load_next_scene(get_tree().change_scene_to_file.bind(path))


## Same as file path version, but takes a PackedScene instead.
func load_next_scene_from_packed(scene: PackedScene) -> void:
	await _load_next_scene(get_tree().change_scene_to_packed.bind(scene))


func _load_next_scene(scene_change_func: Callable) -> void:
	if is_active:
		return

	visible = true
	# is_active must be set before the first await, otherwise two calls on the same
	# frame would both start a transition.
	is_active = true

	AudioManager.fade_out_music()
	await _fade(true)
	var result: Error = scene_change_func.call()
	assert(result == Error.OK, "Scene change function failed")
	await get_tree().create_timer(TRANSITION_DELAY).timeout
	await _fade(false)

	visible = false
	is_active = false
	finished.emit()


func _fade(fading_out: bool) -> void:
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()

	_fade_tween = create_tween()
	_shader_mat.set_shader_parameter("fading_out", fading_out)
	_shader_mat.set_shader_parameter("progress", 0.0)
	_fade_tween.tween_method(
		func(x: float):
			_shader_mat.set_shader_parameter("progress", x)
	, 0.0, 1.0, FADE_DURATION
	)
	await _fade_tween.finished
