class_name EnemyShootingManager

const EnemyState = EnemyStateManager.EnemyState

var _config: EnemyShootingConfig = null

var _shooting_readiness: float = 0.0
var _target_tracker: TargetTracker = null

func _init(
	state_manager: EnemyStateManager,
	target_tracker: TargetTracker,
	config: EnemyShootingConfig
) -> void:
	_config = config
	_target_tracker = target_tracker
	
	state_manager.enemy_state_set_to.connect(
		_on_enemy_state_set
	)
	
	_shooting_readiness = 0.0

func _on_enemy_state_set(
	new_state: EnemyState
) -> void:
	match new_state:
		EnemyState.IDLE:
			pass
		EnemyState.ATTACKING:
			pass
	
func handle_physics_process(delta: float) -> void:
	pass
