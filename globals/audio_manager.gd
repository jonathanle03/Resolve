extends Node


# These sound effects are played from other scripts and are defined here so sounds
# live in one place.
const ENCOUNTER_SOUND := preload("uid://b6yjjxidrptkx")
const HEAL_SOUND := preload("uid://clqypikrikl71")
const CONFIRM_SOUND := preload("uid://cfbrk0oqgn1t3")
const HOVER_SOUND := preload("uid://cdf0ekb1us784")
const DECLINE_SOUND := preload("uid://bs8vnji6andob")


var _fade_out_tween: Tween


@onready var _music_player: AudioStreamPlayer = %MusicPlayer


## Creates a new audio stream player to play audio that free themselves when the sound
## ends, allowing multiple sounds to overlap. Currently, there is no way of stopping
## sounds prematurely.
func play_audio(sound: SoundDef) -> void:
	assert(sound != null, "SoundDef is missing")
	assert(sound.stream != null, "SoundDef is missing its audio")

	var audio_player := AudioStreamPlayer.new()
	audio_player.stream = sound.stream
	audio_player.volume_db = sound.volume_db
	audio_player.bus = &"SFX"
	add_child(audio_player)
	audio_player.finished.connect(audio_player.queue_free)
	audio_player.play()


## Cancels out any fade outs and resets the volume of the music player. If the same
## track is playing, the track is not restarted.
func play_music(stream: AudioStream) -> void:
	if _fade_out_tween and _fade_out_tween.is_running():
		_fade_out_tween.kill()

	_music_player.volume_db = -18.0

	if _music_player.stream == stream and _music_player.playing:
		return

	_music_player.stream = stream
	_music_player.play()


## Fades out the music over half a second, then stops the player. The player's volume
## is left at -80.0 dB, which is reset in [code]play_music[/code].
func fade_out_music() -> void:
	if _fade_out_tween and _fade_out_tween.is_running():
		_fade_out_tween.kill()

	_fade_out_tween = create_tween()
	_fade_out_tween.tween_property(_music_player, "volume_db", -80.0, 0.5)
	_fade_out_tween.tween_callback(_music_player.stop)
