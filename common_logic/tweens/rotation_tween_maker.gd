class_name RotationTweenMaker

const MINIMAL_ROTATION_DURATION_FACTOR: float = 0.01

var _entity_to_rotate: Node3D = null
var _mesh_to_roll: MeshInstance3D = null

var _time_to_rotate_pi: float = 1.0
var _max_roll_in_pis: float = 1.0
var _roll_duration: float = 1.0

func _init(
	entity_to_rotate: Node3D,
	mesh_to_roll: MeshInstance3D,
	time_to_rotate_pi: float,
	max_roll_in_pis: float,
	roll_duration: float,
) -> void:
	_entity_to_rotate = entity_to_rotate
	_mesh_to_roll = mesh_to_roll
	_time_to_rotate_pi = time_to_rotate_pi
	_max_roll_in_pis = max_roll_in_pis
	_roll_duration = roll_duration

func make_main_rotation_tween(
	rotate_to_face: Vector2,
) -> Tween:
	var current_rotation := wrapf(_entity_to_rotate.rotation.z, -PI, PI)
	var target_angle := atan2(-rotate_to_face.x, rotate_to_face.y)
	var angle_delta := wrapf(target_angle - current_rotation, -PI, PI)
	var rotation_pi_ratio := maxf(absf(angle_delta) / PI, MINIMAL_ROTATION_DURATION_FACTOR)
	var tween_duration = _time_to_rotate_pi * rotation_pi_ratio

	var tween := _entity_to_rotate.create_tween()
	tween.set_process_mode(Tween.TweenProcessMode.TWEEN_PROCESS_PHYSICS)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_method(
		_set_entity_rotation, 
		current_rotation, 
		current_rotation + angle_delta, 
		tween_duration
	)
	tween.parallel().tween_method(
		_set_mesh_rotation, 
		_mesh_to_roll.rotation.y, 
		-angle_delta * _max_roll_in_pis, 
		_roll_duration
	)
	return tween

func make_roll_back_tween() -> Tween:
	var tween := _mesh_to_roll.create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_process_mode(Tween.TweenProcessMode.TWEEN_PROCESS_PHYSICS)
	tween.tween_method(
		_set_mesh_rotation, 
		_mesh_to_roll.rotation.y, 
		0.0, 
		_roll_duration
	)
	return tween

func _set_mesh_rotation(value: float) -> void: 
	if _mesh_to_roll:
		_mesh_to_roll.rotation.y = value

func _set_entity_rotation(value: float) -> void: 
	_entity_to_rotate.rotation.z = value
