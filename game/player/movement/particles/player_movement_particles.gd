class_name PlayerMovementParticles

var _config: PlayerMovementParticlesConfig = PlayerMovementParticlesConfig.new()

var _dash_charge_effect: GPUParticles3D = null
var _dash_trail_effect: GPUParticles3D = null
var _speed_showing_effect: GPUParticles3D = null
var _trail_process_material: ParticleProcessMaterial = null

func _init(
	signals: PlayerSignals,
	config: PlayerMovementParticlesConfig,
	dash_charge_effect: GPUParticles3D,
	dash_trail_effect: GPUParticles3D,
	speed_showing_effect: GPUParticles3D
) -> void:
	_config = config
	_dash_charge_effect = dash_charge_effect
	_dash_trail_effect = dash_trail_effect
	_speed_showing_effect = speed_showing_effect
	
	var trail_material := _dash_trail_effect.process_material
	if trail_material is ParticleProcessMaterial:
		_trail_process_material = trail_material
	
	signals.charge_fraction_updated.connect(_on_dash_charge_fraction_update)
	signals.player_dashing.connect(_on_player_dash)
	
	dash_charge_effect.emitting = false
	dash_trail_effect.emitting = false
	speed_showing_effect.emitting = false

	
func _on_dash_charge_fraction_update(fraction: float) -> void:
	if fraction <= 0.0:
		_dash_trail_effect.emitting = false
		_speed_showing_effect.emitting = false
	else:
		if fraction >= _config.max_dash_charge_fraction:
			_dash_charge_effect.emitting = false
		else:
			_dash_charge_effect.emitting = true
			_dash_charge_effect.amount_ratio = _config.amount_ratio_from_charge(fraction)

func _on_player_dash(fraction: float) -> void:
	_dash_charge_effect.emitting = false
	
	if fraction > 0.0:
		_handle_trail_effect(fraction)
		_handle_speed_showing_effect(fraction)

func _handle_trail_effect(fraction: float) -> void:
	_dash_trail_effect.emitting = true
	var fraction_scale := _config.trail_size_range.lerp(fraction)
	var fraction_alpha := _config.trail_alpha_range.lerp(fraction)
	_trail_process_material.color.a = fraction_alpha
	_trail_process_material.scale_min = fraction_scale
	_trail_process_material.scale_max = fraction_scale

func _handle_speed_showing_effect(fraction: float) -> void:
	var speed_amount_ratio = _config.speed_particles_amount_ratio(fraction)
	if speed_amount_ratio <= 0.0:
		_speed_showing_effect.emitting = false
	else:
		_speed_showing_effect.emitting = true
		_speed_showing_effect.amount_ratio = speed_amount_ratio
