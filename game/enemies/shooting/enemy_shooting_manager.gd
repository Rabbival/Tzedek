class_name EnemyShootingManager

const EnemyState = EnemyStateManager.EnemyState

var _enemy: Enemy = null
var _target_tracker: TargetTracker = null
var _state_manager: EnemyStateManager = null
var _config: EnemyShootingConfig = null
var _guns: Array[Gun] = []

func _init(
	enemy: Enemy,
	state_manager: EnemyStateManager,
	target_tracker: TargetTracker,
	config: EnemyShootingConfig,
	guns: Array[Gun]
) -> void:
	_enemy = enemy
	_target_tracker = target_tracker
	_state_manager = state_manager
	_config = config
	_guns = guns
	
	for gun in guns:
		gun.configure(config)
	
	state_manager.enemy_state_set_to.connect(
		_on_enemy_state_set
	)

func _on_enemy_state_set(
	new_state: EnemyState
) -> void:
	var warm_up := false
	match new_state:
		EnemyState.IDLE:
			warm_up = false
		EnemyState.ATTACKING:
			warm_up = true
	for gun in _guns:
		gun.fire_shooting_readiness_tween(warm_up)
	
func handle_physics_process(_delta: float) -> void:
	if !_should_run_gun_seek():
		return
		
	var target_position = _target_tracker.last_track_location().location
	var picked_gun := _pick_gun_to_shoot_from(target_position)
	_face_and_shoot(picked_gun, target_position)
	
func _should_run_gun_seek() -> bool:
	return (!_guns.is_empty() 
		and _state_manager._current_state == EnemyState.ATTACKING
		and _target_tracker.last_track_location())
	
func _pick_gun_to_shoot_from(target_position: Vector3) -> Gun:
	var direction_to_target := (target_position - _enemy.global_position).normalized()
	var available_guns: Array[Gun] = []
	for gun in _guns:
		if gun.ready():
			available_guns.push_back(gun)
	if !available_guns.is_empty():
		return _closest_facing_gun(direction_to_target, available_guns)
	else:
		return _closest_to_loaded_gun()
		
func _closest_facing_gun(direction: Vector3, guns: Array[Gun]) -> Gun:
	var closest_gun: Gun = guns.get(0)
	var closest_angle_size = PI
	for gun in guns:
		var angle := gun.basis.y.signed_angle_to(direction, Vector3.BACK)
		if absf(angle) < closest_angle_size:
			closest_angle_size = angle
			closest_gun = gun
	return closest_gun
		
func _closest_to_loaded_gun() -> Gun:
	var closest_to_loaded_gun = _guns.get(0)
	var highest_shooting_readiness = 0.0
	for gun in _guns:
		if gun._shooting_readiness > highest_shooting_readiness:
			highest_shooting_readiness = gun._shooting_readiness
			closest_to_loaded_gun = closest_to_loaded_gun
	return closest_to_loaded_gun
		
func _face_and_shoot(gun: Gun, target_position: Vector3) -> void:
#	TODO: rotate to face target with gun
# 	rotation should have a speed and not a duration
	
#	DEBUG , dummy
	await  Game.get_tree().create_timer(1.0).timeout
	
	if gun.ready():
		gun.shoot_and_reload()
