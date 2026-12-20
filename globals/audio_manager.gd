extends Node


@onready var music_player: AudioStreamPlayer = %MusicPlayer


var _fade_out_tween: Tween


func play_audio(sound: SoundDef) -> void:
	var audio_player := AudioStreamPlayer.new()
	audio_player.stream = sound.stream
	audio_player.volume_db = sound.volume_db
	audio_player.bus = &"SFX"
	add_child(audio_player)
	audio_player.finished.connect(audio_player.queue_free)
	audio_player.play()


func play_music(stream: AudioStream) -> void:
	if _fade_out_tween and _fade_out_tween.is_running():
		_fade_out_tween.kill()
	
	if music_player.stream == stream and music_player.playing:
		music_player.volume_db = -18.0
		return
	
	music_player.stream = stream
	music_player.volume_db = -18.0
	music_player.play()


# Not used right now, might be useful later
func stop_music() -> void:
	music_player.stop()


func fade_out_music() -> void:
	if _fade_out_tween and _fade_out_tween.is_running():
		_fade_out_tween.kill()
	
	_fade_out_tween = create_tween()
	_fade_out_tween.tween_property(music_player, "volume_db", -80.0, 0.5)
	_fade_out_tween.tween_callback(music_player.stop)
