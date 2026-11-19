extends Node3D
class_name PlayerSoundsManager

enum SoundId{
	DASH_CHARGE = 0,
}

@export var sound_by_id: Dictionary[SoundId, AudioStreamOggVorbis]

var _active_charge_sound_player: AudioStreamPlayer3D
		
func configure(signals: PlayerSignals) -> void:
	signals.toggled_charging_dash.connect(_on_dash_charge_toggle)
		
func _on_dash_charge_toggle(charging: bool) -> void:
	if charging:
		_active_charge_sound_player = _play_sound(SoundId.DASH_CHARGE)
		if _active_charge_sound_player:
			_active_charge_sound_player.finished.connect(func(): _active_charge_sound_player = null)
	elif _active_charge_sound_player:
#		TODO: use audio tweener to fade out
		return
		
func _play_sound(id: SoundId) -> AudioStreamPlayer3D:
	var sound: AudioStreamOggVorbis = sound_by_id.get(id)
	if sound:
		var stream_player := AudioStreamPlayer3D.new()
		self.add_child(stream_player)
		stream_player.stream = sound
		stream_player.add_to_group(GlobalConsts.GAMEPLAY_AUDIO_GROUP_NAME)
		stream_player.play()
		return stream_player
	else:
		return null
