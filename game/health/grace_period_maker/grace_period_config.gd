extends Resource
class_name GracePeriodConfig

@export var duration: float = 0.0

func _init(
	provided_duration: float = 0.0
) -> void:
	duration = provided_duration
