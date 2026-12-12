extends CanvasLayer


signal finished


@onready var _color_rect: ColorRect = %ColorRect


var is_active: bool


var _shader_mat: ShaderMaterial
var _fade_out_tween: Tween
var _fade_in_tween: Tween


func _ready() -> void:
	visible = false
	assert(_color_rect.material, "Transition shader is not set")
	assert(_color_rect.material is ShaderMaterial, "Transition shader is not set correctly")
	_shader_mat = _color_rect.material as ShaderMaterial


func load_next_scene_from_file(path: String) -> void:
	if is_active:
		return
	
	AudioManager.fade_out_music()
	await _fade_out()
	
	get_tree().change_scene_to_file(path)
	await get_tree().create_timer(0.5).timeout
	
	await _fade_in()


func load_next_scene_from_packed(scene: PackedScene) -> void:
	if is_active:
		return
	
	AudioManager.fade_out_music()
	await _fade_out()
	
	get_tree().change_scene_to_packed(scene)
	await get_tree().create_timer(0.5).timeout
	
	await _fade_in()


func _fade_out() -> void:
	visible = true
	is_active = true
	
	if _fade_out_tween and _fade_out_tween.is_valid():
		_fade_out_tween.kill()
	
	_fade_out_tween = create_tween()
	_shader_mat.set_shader_parameter("fading_out", true)
	_shader_mat.set_shader_parameter("progress", 0.0)
	_fade_out_tween.tween_method(
		func(x):
			_shader_mat.set_shader_parameter("progress", x)
	, 0.0, 1.0, 0.5
	)
	await _fade_out_tween.finished


func _fade_in() -> void:
	if _fade_in_tween and _fade_in_tween.is_valid():
		_fade_in_tween.kill()
	
	_fade_in_tween = create_tween()
	_shader_mat.set_shader_parameter("fading_out", false)
	_shader_mat.set_shader_parameter("progress", 0.0)
	_fade_in_tween.tween_method(
		func(x):
			_shader_mat.set_shader_parameter("progress", x)
	, 0.0, 1.0, 0.5
	)
	await _fade_in_tween.finished
	
	visible = false
	is_active = false
	finished.emit()
