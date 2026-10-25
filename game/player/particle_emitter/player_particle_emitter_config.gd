extends Resource
class_name PlayerParticleEmitterConfig

@export var max_charge_particles: int = 1

func _init(
	provided_max_charge_particles: int = 1
) -> void:
	max_charge_particles = provided_max_charge_particles
