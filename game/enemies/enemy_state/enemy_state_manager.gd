class_name EnemyStateManager

enum EnemyState{
	IDLE = 0,
	ATTACKING = 1
}

signal enemy_state_set_to(state: EnemyState)

var _current_state: EnemyState = EnemyState.IDLE

func _init(target_tracker: TargetTracker) -> void:
	_current_state = EnemyState.IDLE
	
	target_tracker.tracked_target_changed.connect(
		_on_tracked_target_change
	)

func _on_tracked_target_change(new_target: Trackable) -> void:
	match _current_state:
		EnemyState.IDLE:
			if new_target:
				_set_state(EnemyState.ATTACKING)
		EnemyState.ATTACKING:
			if !new_target:
				_set_state(EnemyState.IDLE)

func _set_state(new_state: EnemyState) -> void:
	_current_state = new_state
	enemy_state_set_to.emit(new_state)
