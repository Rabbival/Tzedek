extends Node3D
class_name PlayerParticleEmitter

@export var dash_charge_effect: GPUParticles3D = null
@export var dash_trail_effect: GPUParticles3D = null
@export var speed_showing_effect: GPUParticles3D = null

var _config: PlayerParticleEmitterConfig = null

func _ready() -> void:
	dash_charge_effect.emitting = false
	dash_trail_effect.emitting = false
	speed_showing_effect.emitting = false
	
func configure(
	player: Player, 
	config: PlayerParticleEmitterConfig
) -> void:
	player.signals().charge_fraction_updated.connect(_on_dash_charge_fraction_update)
	player.signals().player_dashing.connect(_on_player_dash)
	_config = config
	
func _on_dash_charge_fraction_update(fraction: float) -> void:
	if fraction <= 0.0:
		dash_trail_effect.emitting = false
		speed_showing_effect.emitting = false
	else:
		if fraction >= _config.max_dash_charge_fraction:
			dash_charge_effect.emitting = false
		else:
			dash_charge_effect.emitting = true
			dash_charge_effect.amount_ratio = _config.amount_ratio_from_charge(fraction)

func _on_player_dash(fraction: float) -> void:
	dash_charge_effect.emitting = false
	
	if fraction > 0.0:
		dash_trail_effect.emitting = true
		
		var speed_amount_ratio = _config.speed_particles_amount_ratio(fraction)
		if speed_amount_ratio <= 0.0:
			speed_showing_effect.emitting = false
		else:
			speed_showing_effect.emitting = true
			speed_showing_effect.amount_ratio = speed_amount_ratio
