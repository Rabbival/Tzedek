class_name EnemyMovement

var _enemy: Enemy = null
var _config: EnemyMovementConfig = null
var _rotation_tween_maker: RotationTweenMaker = null
var _shooting_manager: EnemyShootingManager = null

var _ongoing_rotation: Tween = null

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
	
func _on_gun_pick(
	gun: Gun, 
	target_position: Vector3
) -> void:
	var delta_to_target := Vec3.truncate(target_position - _enemy.global_position)
	_rotate_to_face_target_with_gun(gun, delta_to_target)
	_get_to_good_distance_from_target(gun, delta_to_target)
		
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
	delta_to_target: Vector2
) -> void:
	var distance := delta_to_target.length()
	var preferred := gun.preferred_distance()
	if preferred.in_range(distance):
		return
		
#	TODO: save preferred target in a var then
# 	process it in physics process
	
