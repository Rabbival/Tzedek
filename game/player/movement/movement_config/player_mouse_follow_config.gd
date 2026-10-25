extends Resource
class_name PlayerMouseFollowConfig

@export var rotation_duration: float = 0.1
@export var max_roll_in_pis: float = 0.3
@export var roll_fraction_of_rotation: float = 0.2

func _init(
	provided_rotation_duration: float = 0.1,
	provided_max_roll_in_pis: float = 0.3,
	provided_roll_fraction_of_rotation: float = 0.2
) -> void:
	self.rotation_duration = provided_rotation_duration
	self.max_roll_in_pis = provided_max_roll_in_pis
	self.roll_fraction_of_rotation = provided_roll_fraction_of_rotation

func roll_duration() -> float:
	return roll_fraction_of_rotation * rotation_duration
