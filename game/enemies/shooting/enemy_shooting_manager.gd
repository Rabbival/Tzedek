class_name EnemyShootingManager

const EnemyState = EnemyStateManager.EnemyState

var _enemy: Enemy = null
var _target_tracker: TargetTracker = null
var _state_manager: EnemyStateManager = null
var _config: EnemyShootingConfig = null
var _guns: Array[Gun] = []

var _ongoing_rotation: Tween = null
var _rotation_tween_maker: RotationTweenMaker = null
var _next_gun_to_shoot_from: Gun = null
var _currently_aiming_and_shooting: bool = false

#	TODO: move to movement manager
var _temp: EnemyMovementConfig = null

func _init(
	enemy: Enemy,
	state_manager: EnemyStateManager,
	target_tracker: TargetTracker,
	config: EnemyShootingConfig,
	guns: Array[Gun],
#	TODO: move to movement manager
	temp: EnemyMovementConfig
) -> void:
#	TODO: move
	_temp = temp
	
	_enemy = enemy
	_target_tracker = target_tracker
	_state_manager = state_manager
	_config = config
	_guns = guns
	
	_rotation_tween_maker = RotationTweenMaker.new(
		_enemy,
		_enemy.mesh,
		#	TODO: move to movement manager
		_temp.rotation_maker_config
	)
	
	for gun in guns:
		gun.configure(config.gun_config)
	
	state_manager.enemy_state_set_to.connect(
		_on_enemy_state_set
	)
	
	_currently_aiming_and_shooting = false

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

	_currently_aiming_and_shooting = true
	var target_position = _target_tracker.last_track_location().location
	_next_gun_to_shoot_from = _pick_gun_to_shoot_from(target_position)
	if _next_gun_to_shoot_from:
		_face_and_shoot(_next_gun_to_shoot_from, target_position)
	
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
	_currently_aiming_and_shooting = false
	
	if _next_gun_to_shoot_from and _next_gun_to_shoot_from.ready():	
		_next_gun_to_shoot_from.shoot_and_reload()
		_next_gun_to_shoot_from = null
		
	_ongoing_rotation = _rotation_tween_maker.make_roll_back_tween()
	_ongoing_rotation.tween_callback(
		func(): _ongoing_rotation = null
	)

func time_for_gun_to_face_target(gun: Gun, target_position: Vector3) -> float:
	var line_to_target = target_position - _enemy.global_position
	var signed_angle_to_target = gun.global_shooting_direction().signed_angle_to(
		line_to_target, 
		Vector3.BACK
	)
	var fraction_of_pi = absf(signed_angle_to_target) / PI
#	DEBUG
	var time_to_rotate_pi = _temp.rotation_maker_config.time_to_rotate_pi
	#var time_to_rotate_pi = _config.rotation_maker_config.time_to_rotate_pi
	return fraction_of_pi * time_to_rotate_pi
