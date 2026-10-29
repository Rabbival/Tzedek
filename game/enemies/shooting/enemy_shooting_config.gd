extends Resource
class_name EnemyShootingConfig

@export var bullet_scene: PackedScene = null
@export var shot_charge_duration: float = 1.0
@export var time_to_rotate_pi: float = 1.0

func _init(
	provided_shot_charge_duration: float = 1.0,
	provided_bullet_scene: PackedScene = null,
	provided_time_to_rotate_pi: float = 1.0
) -> void:
	shot_charge_duration = provided_shot_charge_duration
	bullet_scene = provided_bullet_scene
	time_to_rotate_pi = provided_time_to_rotate_pi
