class_name EnemyShootingManager

const EnemyState = EnemyStateManager.EnemyState

signal decided_to_use_gun(gun: Gun, target: Vector3)
signal planned_gun_shot_request

var _enemy: Enemy = null
var _target_tracker: TargetTracker = null
var _state_manager: EnemyStateManager = null
var _config: EnemyShootingConfig = null
var _guns: Array[Gun] = []
var _time_to_rotate_pi: float = 1.0

var _next_gun_to_shoot_from: Gun = null
var _currently_aiming_and_shooting: bool = false

func _init(
	enemy: Enemy,
	state_manager: EnemyStateManager,
	target_tracker: TargetTracker,
	config: EnemyShootingConfig,
	guns: Array[Gun],
	time_to_rotate_pi: float
) -> void:
	_enemy = enemy
	_target_tracker = target_tracker
	_state_manager = state_manager
	_config = config
	_guns = guns
	_time_to_rotate_pi = time_to_rotate_pi
	
	for gun in guns:
		gun.configure(config.gun_config)
	
	state_manager.enemy_state_set_to.connect(
		_on_enemy_state_set
	)
	planned_gun_shot_request.connect(_on_planned_gun_shot_request)
	
	_currently_aiming_and_shooting = false

func _on_enemy_state_set(
	_previous: EnemyState,
	new_state: EnemyState
) -> void:
	var warm_up := false
	match new_state:
		EnemyState.IDLE:
			warm_up = false
		EnemyState.ATTACKING:
			warm_up = true
		_:
			return
			
	for gun in _guns:
		gun.fire_shooting_readiness_tween(warm_up)
		gun.toggle_tween_pause_by_state(new_state)
	
func handle_physics_process(_delta: float) -> void:
	if !_should_run_gun_seek():
		return

	var target_position := _target_tracker.last_track_location().vec
	_next_gun_to_shoot_from = _pick_gun_to_shoot_from(target_position)
	if _next_gun_to_shoot_from:
		_currently_aiming_and_shooting = true
		decided_to_use_gun.emit(_next_gun_to_shoot_from, target_position)
	
func _should_run_gun_seek() -> bool:
	return (!_currently_aiming_and_shooting
		and !_guns.is_empty() 
		and _state_manager._current_state == EnemyState.ATTACKING
		and _target_tracker.last_track_location())
	
func _pick_gun_to_shoot_from(target_position: Vector3) -> Gun:
	var quickest_to_use_gun: Gun =  _guns.get(0)
	var quickest_gun_availability_time := INF
	for gun in _guns:
		var rotation_time := time_for_gun_to_face_target(gun, target_position)
		var time_until_ready_to_shoot := (
			(1.0 - gun._shooting_readiness)
			* gun._config.shot_charge_duration 
		) 
		var time_to_availability := maxf(rotation_time, time_until_ready_to_shoot)
		if time_to_availability < quickest_gun_availability_time:
			quickest_gun_availability_time = time_to_availability
			quickest_to_use_gun = gun
	return quickest_to_use_gun

func time_for_gun_to_face_target(gun: Gun, target_position: Vector3) -> float:
	var line_to_target := target_position - _enemy.global_position
	var signed_angle_to_target := gun.global_shooting_direction().signed_angle_to(
		line_to_target, 
		Vector3.BACK
	)
	var fraction_of_pi := absf(signed_angle_to_target) / PI
	return fraction_of_pi * _time_to_rotate_pi

func _on_planned_gun_shot_request() -> void:
	_currently_aiming_and_shooting = false
	
	if _next_gun_to_shoot_from and _next_gun_to_shoot_from.ready():	
		_next_gun_to_shoot_from.shoot_and_reload()
		_next_gun_to_shoot_from = null
		
