extends Camera3D
class_name BackgroundCamera

var _next_point_index: int = 0
var _path_vertexes: Array[BackgroundCameraPathVertex] = []
var _position_tween: Tween = null
var _rotation_tween: Tween = null

func _ready() -> void:
	Game.active_level_set.connect(_on_level_set)
	
func _on_level_set(level: Level) -> void:
	if !level:
		return
		
	_path_vertexes = level.background_camera_path
	level.background_camera_advance_requested.connect(_advance)
	_advance()

func _advance() -> void:
	var next_point: BackgroundCameraPathVertex = _path_vertexes.get(_next_point_index)
	if next_point:
#		DEBUG
		print("transitioning to: ", next_point.name)
		
		_next_point_index += 1
		_go_to_point(next_point)
		
		
#	DEBUG
	else:
		print("there is no further point to transition to")

func _go_to_point(next_point: BackgroundCameraPathVertex) -> void:
	var target_position := next_point.position
	var target_rotation := next_point.rotation
	var duration = next_point.duration_to_transition_here
	
	if _position_tween:
		_position_tween.kill()
	if _rotation_tween:
		_rotation_tween.kill()
	
	_position_tween = create_tween()
	_rotation_tween = create_tween()
	_position_tween.set_ease(Tween.EASE_OUT)
	_position_tween.set_trans(Tween.TRANS_QUAD)
	_rotation_tween.set_ease(Tween.EASE_OUT)
	_rotation_tween.set_trans(Tween.TRANS_QUAD)
	_position_tween.tween_method(
		_set_position, 
		position, 
		target_position,
		duration
	)
	_rotation_tween.tween_method(
		_set_rotation, 
		rotation, 
		target_rotation,
		duration
	)
	_position_tween.tween_callback(_on_tweens_done)
	
func _set_position(updated_position: Vector3) -> void:
	global_position = updated_position
	
func _set_rotation(updated_rotation: Vector3) -> void:
	global_rotation = updated_rotation
	
func _on_tweens_done() -> void:
	_position_tween = null
	_rotation_tween = null
	
	
