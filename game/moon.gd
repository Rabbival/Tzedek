extends MeshInstance3D
class_name Moon

@export var rotation_speed: float = 0.1

func _process(delta: float) -> void:
	rotation.x += rotation_speed * delta
