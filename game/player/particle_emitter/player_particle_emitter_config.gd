extends Resource
class_name PlayerParticleEmitterConfig

@export var movement_particles: PlayerMovementParticlesConfig = PlayerMovementParticlesConfig.new()

func _init(
	provided_movement_particles: PlayerMovementParticlesConfig = PlayerMovementParticlesConfig.new()
) -> void:
	movement_particles = provided_movement_particles
