class_name CombatantView
extends Node2D


signal target_node_chosen
signal target_node_hovered


const THEME: Theme = preload("uid://c3ax2ll31krft")


var _max_health: float:
	set(amount):
		_max_health = amount
		_health_bar.max_value = amount
		_set_health_label()
var _current_health: float:
	set(amount):
		_current_health = amount
		if _initializing:
			_health_bar.value = amount
		else:
			if _health_tween and _health_tween.is_running():
				_health_tween.kill()
			_health_tween = create_tween()
			_health_tween.set_ease(Tween.EASE_OUT)
			_health_tween.set_trans(Tween.TRANS_QUART)
			_health_tween.tween_property(_health_bar, "value", amount, 0.5)
		_set_health_label()
var _max_mana: float:
	set(amount):
		_max_mana = amount
		_mana_bar.max_value = amount
		_set_mana_label()
var _current_mana: float:
	set(amount):
		_current_mana = amount
		if _initializing:
			_mana_bar.value = amount
		else:
			if _mana_tween and _mana_tween.is_running():
				_mana_tween.kill()
			_mana_tween = create_tween()
			_mana_tween.set_ease(Tween.EASE_OUT)
			_mana_tween.set_trans(Tween.TRANS_QUART)
			_mana_tween.tween_property(_mana_bar, "value", amount, 0.5)
		_set_mana_label()

var _initializing := true
var _flash_tween: Tween
var _cursor_tween: Tween
var _health_tween: Tween
var _mana_tween: Tween


@onready var _animated_sprite_2d: AnimatedSprite2D = %AnimatedSprite2D
@onready var _health_bar: ProgressBar = %HealthBar
@onready var _health_label: Label = %HealthLabel
@onready var _mana_bar: ProgressBar = %ManaBar
@onready var _mana_label: Label = %ManaLabel
@onready var _area_2d: Area2D = %Area2D
@onready var _target_box: Sprite2D = %TargetBox
@onready var _cursor: Sprite2D = %Cursor


func _ready() -> void:
	assert(_animated_sprite_2d.material, "Combatant shader missing")
	assert(_animated_sprite_2d.material is ShaderMaterial, "Combatant shader missing")
	disable_click()
	deselect_combatant()
	_area_2d.input_event.connect(_on_area_2d_input_event)
	_area_2d.mouse_entered.connect(_on_area_2d_mouse_entered)


func initialize_bars(max_hp: float, curr_hp: float, max_mp: float, curr_mp: float) -> void:
	_max_health = max_hp
	_current_health = curr_hp
	_max_mana = max_mp
	_current_mana = curr_mp
	_initializing = false


func set_health(amount: float) -> void:
	_current_health = amount


func set_mana(amount: float) -> void:
	_current_mana = amount


func set_sprites(sprites: SpriteFrames) -> void:
	assert(sprites, "No combatant animations")
	assert(sprites.has_animation("idle"), "No idle animation")
	assert(sprites.has_animation("attacking"), "No attacking animation")
	assert(sprites.get_animation_loop_mode("attacking") == SpriteFrames.LOOP_NONE,
			"Looping attacking animation")

	_animated_sprite_2d.sprite_frames = sprites
	_animated_sprite_2d.play("idle")


func mirror() -> void:
	_animated_sprite_2d.flip_h = true


func attack_animation() -> void:
	_animated_sprite_2d.play("attacking")
	await _animated_sprite_2d.animation_finished
	_animated_sprite_2d.play("idle")


func attacked_animation() -> void:
	var tween := create_tween()
	tween.tween_property(_animated_sprite_2d, "position:x", -8.0, 0.04).as_relative()
	tween.tween_property(_animated_sprite_2d, "position:x", 16.0, 0.08).as_relative()
	tween.tween_property(_animated_sprite_2d, "position:x", -8.0, 0.04).as_relative()
	_flash_color(Color("ffffff"))
	await tween.finished


func death_animation() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0, 0.6)
	await tween.finished


func healed_animation() -> void:
	await _flash_color(Color("12e624"))


func applied_status_animation(color: Color) -> void:
	await _flash_color(color)


func create_floating_text(text: String, color: Color, motion: BattleView.Motion) -> void:
	var label := Label.new()
	add_child(label)
	label.theme = THEME
	label.text = text
	label.position = Vector2(-70.0 if _animated_sprite_2d.flip_h else 50.0, 0)
	label.modulate = color

	await _float_node(label, motion)


func create_floating_icon(icon: Texture2D, motion: BattleView.Motion) -> void:
	assert(icon, "No icon set for status effect")
	var sprite := Sprite2D.new()
	add_child(sprite)
	sprite.texture = icon
	sprite.position = Vector2(-70.0 if _animated_sprite_2d.flip_h else 50.0, 0)
	sprite.centered = false

	await _float_node(sprite, motion)


func enable_click() -> void:
	_area_2d.visible = true
	_target_box.visible = true


func disable_click() -> void:
	_area_2d.visible = false
	_target_box.visible = false


func select_combatant() -> void:
	if _cursor_tween and _cursor_tween.is_valid():
		_cursor_tween.kill()

	_cursor.position = Vector2(48.0, 58.0)
	_cursor.visible = true

	_cursor_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	_cursor_tween.tween_property(_cursor, "position", Vector2(53.0, 68.0), 0.75)
	_cursor_tween.tween_property(_cursor, "position", Vector2(48.0, 58.0), 0.75)


func deselect_combatant() -> void:
	_cursor.visible = false
	if _cursor_tween and _cursor_tween.is_valid():
		_cursor_tween.kill()


func _set_health_label() -> void:
	_health_label.text = "%.1f / %.1f" % [_current_health, _max_health]


func _set_mana_label() -> void:
	_mana_label.text = "%.1f / %.1f" % [_current_mana, _max_mana]


func _flash_color(color: Color) -> void:
	if _flash_tween and _flash_tween.is_valid():
		_flash_tween.kill()

	_flash_tween = create_tween()
	_animated_sprite_2d.set_instance_shader_parameter("flash_color", color)
	var max_intensity := 0.8

	_flash_tween.tween_method(
		func(x: float):
			_animated_sprite_2d.set_instance_shader_parameter("intensity", x)
	, 0.0, max_intensity, 0.15
	)
	_flash_tween.tween_method(
		func(x: float):
			_animated_sprite_2d.set_instance_shader_parameter("intensity", x)
	, max_intensity, 0.0, 0.15
	)

	await _flash_tween.finished


func _float_node(node: CanvasItem, motion: BattleView.Motion) -> void:
	var tween := create_tween()

	match motion:
		BattleView.Motion.UP:
			tween.tween_property(node, "position:y", -50.0, 0.5).as_relative()

		BattleView.Motion.DOWN:
			node.position.y -= 50.0
			tween.tween_property(node, "position:y", 50.0, 0.5).as_relative()

		BattleView.Motion.ARC:
			node.position.y -= 20.0
			var start_position: Vector2 = node.position
			tween.tween_method(
				func (t: float) -> void:
					node.position.y = start_position.y - 50.0 * 4 * t * (1 - t)
			, 0.0, 1.0, 0.5
			)

	tween.tween_property(node, "modulate:a", 0.0, 0.3)
	tween.finished.connect(node.queue_free)
	await tween.finished


func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shade_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			target_node_chosen.emit()


func _on_area_2d_mouse_entered() -> void:
	target_node_hovered.emit()
