extends Resource
class_name EnemyShootingConfig

@export var shot_charge_duration: float = 1.0
@export var bullet_speed: float = 2.0

func _init(
	provided_shot_charge_duration: float = 1.0,
	provided_bullet_speed: float = 2.0
) -> void:
	shot_charge_duration = provided_shot_charge_duration
	bullet_speed = provided_bullet_speed
