extends Node3D
class_name Level

@export var enemy_particles: EnemyParticleEffects = null

func _ready() -> void:
	Game.set_scene_tree(get_tree())
	Game.set_level(self)

func _exit_tree() -> void:
	Game.set_scene_tree(null)
	Game.set_level(null)
