extends Node3D

const DEPTH_OFFSET_FROM_CAMERA: float = -1.0
const MAGIC_CONSTRAINT_NUMBER: float = 0.15

signal mouse_position_updated(new_position: Vector2)

@export var _mouse_sensitivity: float = 1.0

var _camera: GameplayCamera = null
var _constraints: Constraints2D = Constraints2D.new()
var _camera_default_zoom: float = 1.0
var _active: bool = false

func _ready() -> void:
	Game.controller_connected_toggled.connect(_on_controller_connected_toggle)
	_on_controller_connected_toggle(Game.controller_connected())
	
func _on_controller_connected_toggle(connected: bool) -> void:
	if connected and _active:
		_deactivate()
	elif !connected and !_active: 
		_activate()
		
func _deactivate() -> void:
	_active = false
	Input.mouse_mode =  Input.MOUSE_MODE_VISIBLE
	
	Game.game_camera_set.disconnect(_on_game_camera_set)
	
	Game.game_about_to_restart.disconnect(_root_to_game)
	Game.game_pause_toggled.disconnect(_on_game_pause_toggle)
	get_viewport().size_changed.disconnect(_on_viewport_size_change)
	
func _activate() -> void:
	_active = true
	Game.game_camera_set.connect(_on_game_camera_set)
	
	var level: Level = Game.get_level()
	if level:
		level.level_complete.connect(_root_to_game)
	else:
		Game.active_level_set.connect(
			func(l: Level):
				l.level_complete.connect(_root_to_game)
		)
		
	Game.game_about_to_restart.connect(_root_to_game)
	Game.game_pause_toggled.connect(_on_game_pause_toggle)
	get_viewport().size_changed.connect(_on_viewport_size_change)
	
	_disable_system_cursor()
#	In case you missed the first one
	_on_viewport_size_change()

func _on_game_camera_set(camera: GameplayCamera) -> void:
	_camera = camera
	if camera:
		self.reparent.call_deferred(camera)
		position = Vec2.extend(Vector2.ZERO, DEPTH_OFFSET_FROM_CAMERA)
		if camera is GameplayCamera:
			_camera_default_zoom = camera.size
			camera.camera_zoom_changed.connect(_on_zoom_change)
	else:
		self.reparent(Game)
	
func _on_zoom_change(_zoom: float) -> void:
	_on_viewport_size_change()
	_clamp_and_update_mouse_position(Vec3.truncate(position))
	
func _root_to_game() -> void:
	self.reparent(Game)
	
func _on_viewport_size_change() -> void:
	var zoom_ratio := 1.0
	if _camera:
		zoom_ratio = _camera.size / _camera_default_zoom
	var rect_size := get_viewport().get_visible_rect().size
	_constraints = Constraints2D.from_rectangle_size(rect_size * MAGIC_CONSTRAINT_NUMBER * zoom_ratio)
	
func _disable_system_cursor():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_game_pause_toggle(paused: bool) -> void:
	if paused:
		Input.mouse_mode =  Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	if Game.is_paused() or !_active:
		return

	if event is InputEventMouseMotion:
		var delta: Vector2 = _mouse_sensitivity * event.screen_relative
		delta.y *= -1.0
		var unclamped_position := Vec3.truncate(self.position) + delta
		_clamp_and_update_mouse_position(unclamped_position)
		
func _clamp_and_update_mouse_position(unclamped_position: Vector2) -> void:
	var clamped_position := _constraints.clamp(unclamped_position)
	var full_position := Vec2.extend(clamped_position, DEPTH_OFFSET_FROM_CAMERA)
	if full_position != position:
		position = full_position
		mouse_position_updated.emit(Vec3.truncate(global_position))
	
	
