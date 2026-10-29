class_name EnemyShootingManager

const EnemyState = EnemyStateManager.EnemyState

var _guns: Array[Gun] = []

func _init(
	enemy: Enemy,
	state_manager: EnemyStateManager,
	target_tracker: TargetTracker,
	config: EnemyShootingConfig,
	guns: Array[Gun]
) -> void:
	_guns = guns
	
	for gun in guns:
		gun.configure(
			enemy,
			target_tracker,
			config,
		)
	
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
#	TODO: pick a gun and spawn rotation tween to face target
	dummy_fn()
	
func dummy_fn() -> void:
	for gun in _guns:
		if gun._shooting_readiness >= 1.0:
			gun.shoot_and_reload()
