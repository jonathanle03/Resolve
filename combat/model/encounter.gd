class_name Encounter
extends Resource


## The enemy combatant definitions in the encounter. The max amount of enemies in
## an encounter is 3.
@export var enemies: Array[CombatantDef]
## The dialogue that will be shown after transitioning to the overworld on victory.
## If the array is empty, nothing happens.
@export var victory_dialogue: Array[String]
## The scene that will be transitioned to after the victory dialogue on victory.
## If [code]null[/code], nothing happens.
@export var next_scene: PackedScene
## The music that will play during combat with this specific encounter. Required.
@export var music: AudioStream
