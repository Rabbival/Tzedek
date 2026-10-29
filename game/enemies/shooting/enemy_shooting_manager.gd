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
	var quickest_to_use_gun: Gun =  _guns.get(0)
	var quickest_gun_availability_time := INF
	for gun in _guns:
		var rotation_time := time_for_gun_to_face_target(gun, target_position)
		var time_until_ready_to_shoot := (1.0 - gun._shooting_readiness) * _config.shot_charge_duration 
		var time_to_availability := maxf(rotation_time, time_until_ready_to_shoot)
		if time_to_availability < quickest_gun_availability_time:
			quickest_gun_availability_time = time_to_availability
			quickest_to_use_gun = gun
	return quickest_to_use_gun
		
func _face_and_shoot(gun: Gun, target_position: Vector3) -> void:
#	TODO: rotate to face target with gun
# 	rotation should have a speed and not a duration
	
#	DEBUG , dummy
	await  Game.get_tree().create_timer(1.0).timeout
	
	if gun.ready():
		gun.shoot_and_reload()

func time_for_gun_to_face_target(gun: Gun, target_position: Vector3) -> float:
	var line_to_target = target_position - gun.global_position
	var angle_to_target = gun.basis.y.signed_angle_to(line_to_target, Vector3.BACK)
	return (angle_to_target / PI) * _config.time_to_rotate_pi
