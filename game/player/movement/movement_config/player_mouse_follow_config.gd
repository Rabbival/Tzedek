extends Resource
class_name PlayerMouseFollowConfig

@export var rotation_duration: float = 0.1

func _init(
	provdied_rotation_duration: float = 0.1,
) -> void:
	self.rotation_duration = provdied_rotation_duration
