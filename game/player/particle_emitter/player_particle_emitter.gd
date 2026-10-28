extends Node3D
class_name PlayerParticleEmitter

@export var dash_charge_effect: GPUParticles3D = null
@export var dash_trail_effect: GPUParticles3D = null
@export var speed_showing_effect: GPUParticles3D = null

var _config: PlayerParticleEmitterConfig = null
var _movement_particles: PlayerMovementParticles = null

func configure(
	signals: PlayerSignals, 
	config: PlayerParticleEmitterConfig
) -> void:
	_config = config
	_movement_particles = PlayerMovementParticles.new(
		signals,
		config.movement_particles,
		dash_charge_effect,
		dash_trail_effect,
		speed_showing_effect
	)
