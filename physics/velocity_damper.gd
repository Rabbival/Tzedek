extends Node
class_name VelocityDamper

const MINIMAL_VELOCITY: float = 0.01

var _target: PhysicsBody3D = null
var _damping: float = 0.0

func _init(
	target: PhysicsBody3D,
	damping: float
) -> void:
	_target = target
	_damping = clampf(damping, 0.0, 1.0)
	
func _physics_process(delta: float) -> void:
	_target.velocity *= _damping
	if _target.velocity.length() <= MINIMAL_VELOCITY:
		_target.velocity = Vector3.ZERO
