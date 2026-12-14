class_name EnemyMovement

const EnemyState = EnemyStateManager.EnemyState

var _enemy: Enemy = null
var _config: EnemyMovementConfig = null
var _rotation_tween_maker: RotationTweenMaker = null
var _shooting_manager: EnemyShootingManager = null
var _state_manager: EnemyStateManager = null

var _ongoing_rotation: Tween = null
var _velocity_damper: VelocityDamper = null
var _movement_target: HeapedVector3 = null
var _movement_target_accumulated_velocity: HeapedVector3 = null

func _init(
	enemy: Enemy,
	main_mesh: MeshInstance3D,
	config: EnemyMovementConfig,
	shooting_manager: EnemyShootingManager,
	state_manager: EnemyStateManager,
	damage_manager: EnemyDamageManager
) -> void:
	_enemy = enemy
	_config = config
	_shooting_manager = shooting_manager
	_state_manager = state_manager
	
	_rotation_tween_maker = RotationTweenMaker.new(
		_enemy,
		main_mesh,
		_config.rotation_maker_config
	)
	
	shooting_manager.decided_to_use_gun.connect(_on_gun_pick)
	_enemy._state_manager.enemy_state_set_to.connect(
		_toggle_tween_pause_by_state
	)
	_enemy.target_tracker.tracked_target_changed.connect(
		_on_target_changed
	)
	
	_velocity_damper = VelocityDamper.new(
		_enemy, 
		_config.velocity_damp_factor
	)
	_enemy.add_child(_velocity_damper)
	damage_manager._damage_taker.killed.connect(_on_enemy_killed)
	
func _on_enemy_killed(_by: DamageCauser) -> void:
	_velocity_damper.queue_free()
	_velocity_damper = null
	
func handle_physics_process(delta: float) -> void:
	_damp_accumulated_velocity(delta)
	_move_to_target(delta)
	#_show_movement_target()

func _damp_accumulated_velocity(time_delta: float) -> void:
	if _movement_target_accumulated_velocity and _velocity_damper:
		var tracked_velocity := _movement_target_accumulated_velocity.vec
		var damped_velocity := _velocity_damper.damped_velocity(
			tracked_velocity,
			time_delta
		)
		_movement_target_accumulated_velocity.vec = damped_velocity
		
func _move_to_target(delta: float) -> void:
	if _enemy.state_is(EnemyState.STUNNED):
		return
	if _movement_target:
		var target_location := _movement_target.vec
		var location_delta := target_location - _enemy.position
		if location_delta.length() <= _config.close_enough_to_targert_distance:
			_declare_movement_done()
		else:
			_move_towards_target(
				location_delta,
				delta
			)

func _declare_movement_done() -> void:
	_state_manager.finish_acting_if_no_target.emit()
	_movement_target = null
	_movement_target_accumulated_velocity = null

func _move_towards_target(
	location_delta: Vector3,
	time_delta: float
) -> void:
	var step := time_delta * _config.movement_speed * location_delta.normalized() 
	var clamped_step = _clamp_to_movement_velocity(step)
	if _movement_target_accumulated_velocity:
		_movement_target_accumulated_velocity.vec += clamped_step
	else:
		_movement_target_accumulated_velocity = HeapedVector3.new(clamped_step)
	_enemy.velocity += clamped_step
	
func _clamp_to_movement_velocity(
	unclamped_step: Vector3
) -> Vector3:
	if _movement_target_accumulated_velocity:
		var tracked_velocity := _movement_target_accumulated_velocity.vec
		var unclamped_speed := tracked_velocity + unclamped_step
		var clamped_velocity := unclamped_speed.limit_length(
			_config.movement_speed
		)
		return clamped_velocity - tracked_velocity
	else:
		return unclamped_step.limit_length(
			_config.movement_speed
		)
	
func _on_gun_pick(
	gun: Gun, 
	target_position: Vector3
) -> void:
	var delta_to_target := Vec3.truncate(target_position - _enemy.global_position)
	_rotate_to_face_target_with_gun(gun, delta_to_target)
	_get_to_good_distance_from_target(
		gun, 
		delta_to_target,
		target_position
	)
		
func _rotate_to_face_target_with_gun(
	gun: Gun, 
	delta_to_target: Vector2
) -> void:
	if _ongoing_rotation:
		_ongoing_rotation.kill()

	var _gun_angle_to_enemy_up := gun.global_shooting_direction().signed_angle_to(
		_enemy.basis.y, 
		Vector3.BACK
	)
	var target_rotation := delta_to_target.rotated(_gun_angle_to_enemy_up)
	
	_ongoing_rotation = _rotation_tween_maker.make_main_rotation_tween(
		target_rotation
	)
	_ongoing_rotation.tween_callback(_on_main_rotation_tween_done)
		
func _on_main_rotation_tween_done() -> void:
	_ongoing_rotation = _rotation_tween_maker.make_roll_back_tween()
	_ongoing_rotation.tween_callback(
		func(): _ongoing_rotation = null
	)

	_shooting_manager.planned_gun_shot_request.emit()

func _get_to_good_distance_from_target(
	gun: Gun, 
	delta_to_target: Vector2,
	target_position: Vector3
) -> void:
	var distance := delta_to_target.length()
	var preferred := gun.preferred_distance()
	if preferred.in_range(distance):
		return
		
	var clamped_distance := preferred.clamp(distance)
	var direction_from_target := -delta_to_target.normalized()
	var movement_target_location := (
		Vec3.truncate(target_position) 
		+ clamped_distance * direction_from_target
	)
	_set_movement_target(HeapedVector3.new(
		Vec2.extend(movement_target_location, 0.0)
	))

func _toggle_tween_pause_by_state(
	_previous: EnemyState,
	state: EnemyState
) -> void:
	if _ongoing_rotation:
		if state == EnemyState.STUNNED:
			_ongoing_rotation.pause()
		else:
			_ongoing_rotation.play()

func _on_target_changed(
	new_target: Trackable,
	tracker: TargetTracker
) -> void:
	if !new_target:
		_set_movement_target(tracker.take_last_track_location())

func _set_movement_target(target: HeapedVector3) -> void:
	_movement_target = target

	#
#var last_mesh: MeshInstance3D = null
	#
#func _show_movement_target() -> void:
	#if !_movement_target:
		#return
	#if last_mesh:
		#last_mesh.queue_free()
		#
	#var sphere = MeshInstance3D.new()
	#sphere.mesh = SphereMesh.new()
	#sphere.mesh.radius = 2.0
	#sphere.mesh.height = 3.0
	#
	#var material = StandardMaterial3D.new()
	#material.albedo_color = Color.RED
	#material.roughness = 0.2
	#sphere.material_override = material
	#
	#Game.get_tree().root.add_child(sphere)
	#sphere.global_position = _movement_target.vec
	#last_mesh = sphere
	#
