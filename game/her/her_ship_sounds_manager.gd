extends Node3D
class_name HerShipSoundsManager

enum SoundId{
	TOOK_DAMAGE = 0
}

@export var sound_by_id: Dictionary[SoundId, AudioStream] = {}

var _her_ship: HerShip = null
		
func configure(
	her_ship: HerShip,
	signals: HerShipSignals
) -> void:
	_her_ship = her_ship
	
	signals.took_damage.connect(_on_took_damage)
	
func _on_took_damage(
	_damage_taken: int, 
	_from: DamageCauser, 
	_to: DamageTaker,
) -> void:
	_play_sound(SoundId.TOOK_DAMAGE)

func _play_sound(id: SoundId) -> AudioStreamPlayer3D:
	var sound: AudioStream = sound_by_id.get(id)
	if sound:
		return AudioManager.spawn_follower_stream_player(sound, self)
	else:
		return null
