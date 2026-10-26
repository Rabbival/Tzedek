extends Resource
class_name EnemyShootingConfig

@export var shot_charge_duration: float = 1.0

func _init(
	provided_shot_charge_duration: float = 1.0	
) -> void:
	shot_charge_duration = provided_shot_charge_duration
