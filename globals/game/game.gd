extends Node

signal game_camera_set(camera: Camera3D)
signal game_scene_tree_set(scene_tree: SceneTree)
signal active_level_set(level: Level)

signal game_about_to_restart
signal game_pause_toggled(paused: bool)
signal controller_connected_toggled(connected: bool)

@export var levels_order: Array[LevelId.Id] = []
@export var fade_in_duration_on_game_start: float = 0.8
@export var fade_out_duration_on_manual_reset: float = 0.4

var _camera: GameplayCamera = null
var _active_scene_tree: SceneTree = null
var _active_level: Level = null
var _next_level_index: int = 0

var _paused: bool = false
var _first_process_ran: bool = false
var _controller_connected: bool = false

func _ready() -> void:
	_set_scene_tree(get_tree())
	
	GlobalSignals.game_reset_request.connect(_reset_game)
	Transitioner.ready.connect(_fade_out_and_load_next_level)
	
func _fade_out_and_load_next_level() -> void:
	if _next_level_index >= levels_order.size():
		return
		
	if _next_level_index > 0:
		var transition = Transitioner.perform_transition(true, fade_out_duration_on_manual_reset)
		transition.tween_callback(_load_next_level)
	else:
		_load_next_level()
		
func _load_next_level() -> void:
	var level_id = levels_order.get(_next_level_index)
	var level_scene: PackedScene = SceneByKey.level_by_id.get(level_id)
	var level_instance = level_scene.instantiate()
	if level_instance is Level:
		_set_level(level_instance)
		Transitioner.perform_transition(false, fade_in_duration_on_game_start)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("RESTART"):
		var fader: Tween = Transitioner.perform_transition(true, fade_out_duration_on_manual_reset)
		fader.tween_callback(_reset_game)
	elif event.is_action_pressed("TOGGLE_PAUSE"):
		_paused = !_paused
		game_pause_toggled.emit(_paused)
		
func _process(_delta: float) -> void:
	if !_first_process_ran:
		_first_process_ran = true
		controller_connected_toggled.emit(_controller_connected)
		
	_update_controller_connection()
	
func _update_controller_connection() -> void:
	var previous_status = _controller_connected
	var current_status = Input.get_connected_joypads().size() > 0
	if previous_status != current_status:
		_controller_connected = current_status
		controller_connected_toggled.emit(current_status)
		
func _reset_game()-> void:
	_fade_into_game()
	game_about_to_restart.emit()
	_load_next_level()
	
func _fade_into_game() -> void:
	Transitioner.perform_transition(false, fade_in_duration_on_game_start)

func set_camera(camera: Camera3D) -> void:
	_camera = camera
	game_camera_set.emit(camera)

func get_camera() -> Camera3D:
	if !_camera:
		push_error("Game camera is uninitialized")
	return _camera
	
func get_camera_without_error_on_null() -> Camera3D:
	return _camera
	
func _set_scene_tree(scene_tree: SceneTree) -> void:
	_active_scene_tree = scene_tree
	game_scene_tree_set.emit(scene_tree)

func get_scene_tree() -> SceneTree:
	if !_active_scene_tree:
		push_error("Game active_scene_tree is uninitialized")
	return _active_scene_tree

func _set_level(level: Level) -> void:
	if _active_level:
		_active_level.queue_free()
	_active_level = level
	self.add_child(_active_level)
	active_level_set.emit(level)
	_active_level.level_complete.connect(func():
		_next_level_index += 1
		_fade_out_and_load_next_level()
	)
	
func get_level() -> Level:
	if !_active_level:
		push_error("Game _active_level is uninitialized")
	return _active_level

func make_child_of_root(node: Node) -> void:
	_active_scene_tree.root.add_child(node) 

func reparent_to_root(node: Node) -> void:
	node.reparent(_active_scene_tree.root)

func controller_connected() -> bool:
	return _controller_connected

func is_paused() -> bool:
	return _paused
