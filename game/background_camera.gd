extends Camera3D
class_name BackgroundCamera

var _next_point_index: int = 0
var _path_vertexes: Array[Node3D] = []

func _ready() -> void:
	Game.active_level_set.connect(_on_level_set)
	
func _on_level_set(level: Level) -> void:
	if !level:
		return
		
	_path_vertexes = level.background_camera_path
	level.level_complete.connect(_advance)

func _advance() -> void:
	var next_point: Node3D = _path_vertexes.get(_next_point_index)
	if next_point:
		_next_point_index += 1
		_go_to_point(next_point)

func _go_to_point(next_point: Node3D) -> void:
	var target_position := next_point.position
	var target_rotation := next_point.rotation
	
	#if _ongoing_time_scaler:
		#_ongoing_time_scaler.kill()
	#
	#_ongoing_time_scaler = Game.get_scene_tree().create_tween()
	#_ongoing_time_scaler.set_ignore_time_scale(true)
	#_ongoing_time_scaler.tween_method(
		#_set_scale_when_ongoing, 
		#_time_scale_when_ongoing, 
		#clampf(target, 0.0, 1.0),
		#duration
	#)
	#_ongoing_time_scaler.tween_callback(_on_time_scaler_done)
	
	
	
