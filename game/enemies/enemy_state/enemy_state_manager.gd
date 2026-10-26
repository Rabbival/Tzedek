class_name EnemyStateManager

enum EnemyState{
	IDLE = 0,
	SHOOTING = 1
}

var _current_state: EnemyState = EnemyState.IDLE

func _init() -> void:
	_current_state = EnemyState.IDLE

func handle_physics_process(_delta: float) -> void:
	match _current_state:
		EnemyState.IDLE:
			pass
		EnemyState.SHOOTING:
			pass
