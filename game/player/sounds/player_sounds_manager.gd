extends Node3D
class_name PlayerSoundsManager

enum SoundId{
	DASH_CHARGE = 0,
	DASH = 1,
	TOOK_DAMAGE = 2,
	BLAST = 3,
	SHIELD_UP = 4,
	HEALED = 5,
	CANT_BLAST = 6
}

@export var sound_by_id: Dictionary[SoundId, AudioStream] = {}

var _config: PlayerSoundsConfig = null
var _player: Player = null
var _active_charge_sound_player: AudioStreamPlayer3D = null
var _ongoing_shield_up_sound: AudioStreamPlayer3D = null
var _fading_out_charge: bool = false
		
func configure(
	player: Player,
	signals: PlayerSignals,
	config: PlayerSoundsConfig
) -> void:
	_player = player
	_config = config
	
	signals.toggled_charging_dash.connect(_on_dash_charge_toggle)
	signals.charge_fraction_updated.connect(_on_charge_fraction_update)
	signals.player_dashing.connect(_on_dash)
	signals.player_took_damage.connect(_on_took_damage)
	signals.blast_used.connect(_on_blast_used)
	signals.toggled_damage_taker_active.connect(_on_damage_taker_toggle)
	signals.player_healed.connect(_on_player_healed)
	signals.cant_blast.connect(_on_cant_blast)
	
	_fading_out_charge = false
		
func _on_dash_charge_toggle(charging: bool) -> void:
	if charging:
		_fading_out_charge = false
		_active_charge_sound_player = _play_sound(SoundId.DASH_CHARGE)
		if _active_charge_sound_player:
			_active_charge_sound_player.finished.connect(func(): _active_charge_sound_player = null)
	elif _active_charge_sound_player and !_fading_out_charge:
		_fade_out_charge()
		
func _on_charge_fraction_update(fraction: float) -> void:
	if fraction >= 1.0 and !_fading_out_charge:
		_fade_out_charge()

func _fade_out_charge() -> void:
	_fading_out_charge = true
	AudioManager.fade_out_and_destroy(
		_active_charge_sound_player,
		_config.cut_charge_fade_out_duration
	)
		
func _on_dash(charge_fraction: float) -> void:
	var sound := _play_sound(SoundId.DASH)
	sound.volume_linear = AudioManager.power_linear_volume(charge_fraction * _config.max_dash_sound_volume) 
	if _ongoing_shield_up_sound:
		AudioManager.fade_out_and_destroy(_ongoing_shield_up_sound, _config.shield_sound_fade_out_duration)
	
func _on_took_damage(
	_damage_taken: int, 
	_from: DamageCauser, 
	_to: DamageTaker,
) -> void:
	_play_sound(SoundId.TOOK_DAMAGE)
	
func _on_blast_used() -> void:
	_play_sound(SoundId.BLAST)
	
func _on_damage_taker_toggle(active: bool) -> void:
	if !active and !_player.has_dash_velocity():
		_ongoing_shield_up_sound = _play_sound(SoundId.SHIELD_UP)
		_ongoing_shield_up_sound.finished.connect(func(): _ongoing_shield_up_sound = null)
		
func _on_player_healed(
	_by: int,
	_damage_taker: DamageTaker
) -> void:
	var sound := _play_sound(SoundId.HEALED)
	sound.volume_linear = AudioManager.power_linear_volume(_config.healed_sound_volume)
		
func _on_cant_blast() -> void:
	_play_sound(SoundId.CANT_BLAST)
		
func _play_sound(id: SoundId) -> AudioStreamPlayer3D:
	var sound: AudioStream = sound_by_id.get(id)
	if sound:
		return AudioManager.spawn_follower_stream_player(sound, self)
	else:
		return null
