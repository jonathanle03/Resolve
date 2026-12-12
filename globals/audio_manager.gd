extends Node


@onready var music_player: AudioStreamPlayer = %MusicPlayer


func play_audio(sound: SoundDef) -> void:
	var audio_player := AudioStreamPlayer.new()
	audio_player.stream = sound.stream
	audio_player.volume_db = sound.volume_db
	audio_player.bus = &"SFX"
	add_child(audio_player)
	audio_player.finished.connect(audio_player.queue_free)
	audio_player.play()


func play_music(stream: AudioStream) -> void:
	if music_player.stream == stream and music_player.playing:
		return
	
	music_player.stream = stream
	music_player.volume_db = -18.0
	music_player.play()


# Not used right now, might be useful later
func stop_music() -> void:
	music_player.stop()


func fade_out_music() -> void:
	var tween := create_tween()
	tween.tween_property(music_player, "volume_db", -80.0, 0.5)
	await tween.finished
	music_player.stop()
