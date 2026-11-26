extends Node
class_name HerShipParticleEmitter

@export var damage_debris_effect: GPUParticles3D = null
@export var damage_energy_effect: GPUParticles3D = null
@export var ring_effect: GPUParticles3D = null

var _config: HerShipParticleEmitterConfig = null
var _damage_particles: HerShipDamageParticleEmitter = null

func configure(
	her_ship: HerShip, 
	config: HerShipParticleEmitterConfig
) -> void:
	_config = config
	_damage_particles = HerShipDamageParticleEmitter.new(
		her_ship,
		config.damage_particles,
		damage_debris_effect,
		damage_energy_effect,
		ring_effect
	)
