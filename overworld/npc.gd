@tool
class_name NPC
extends StaticBody2D


@onready var _animated_sprite_2d: AnimatedSprite2D = %AnimatedSprite2D
@onready var _prompt: Label = %Prompt


@export var sprites: SpriteFrames:
	set(value):
		sprites = value
		if Engine.is_editor_hint():
			update_configuration_warnings()
		_update_sprites()

@export var dialogue: Array[String]
@export var heal_player: bool
@export var encounter: Encounter
@export var flipped: bool


func _ready() -> void:
	_update_sprites()


func interact(player: Player) -> void:
	flipped = player.global_position.x < global_position.x
	_animated_sprite_2d.flip_h = flipped
	
	await DialogueBox.show_dialogue(dialogue)
	
	if heal_player:
		GameState.full_heal_party()
	
	if encounter:
		GameState.start_battle(player.global_position, encounter)


func show_prompt() -> void:
	_prompt.visible = true


func hide_prompt() -> void:
	_prompt.visible = false


func _get_configuration_warnings() -> PackedStringArray:
	var warnings: Array[String] = []
	
	if not sprites or not sprites.has_animation("idle"):
		warnings.append("Missing NPC animations")
	
	return PackedStringArray(warnings)


func _update_sprites() -> void:
	if not is_node_ready():
		return
	
	if not sprites:
		return
	
	_animated_sprite_2d.sprite_frames = sprites
	_animated_sprite_2d.flip_h = flipped
	
	if sprites.has_animation("idle"):
		_animated_sprite_2d.play("idle")
	else:
		if not Engine.is_editor_hint():
			push_error("No NPC idle animation")
