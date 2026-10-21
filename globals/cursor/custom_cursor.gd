extends Node3D

const DEPTH_OFFSET_FROM_CAMERA: float = -10.0

signal mouse_position_updated(new_position: Vector2)

@export var _mouse_sensitivity: float = 0.1

var _constraints: Constraints2D = Constraints2D.new()

func _ready() -> void:
	Game.game_camera_set.connect(_on_game_camera_set)
	get_viewport().size_changed.connect(_on_viewport_size_change)
	
	_disable_system_cursor()
	

func _on_game_camera_set(camera: Camera3D) -> void:
	self.reparent.call_deferred(camera)
	position =Vec2.extend(Vector2.ZERO, DEPTH_OFFSET_FROM_CAMERA)
	
func _on_viewport_size_change() -> void:
	var rect_size = get_viewport().get_visible_rect().size
	_constraints = Constraints2D.from_rectangle_size(rect_size / Game.get_camera().position.z)
	
func _disable_system_cursor():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("TOGGLE_OS_CURSOR"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode =  Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion:
		var delta: Vector2 = _mouse_sensitivity * event.screen_relative
		delta.y *= -1.0
		var unclamped_position := Vec3.truncate(self.position) + delta
		var clamped_position := _constraints.clamp(unclamped_position)
		var full_position := Vec2.extend(clamped_position, DEPTH_OFFSET_FROM_CAMERA)
		if full_position != position:
			position = full_position
			mouse_position_updated.emit(CustomCursor.position_on_player_plane())
			
func position_on_player_plane() -> Vector2:
	var camera_position: Vector3 = Game.get_camera().position
	var z_from_camera := absf(DEPTH_OFFSET_FROM_CAMERA)
	var camera_z_from_player_plane := camera_position.z
	var camera_center := Vec3.truncate(camera_position)
	var normalized_distance_from_camera = Vec3.truncate(position) / z_from_camera
	var cursor_offset_on_player_plane = normalized_distance_from_camera * camera_z_from_player_plane
	return camera_center + cursor_offset_on_player_plane
	
	
	
