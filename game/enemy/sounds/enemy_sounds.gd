extends Node3D
class_name EnemySounds

enum SoundId{
	TARGET_SET = 0,
	TOOK_DAMAGE = 1,
	KILLED = 2
}

@export var sound_by_id: Dictionary[SoundId, AudioStream] = {}

func configure(
	signals: EnemySignals
) -> void:
	if !signals.tracked_target_changed.is_connected(_on_tracked_target_changed):
		signals.tracked_target_changed.connect(_on_tracked_target_changed)
	
	signals.took_damage.connect(_on_took_damage)
	signals.killed.connect(_on_death)

func _on_tracked_target_changed(
	new_target: Trackable,
	_target_tracker: TargetTracker
) -> void:
	if new_target:
		_play_sound(SoundId.TARGET_SET)
	
func _on_took_damage(
	_damage_taken: int, 
	_from: DamageCauser, 
	_to: DamageTaker,
) -> void:
	_play_sound(SoundId.TOOK_DAMAGE)
	
func _on_death(
	_killed_by: DamageCauser
) -> void:
	_play_sound(SoundId.KILLED)

func _play_sound(id: SoundId) -> AudioStreamPlayer3D:
	var sound: AudioStream = sound_by_id.get(id)
	if sound:
		return AudioManager.spawn_follower_stream_player(sound, self)
	else:
		return null
