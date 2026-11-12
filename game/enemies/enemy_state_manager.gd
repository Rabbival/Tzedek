class_name EnemyStateManager

enum EnemyState{
	SPAWNING = -1,
	IDLE = 0,
	ATTACKING = 1,
	STUNNED = 2
}

signal finish_acting_if_no_target
signal enemy_state_set_to(
	previous_state: EnemyState,
	state: EnemyState
)

var _current_state: EnemyState = EnemyState.SPAWNING
var _previous_state: EnemyState = EnemyState.IDLE

var _target_tracker: TargetTracker = null

var _ongoing_state_reverter: Timer = null

func _init(target_tracker: TargetTracker, spawn_duration: float) -> void:
	_target_tracker = target_tracker
	
	_current_state = EnemyState.SPAWNING
	_previous_state = EnemyState.IDLE
	
	target_tracker.tracked_target_changed.connect(
		_on_tracked_target_change
	)
	finish_acting_if_no_target.connect(_on_done_acting)
	enemy_state_set_to.connect(_on_state_change)
	
	_spawn_state_reverter(spawn_duration)
	
func set_state_for_a_time(
	new_state: EnemyState,
	duration: float
) -> void:
	if !_ongoing_state_reverter:
		_previous_state = _current_state
	_set_state(new_state)
	_spawn_state_reverter(duration)
	
func _spawn_state_reverter(duration: float) -> void:
	if _ongoing_state_reverter:
		_ongoing_state_reverter.queue_free()
	
	_ongoing_state_reverter = Timer.new()
	_target_tracker.add_child(_ongoing_state_reverter)
	_ongoing_state_reverter.wait_time = duration
	_ongoing_state_reverter.one_shot = true
	_ongoing_state_reverter.start()
	_ongoing_state_reverter.timeout.connect(_revert_state_to_previous)
	
func _revert_state_to_previous() -> void:
	_ongoing_state_reverter = null
	_set_state(_previous_state)

func _on_tracked_target_change(
	new_target: Trackable,
	_tracker: TargetTracker
) -> void:
	if _current_state == EnemyState.IDLE and new_target:
		_set_state(EnemyState.ATTACKING)

func _on_done_acting() -> void:
	if _target_tracker._tracked_target:
		return
	match _current_state:
		EnemyState.ATTACKING:
			_set_state(EnemyState.IDLE)
		EnemyState.STUNNED:
			_previous_state = EnemyState.IDLE

func _on_state_change(
	previous_state: EnemyState,
	state: EnemyState
) -> void:
	if (
		state == EnemyState.IDLE 
		and previous_state == EnemyState.SPAWNING
		and _target_tracker.has_target()
	):
		_set_state(EnemyState.ATTACKING)

func _set_state(new_state: EnemyState) -> void:
	if _current_state == new_state:
		return
		
	var previous_state := _current_state
	_current_state = new_state
	enemy_state_set_to.emit(
		previous_state,
		new_state
	)
