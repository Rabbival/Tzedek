extends Area3D
class_name TargetTracker

signal tracked_target_changed(new_target: Trackable)

var _tracked_target: Trackable = null

func _ready() -> void:
	_tracked_target = null
	
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	
func _on_area_entered(area: Area3D) -> void:
	if area is Trackable and !_tracked_target:
		_set_tracked_target(area)
		
func _on_area_exited(area: Area3D) -> void:
	if _tracked_target == area:
		_set_tracked_target(null)
	
func _set_tracked_target(new_target: Trackable) -> void:
	_tracked_target = new_target
	tracked_target_changed.emit(_tracked_target)
	
