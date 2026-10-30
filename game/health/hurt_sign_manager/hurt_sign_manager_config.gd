extends Resource
class_name HurtSignManagerConfig

@export var change_duration: float = 0.2


func _init(
	provided_change_duration: float = 0.2
) -> void:
	change_duration = provided_change_duration
