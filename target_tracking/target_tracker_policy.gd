class_name TargetTrackerPolicy

enum TrackerPolicyType{
	CLOSEST = 0,
	NEWEST = 1
}

var _tracker: TargetTracker = null
var _policy_type: TrackerPolicyType = TrackerPolicyType.CLOSEST

var _trackables_encountered_in_order: Array[Trackable] = []
var _physics_process_handler: Callable = Callable()

func _init(
	tracker: TargetTracker,
	policy_type: TrackerPolicyType
) -> void:
	_tracker = tracker
	_policy_type = policy_type
	
	_config_by_policy_type(policy_type)
	
func _config_by_policy_type(
	policy_type: TrackerPolicyType
) -> void:
	match policy_type:
		TrackerPolicyType.CLOSEST:
			_physics_process_handler = closest_physics_process_handler
		TrackerPolicyType.NEWEST:
			_tracker.area_entered.connect(_on_area_entered)
			_tracker.area_exited.connect(_on_area_exited)
	
func _on_area_entered(area: Area3D) -> void:
	if area is Trackable:
		_trackables_encountered_in_order.push_back(area)
		_tracker.set_target_if_different(area)
		
func _on_area_exited(area: Area3D) -> void:
	if area is Trackable:
		_trackables_encountered_in_order = _trackables_encountered_in_order.filter(
			func(trackable): return area != trackable
		)
		if _tracker._tracked_target == area:
			_tracker.set_target_if_different(
				_trackables_encountered_in_order.pop_back()
			)
	
func closest_physics_process_handler() -> void:
	var trackable := find_closest_trackable()
	_tracker.set_target_if_different(trackable)

func find_closest_trackable() -> Trackable:
	var closest_trackable: Trackable = null
	var closest_trackable_distance := INF
	var overlapping_areas := _tracker.get_overlapping_areas()
	
	for area in overlapping_areas:
		if area is Trackable:
			var distance = area.global_position.distance_to(
					_tracker.global_position
				)
			if distance < closest_trackable_distance:
				closest_trackable_distance = distance
				closest_trackable = area
	return closest_trackable

func handle_physics_process() -> void:
	if _physics_process_handler:
		_physics_process_handler.call()
