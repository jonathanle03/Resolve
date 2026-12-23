class_name Player
extends CharacterBody2D


var _move_speed := 300.0
var _tracked_npc: NPC = null


@onready var _animated_sprite_2d: AnimatedSprite2D = %AnimatedSprite2D
@onready var _area_2d: Area2D = %Area2D
@onready var _audio_stream_player: AudioStreamPlayer = %AudioStreamPlayer


func _ready() -> void:
	_area_2d.body_entered.connect(_on_area_2d_body_entered)
	_area_2d.body_exited.connect(_on_area_2d_body_exited)


func _process(_delta: float) -> void:
	if _is_input_blocked():
		_animated_sprite_2d.play("idle")
		return

	if Input.is_action_pressed("move_right"):
		_animated_sprite_2d.flip_h = false
	elif Input.is_action_pressed("move_left"):
		_animated_sprite_2d.flip_h = true

	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if direction != Vector2.ZERO:
		_animated_sprite_2d.play("run")
		if not _audio_stream_player.playing:
			_audio_stream_player.play()
	else:
		_animated_sprite_2d.play("idle")


func _physics_process(_delta: float) -> void:
	if _is_input_blocked():
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * _move_speed
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not event.is_echo():
		if _tracked_npc and not _is_input_blocked():
			_tracked_npc.interact(self)


func _is_input_blocked() -> bool:
	return DialogueBox.is_active or TransitionLayer.is_active


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is NPC:
		if _tracked_npc:
			_tracked_npc.hide_prompt()
		_tracked_npc = body
		_tracked_npc.show_prompt()


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body is NPC and body == _tracked_npc:
		_tracked_npc.hide_prompt()
		_tracked_npc = null
