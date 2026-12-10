extends Node


func play_audio(stream: AudioStream, bus: StringName = &"Master", volume: float = 0.0, pitch: float = 1.0) -> void:
	var audio_player := AudioStreamPlayer.new()
	audio_player.stream = stream
	audio_player.volume_db = volume
	audio_player.pitch_scale = pitch
	audio_player.bus = bus
	add_child(audio_player)
	audio_player.finished.connect(audio_player.queue_free)
	audio_player.play()
