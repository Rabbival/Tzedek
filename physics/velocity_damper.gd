extends Node
class_name VelocityDamper

const MINIMAL_VELOCITY: float = 0.01
const ETERNAL_DAMPING_FACTOR: float = 60.0

var _target: PhysicsBody3D = null
var _damping: float = 0.0

func _init(
	target: PhysicsBody3D,
	damping: float
) -> void:
	_target = target
	_damping = clampf(damping, 0.0, 1.0)
	
func _physics_process(delta: float) -> void:
	if delta <= 0.0:
		return
		
	
	var previous_velocity: Vector3 = _target.velocity
	var tick_damping: Vector3 = previous_velocity - (previous_velocity * _damping)
	var velocity_delta := tick_damping * delta * ETERNAL_DAMPING_FACTOR
	_target.velocity -=  velocity_delta
	if (
		_changed_direction(previous_velocity, _target.velocity) 
		or 
		_target.velocity.length() <= MINIMAL_VELOCITY
	):
		_target.velocity = Vector3.ZERO

func _changed_direction(previous_velocity: Vector3, updated_velocity: Vector3) -> bool:
	var angle := previous_velocity.angle_to(updated_velocity)
	var angle_size = absf(angle)
	return angle_size > PI / 2
