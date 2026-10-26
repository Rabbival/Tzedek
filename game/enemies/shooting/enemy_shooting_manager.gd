class_name EnemyShootingManager

const EnemyState = EnemyStateManager.EnemyState

var _config: EnemyShootingConfig = null

var _shooting_readiness: float = 0.0
var _target_tracker: TargetTracker = null
var _shooting_readiness_tween: Tween = null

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
			_cool_down()
		EnemyState.ATTACKING:
			_warm_up()
	
func handle_physics_process(_delta: float) -> void:
	if _shooting_readiness >= 1.0:
		_shoot()

func _cool_down() -> void:
	pass
	
func _warm_up() -> void:
	pass
	
func _shoot() -> void:
	var target := _target_tracker._tracked_target
	if !target:
		return
	var target_position := target.global_position
	print("target position is ", target_position)
#	TODO: shoot at target, force cooldown after
#		force cooldown by changing state using state manager signal?
