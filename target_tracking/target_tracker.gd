extends Area3D
class_name TargetTracker

const Policy = TargetTrackerPolicy.TrackerPolicy

signal tracked_target_changed(new_target: Trackable)

@export var policy: Policy = Policy.CLOSEST 

var _tracked_target: Trackable = null
var _last_track_location: LastTrackLocation = null

func _ready() -> void:
	_tracked_target = null
	
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	
func _physics_process(_delta: float) -> void:
	if _tracked_target:
		_last_track_location = LastTrackLocation.new(
			_tracked_target.global_position
		)
	
func _on_area_entered(area: Area3D) -> void:
	if area is Trackable and !_tracked_target:
		_set_tracked_target(area)
		
func _on_area_exited(area: Area3D) -> void:
	if _tracked_target == area:
		_set_tracked_target(null)
	
func _set_tracked_target(new_target: Trackable) -> void:
	_tracked_target = new_target
	tracked_target_changed.emit(_tracked_target)
	
func last_track_location() -> LastTrackLocation:
	return _last_track_location
