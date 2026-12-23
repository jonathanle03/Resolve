extends CanvasLayer


signal finished


const FADE_DURATION := 0.5
const TRANSITION_DELAY := 0.5


var is_active: bool


var _shader_mat: ShaderMaterial
var _fade_tween: Tween


@onready var _color_rect: ColorRect = %ColorRect


func _ready() -> void:
	visible = false
	assert(_color_rect.material, "Transition shader is not set")
	assert(_color_rect.material is ShaderMaterial, "Transition shader is not set correctly")
	_shader_mat = _color_rect.material as ShaderMaterial


func load_next_scene_from_file(path: String) -> void:
	await _load_next_scene(get_tree().change_scene_to_file.bind(path))


func load_next_scene_from_packed(scene: PackedScene) -> void:
	await _load_next_scene(get_tree().change_scene_to_packed.bind(scene))


func _load_next_scene(scene_change_func: Callable) -> void:
	if is_active:
		return

	visible = true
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
