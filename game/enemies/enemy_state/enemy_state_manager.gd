class_name EnemyStateManager

enum EnemyState{
	IDLE = 0,
	ATTACKING = 1,
	STUNNED = 2
}

signal enemy_state_set_to(state: EnemyState)

var _current_state: EnemyState = EnemyState.IDLE
var _previous_state: EnemyState = EnemyState.IDLE

var _target_tracker: TargetTracker = null

var _ongoing_state_reverter: Timer = null

func _init(target_tracker: TargetTracker) -> void:
	_target_tracker = target_tracker
	
	_current_state = EnemyState.IDLE
	_previous_state = EnemyState.IDLE
	
	target_tracker.tracked_target_changed.connect(
		_on_tracked_target_change
	)
	
func set_state_for_a_time(
	new_state: EnemyState,
	duration: float
) -> void:
	if !_ongoing_state_reverter:
		_previous_state = _current_state
	_set_state(new_state)
	_spawn_state_reverter(duration)
	
func _spawn_state_reverter(duration: float) -> void:
	
#	DEBUG
	print(duration)
	
	if _ongoing_state_reverter:
		_ongoing_state_reverter.queue_free()
	
	_ongoing_state_reverter = Timer.new()
	_target_tracker.add_child(_ongoing_state_reverter)
	_ongoing_state_reverter.wait_time = duration
	_ongoing_state_reverter.one_shot = true
	_ongoing_state_reverter.start()
	_ongoing_state_reverter.timeout.connect(_revert_state_to_previous)
	
func _revert_state_to_previous() -> void:
		
#	DEBUG
	print("done")
	
	_ongoing_state_reverter = null
	_current_state = _previous_state

func _on_tracked_target_change(new_target: Trackable) -> void:
	match _current_state:
		EnemyState.IDLE:
			if new_target:
				_set_state(EnemyState.ATTACKING)
		EnemyState.ATTACKING:
			if !new_target:
				_set_state(EnemyState.IDLE)

func _set_state(new_state: EnemyState) -> void:
#	DEBUG
	print("changing enemy state to ", new_state)
	
	_current_state = new_state
	enemy_state_set_to.emit(new_state)
