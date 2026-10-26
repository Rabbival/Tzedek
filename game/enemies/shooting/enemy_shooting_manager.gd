class_name EnemyShootingManager

const EnemyState = EnemyStateManager.EnemyState

func _init(enemy: Enemy) -> void:
	enemy._state_manager.enemy_state_set_to.connect(
		_on_enemy_state_set
	)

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
