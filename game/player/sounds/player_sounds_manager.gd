extends Node3D
class_name PlayerSoundsManager

enum SoundId{
	DASH_CHARGE = 0,
	DASH = 1,
}

@export var sound_by_id: Dictionary[SoundId, AudioStreamOggVorbis]

var _config: PlayerSoundsConfig = null
var _active_charge_sound_player: AudioStreamPlayer3D
		
func configure(
	signals: PlayerSignals,
	config: PlayerSoundsConfig
) -> void:
	_config = config
	
	signals.toggled_charging_dash.connect(_on_dash_charge_toggle)
	signals.player_dashing.connect(_on_dash)
		
func _on_dash_charge_toggle(charging: bool) -> void:
	if charging:
		_active_charge_sound_player = _play_sound(SoundId.DASH_CHARGE)
		if _active_charge_sound_player:
			_active_charge_sound_player.finished.connect(func(): _active_charge_sound_player = null)
	elif _active_charge_sound_player:
		AudioTweenMaker.fade_out_and_destroy(
			_active_charge_sound_player,
			_config.cut_charge_fade_out_duration
		)
		
func _on_dash(charge_fraction: float) -> void:
	var sound := _play_sound(SoundId.DASH)
	sound.volume_linear = charge_fraction
		
func _play_sound(id: SoundId) -> AudioStreamPlayer3D:
	var sound: AudioStreamOggVorbis = sound_by_id.get(id)
	if sound:
		var stream_player := AudioStreamPlayer3D.new()
		self.add_child(stream_player)
		stream_player.stream = sound
		stream_player.finished.connect(func(): stream_player.queue_free())
		stream_player.add_to_group(GlobalConsts.GAMEPLAY_AUDIO_GROUP_NAME)
		stream_player.play()
		return stream_player
	else:
		return null
