extends Control


@export var background: Texture2D
@export var scroll_duration: float


@onready var _background_1: TextureRect = %Background1
@onready var _background_2: TextureRect = %Background2


func _ready() -> void:
	assert(background != null, "Missing background texture")
	assert(scroll_duration > 0.0, "Non-positive scroll duration")
	# Fit background texture to screen
	var displayed_width := background.get_size().x * size.y / background.get_size().y
	var rounded_width := floorf(displayed_width)
	
	_background_1.texture = background
	_background_2.texture = background
	_background_1.size = Vector2(displayed_width, size.y)
	_background_2.size = Vector2(displayed_width, size.y)
	_background_1.position = Vector2.ZERO
	_background_2.position = Vector2(rounded_width, 0.0)
	
	var background_tween := create_tween()
	background_tween.tween_callback(
		func() -> void:
			position = Vector2.ZERO
	)
	background_tween.tween_property(self, "position:x", -rounded_width, scroll_duration)
	background_tween.set_loops()
