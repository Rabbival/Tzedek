class_name RotationTweenMaker

const MINIMAL_ROTATION_DURATION_FACTOR: float = 0.01

static func fire_rotation_tween(
	entity_to_rotate: Node3D,
	entity_mesh_to_roll: MeshInstance3D,
	rotate_to_face: Vector2,
	time_to_rotate_pi: float,
	max_roll_in_pis: float,
	roll_duration: float,
	ending_tween_reciever: Callable
) -> Tween:
	var set_entity_rotation = func(value: float): 
		if entity_to_rotate:
			entity_to_rotate.rotation.z = value
	var set_mesh_rotation = func(value: float): 
		if entity_mesh_to_roll:
			entity_mesh_to_roll.rotation.y = value
	
	var current_rotation := wrapf(entity_to_rotate.rotation.z, -PI, PI)
	var target_angle := atan2(-rotate_to_face.x, rotate_to_face.y)
	var angle_delta := wrapf(target_angle - current_rotation, -PI, PI)
	var rotation_pi_ratio := maxf(absf(angle_delta) / PI, MINIMAL_ROTATION_DURATION_FACTOR)
	var tween_duration = time_to_rotate_pi * rotation_pi_ratio

	var tween := Game.get_scene_tree().create_tween()
	tween.set_process_mode(Tween.TweenProcessMode.TWEEN_PROCESS_PHYSICS)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_method(
		set_entity_rotation, 
		current_rotation, 
		current_rotation + angle_delta, 
		tween_duration
	)
	tween.parallel().tween_method(
		set_mesh_rotation, 
		entity_mesh_to_roll.rotation.y, 
		-angle_delta * max_roll_in_pis, 
		roll_duration
	)
	tween.tween_callback(
	make_main_rotation_done_callback(
		entity_mesh_to_roll,
		set_mesh_rotation,
		roll_duration,
		ending_tween_reciever,
	))
	
	return tween

static func make_main_rotation_done_callback(
	entity_mesh_to_roll: MeshInstance3D,
	set_mesh_rotation: Callable,
	roll_duration: float,
	ending_tween_reciever: Callable
) -> Callable:
	return func():
		if !entity_mesh_to_roll:
			return 
			
		var tween = Game.get_scene_tree().create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.set_process_mode(Tween.TweenProcessMode.TWEEN_PROCESS_PHYSICS)
		tween.tween_method(
			set_mesh_rotation, 
			entity_mesh_to_roll.rotation.y, 
			0.0, 
			roll_duration
		)
		ending_tween_reciever.call(tween)
