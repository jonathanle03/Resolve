extends Node2D


@onready var _player: Player = %Player


@export var overworld_music: AudioStream


func _ready() -> void:
	AudioManager.play_music(overworld_music)
	
	if GameState.returning_from_battle:
		_player.global_position = GameState.overworld_position
		GameState.returning_from_battle = false
	
	if GameState.encounter:
		if not GameState.encounter.victory_dialogue.is_empty():
			if TransitionLayer.is_active:
				await TransitionLayer.finished
			await DialogueBox.show_dialogue(GameState.encounter.victory_dialogue)
		
		var next_scene := GameState.encounter.next_scene
		GameState.encounter = null
		if next_scene:
			TransitionLayer.load_next_scene_from_packed(next_scene)
