extends Area3D
class_name TargetTracker

const PolicyType = TargetTrackerPolicy.TrackerPolicyType

signal tracked_target_changed(
	new_target: Trackable,
	target_tracker: TargetTracker
)

@export var policy_type: PolicyType = PolicyType.CLOSEST 

var _tracked_target: Trackable = null
var _last_track_location: HeapedVector3 = null
var _policy: TargetTrackerPolicy = null
var _active: bool = true

func _ready() -> void:
	_tracked_target = null
	_policy = TargetTrackerPolicy.new(
		self,
		policy_type
	)
	
func _physics_process(_delta: float) -> void:
	if !_active:
		return 
		
	if _tracked_target:
		_last_track_location = HeapedVector3.new(
			_tracked_target.global_position
		)
	_policy.handle_physics_process()
	
func set_target_if_different(new_target: Trackable) -> void:
	if _tracked_target == new_target:
		return
	_tracked_target = new_target
	tracked_target_changed.emit(
		_tracked_target,
		self
	)
	
func last_track_location() -> HeapedVector3:
	return _last_track_location
	
func take_last_track_location() -> HeapedVector3:
	var last_location = _last_track_location
	_last_track_location = null
	return last_location

func has_target() -> bool:
	return _tracked_target != null
	
func set_active(active: bool) -> void:
	monitoring = active
	monitorable = active
	_active = active
