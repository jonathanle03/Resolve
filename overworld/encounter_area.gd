extends Area2D


const MIN_DISTANCE := 1250.0
const MAX_DISTANCE := 1750.0


@export var encounters: Array[Encounter]


var _distance_moved := 0.0
var _threshold: float
var _player_inside := false
var _player: Player


func _ready() -> void:
	assert(not encounters.is_empty(), "No encounters set")

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	_threshold = randf_range(MIN_DISTANCE, MAX_DISTANCE)


func _physics_process(delta: float) -> void:
	if not _player_inside or not _player:
		return

	if _player.velocity.length() > 0.0:
		_distance_moved += _player.velocity.length() * delta

		if _distance_moved >= _threshold:
			_trigger_battle()


func _trigger_battle() -> void:
	_distance_moved = 0.0
	var encounter: Encounter = encounters.pick_random()
	GameState.start_battle(_player.global_position, encounter)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_inside = true
		_player = body


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		_player_inside = false
		_player = null
