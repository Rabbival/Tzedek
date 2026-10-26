extends Node3D
class_name Bullet

var _delta_per_second: Vector3 = Vector3.ZERO

func _init(direction: Vector3, speed: float) -> void:
	_delta_per_second = direction * speed
	
func _physics_process(delta: float) -> void:
	position += _delta_per_second * delta
