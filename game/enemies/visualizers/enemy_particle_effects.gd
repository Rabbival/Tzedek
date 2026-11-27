extends Node3D
class_name EnemyParticleEffects

@export_group("color_overrides")
@export var ship_health_enemy_death_particle_color: Color = Color.WHITE
@export var player_energy_enemy_death_particle_color: Color = Color.WHITE

@export_group("effects")
@export var debris: GPUParticles3D = null
@export var ring: GPUParticles3D = null
@export var death_energy: GPUParticles3D = null

func get_death_particles(ship_health: bool) -> GPUParticles3D:
	var color_override := (
		ship_health_enemy_death_particle_color if ship_health 
		else player_energy_enemy_death_particle_color
	)
	var death_energy_clone := death_energy.duplicate()
	var material = death_energy.process_material.duplicate_deep()
	if material is ParticleProcessMaterial:
		material.color = color_override
		death_energy_clone.process_material = material
	return death_energy_clone
	
