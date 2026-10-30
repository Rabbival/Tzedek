extends Resource
class_name RotationTweenMakerConfig

@export var time_to_rotate_pi: float = 0.2
@export var max_roll_in_pis: float = 0.3
@export var roll_fraction_of_rotation_duration: float = 0.3

func _init(
	provided_time_to_rotate_pi: float = 0.2,
	provided_max_roll_in_pis: float = 0.3,
	provided_roll_fraction_of_rotation_duration: float = 0.3
) -> void:
	time_to_rotate_pi = provided_time_to_rotate_pi
	max_roll_in_pis = provided_max_roll_in_pis
	roll_fraction_of_rotation_duration = provided_roll_fraction_of_rotation_duration

func roll_duration() -> float:
	return roll_fraction_of_rotation_duration * time_to_rotate_pi
