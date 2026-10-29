class_name EnemyShootingManager

const EnemyState = EnemyStateManager.EnemyState

var _config: EnemyShootingConfig = null

var _enemy: Enemy = null
var _target_tracker: TargetTracker = null
var _guns: Array[Gun] = []

var _shooting_readiness: float = 0.0
var _shooting_readiness_tween: Tween = null

func _init(
	enemy: Enemy,
	state_manager: EnemyStateManager,
	target_tracker: TargetTracker,
	config: EnemyShootingConfig,
	guns: Array[Gun]
) -> void:
	_enemy = enemy
	_config = config
	_target_tracker = target_tracker
	_guns = guns
	
	state_manager.enemy_state_set_to.connect(
		_on_enemy_state_set
	)
	
	_shooting_readiness = 0.0

func _on_enemy_state_set(
	new_state: EnemyState
) -> void:
	match new_state:
		EnemyState.IDLE:
			_fire_shooting_readiness_tween(false)
		EnemyState.ATTACKING:
			_fire_shooting_readiness_tween(true)
	
func handle_physics_process(_delta: float) -> void:
	if _shooting_readiness >= 1.0:
		_shoot()
	elif !_shooting_readiness_tween:
		_fire_shooting_readiness_tween(true)

func _fire_shooting_readiness_tween(warm_up: bool) -> void:
	if _shooting_readiness_tween:
		_shooting_readiness_tween.kill()
		
	var target = 0.0
	if warm_up:
		target = 1.0	
			
	var delta_to_target = absf(target - _shooting_readiness)
	var change_duration = delta_to_target * _config.shot_charge_duration
	
	_shooting_readiness_tween = Game.get_scene_tree().create_tween()
	_shooting_readiness_tween.tween_method(
		_set_readiness_value, 
		_shooting_readiness, 
		target, 
		change_duration
	)
	_shooting_readiness_tween.tween_callback(_on_readiness_tween_end)
	
func _set_readiness_value(value: float) -> void:
	_shooting_readiness = value
	
func _on_readiness_tween_end() -> void:
	_shooting_readiness_tween = null
	
func _shoot() -> void:
	_shooting_readiness = 0.0
	var target := _target_tracker._tracked_target
	if !target:
		return
	var target_position := target.global_position
	var target_direction := (target_position - _enemy.position).normalized()
	_spawn_bullet(target_direction)

func _spawn_bullet(direction: Vector3) -> void:
	var bullet := _config.bullet_scene.instantiate()
	if bullet is Bullet:
		bullet.position = _enemy.position
		var angle_from_y = Vector3.UP.signed_angle_to(direction, Vector3.BACK)
		bullet.rotate_z(angle_from_y)
		Game.get_level().add_child(bullet)
