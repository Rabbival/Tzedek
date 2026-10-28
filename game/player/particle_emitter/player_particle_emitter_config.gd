extends Resource
class_name PlayerParticleEmitterConfig

@export var movement_particles: PlayerMovementParticlesConfig = PlayerMovementParticlesConfig.new()
@export var damage_particles: PlayerDamageParticlesConfig = PlayerDamageParticlesConfig.new()

func _init(
	provided_movement_particles: PlayerMovementParticlesConfig = PlayerMovementParticlesConfig.new(),
	provided_damage_particles: PlayerDamageParticlesConfig = PlayerDamageParticlesConfig.new(),
) -> void:
	movement_particles = provided_movement_particles
	damage_particles = provided_damage_particles
