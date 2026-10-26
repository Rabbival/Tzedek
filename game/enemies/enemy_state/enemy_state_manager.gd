class_name EnemyStateManager

enum EnemyState{
	IDLE = 0,
	SHOOTING = 1
}

var _current_state: EnemyState = EnemyState.IDLE
var _target_tracker: TargetTracker = null

func _init(enemy: Enemy) -> void:
	_current_state = EnemyState.IDLE
	_target_tracker = enemy.target_tracker
	
	_target_tracker.tracked_target_changed.connect(
		_on_tracked_target_change
	)

func _on_tracked_target_change(new_target: Trackable) -> void:
	match _current_state:
		EnemyState.IDLE:
			if new_target:
				_current_state = EnemyState.SHOOTING
		EnemyState.SHOOTING:
			if !new_target:
				_current_state = EnemyState.IDLE

func handle_physics_process(_delta: float) -> void:
	match _current_state:
		EnemyState.IDLE:
			return
		EnemyState.SHOOTING:
			print("shootin at ", _target_tracker._tracked_target.global_position)
	
	
	
	
	
	
