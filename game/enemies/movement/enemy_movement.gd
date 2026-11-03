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
	
	shooting_manager.decided_to_use_gun.connect(_face_and_shoot)
	
		
func _face_and_shoot(gun: Gun, target_position: Vector3) -> void:
	if _ongoing_rotation:
		_ongoing_rotation.kill()

	var _gun_angle_to_enemy_up := gun.global_shooting_direction().signed_angle_to(
		_enemy.basis.y, 
		Vector3.BACK
	)
	var direction_to_target := Vec3.truncate(target_position - _enemy.global_position)
	var target_rotation := direction_to_target.rotated(_gun_angle_to_enemy_up)
	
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
