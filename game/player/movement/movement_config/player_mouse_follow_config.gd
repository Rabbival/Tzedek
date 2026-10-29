extends Resource
class_name PlayerMouseFollowConfig

@export var rotation_duration: float = 0.2
@export var max_roll_in_pis: float = 0.3
@export var roll_fraction_of_rotation: float = 0.3

func _init(
	provided_rotation_duration: float = 0.2,
	provided_max_roll_in_pis: float = 0.3,
	provided_roll_fraction_of_rotation: float = 0.3
) -> void:
	rotation_duration = provided_rotation_duration
	max_roll_in_pis = provided_max_roll_in_pis
	roll_fraction_of_rotation = provided_roll_fraction_of_rotation

func roll_duration() -> float:
	return roll_fraction_of_rotation * rotation_duration
