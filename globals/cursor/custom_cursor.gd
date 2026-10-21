extends Node3D

const DEPTH_OFFSET_FROM_CAMERA: float = -1.0

@export var _mouse_sensitivity: float = 0.1

var _constraints: Constraints2D = Constraints2D.new()

func _ready() -> void:
	Game.game_camera_set.connect(_on_game_camera_set)
	get_viewport().size_changed.connect(_on_viewport_size_change)
	
	_disable_system_cursor()
	

func _on_game_camera_set(camera: Camera3D) -> void:
	self.reparent.call_deferred(camera)
	position = Vector3(0.0, DEPTH_OFFSET_FROM_CAMERA, 0.0)
	
func _on_viewport_size_change() -> void:
	#	DEBUG
	return
	
	var rect_size = get_viewport().get_visible_rect().size
	_constraints = Constraints2D.from_rectangle_size(rect_size / Game.get_camera().position.y)
#	DEBUG
	print(_constraints.to_string())
	
func _disable_system_cursor():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("RELEASE_MOUSE"):
		Input.mouse_mode =  Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseMotion:
		var delta: Vector2 = _mouse_sensitivity * event.screen_relative
		var unclamped_position := Vec3.truncate(self.position) + delta
		var clamped_position = _constraints.clamp(unclamped_position)
		position = Vec2.extend(clamped_position, DEPTH_OFFSET_FROM_CAMERA)
		
#		DEBUG
		print(
			"unclamped_position: ", 
			unclamped_position, 
			" clamped_position: ", 
			clamped_position
		)
