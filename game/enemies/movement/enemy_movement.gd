class_name EnemyMovement

var _enemy: Enemy = null
var _config: EnemyMovementConfig = null
var _rotation_tween_maker: RotationTweenMaker = null
var _shooting_manager: EnemyShootingManager = null

var _ongoing_rotation: Tween = null
var _movement_target: HeapedLocation = null

func _init(
	enemy: Enemy,
	config: EnemyMovementConfig,
	shooting_manager: EnemyShootingManager
) -> void:
	_enemy = enemy
	_config = config
	_shooting_manager = shooting_manager
	
	_rotation_tween_maker = RotationTweenMaker.new(
		_enemy,
		_enemy.mesh,
		_config.rotation_maker_config
	)
	
	shooting_manager.decided_to_use_gun.connect(_on_gun_pick)
	
func handle_physics_process(delta: float) -> void:
	_move_to_target(delta)
		
func _move_to_target(delta: float) -> void:
#	TODO: return if stunned
	if _movement_target:
		var target_location = _movement_target.location
		var distance_to_target := _enemy.position.distance_to(target_location)
		if distance_to_target <= _config.close_enough_to_targert_distance:
			_movement_target = null
		else:
			_move_towards_target(
				target_location,
				delta
			)

func _move_towards_target(
	target: Vector3,
	time_delta: float
) -> void:
	var location_delta := target - _enemy.position
	var step := time_delta * _config.movement_speed * location_delta.normalized() 
#		TODO: cap velocity
	_enemy.velocity += step
	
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
	_movement_target = HeapedLocation.new(
		Vec2.extend(movement_target_location, 0.0)
	)
