extends Resource
class_name HerShipParticleEmitterConfig

@export var damage_particles: HerShipDamageParticlesConfig = HerShipDamageParticlesConfig.new()

func _init(
	provided_damage_particles: HerShipDamageParticlesConfig = HerShipDamageParticlesConfig.new(),
) -> void:
	damage_particles = provided_damage_particles
