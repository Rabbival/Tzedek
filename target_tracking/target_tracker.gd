extends Area3D
class_name TargetTracker

const PolicyType = TargetTrackerPolicy.TrackerPolicyType

signal tracked_target_changed(new_target: Trackable)

@export var policy_type: PolicyType = PolicyType.CLOSEST 

var _tracked_target: Trackable = null
var _last_track_location: LastTrackLocation = null
var _policy: TargetTrackerPolicy = null

func _ready() -> void:
	_tracked_target = null
	_policy = TargetTrackerPolicy.new(
		self,
		policy_type
	)
	
func _physics_process(_delta: float) -> void:
	if _tracked_target:
		_last_track_location = LastTrackLocation.new(
			_tracked_target.global_position
		)
	_policy.handle_physics_process()
	
func set_target_if_different(new_target: Trackable) -> void:
	if _tracked_target == new_target:
		return
	_tracked_target = new_target
	tracked_target_changed.emit(_tracked_target)
	
func last_track_location() -> LastTrackLocation:
	return _last_track_location
