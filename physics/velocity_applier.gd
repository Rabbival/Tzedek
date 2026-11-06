extends Node
class_name PulseVelocityApplier

signal velocity_applier_finished(applier: PulseVelocityApplier)

var _target: CharacterBody3D = null
var _initial_velocity: Vector3 = Vector3.ZERO
var _existence_duration: float = 0.0
var _slope_power: float = 1.0
var _local: bool = false

var _passed_time: float = 0.0

func _init(
	target: CharacterBody3D,
	initial_velocity: Vector3,
	existence_duration: float,
	slope_power: float,
	local: bool
) -> void:
	_target = target
	_initial_velocity = initial_velocity
	_existence_duration = existence_duration
	_slope_power = slope_power
	_local = local
	
	_passed_time = 0.0
	
	_target.tree_exiting.connect(func(): queue_free())
	
func _physics_process(delta: float) -> void:
	if delta <= 0.0:
		return
		
	if _existence_duration <= 0.0:
		queue_free()
		
	_passed_time += clampf(delta, 0.0, _existence_duration)
	var time_percentage_left := (_existence_duration - _passed_time) / _existence_duration
	var tick_velocity := pow(time_percentage_left, _slope_power) * _initial_velocity
	if _local:
		tick_velocity = _rotate_by_target_direction(tick_velocity)
	_target.velocity += tick_velocity
	
	if _passed_time >= _existence_duration:
		velocity_applier_finished.emit(self)
		queue_free()
	
func _rotate_by_target_direction(velocity: Vector3) -> Vector3:
	var target_forward := _target.transform.basis.y
	var angle_from_y := target_forward.signed_angle_to(Vector3.UP, Vector3.FORWARD)
	return velocity.rotated(Vector3.BACK, angle_from_y)
	
