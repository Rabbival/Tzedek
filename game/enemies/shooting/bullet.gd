extends Node3D
class_name Bullet

const SPEED_MULTIPLIER: float = 60.0

@export var speed: float = 0.0
	
func _physics_process(delta: float) -> void:
	position += transform.basis.y * speed * delta * SPEED_MULTIPLIER
