class_name PlayerRotationManager

var _player: Player = null

var _ongoing_rotation: Tween = null
var _rotation_tween_maker: RotationTweenMaker = null
var _last_stick_direction: Vector2 = Vector2.ZERO

func _init(
	player: Player, 
	tween_maker_config: RotationTweenMakerConfig,
):
	_player = player
	
	_rotation_tween_maker = RotationTweenMaker.new(
		_player,
		_player.mesh,
		tween_maker_config
	)
	
	Game.controller_connected_toggled.connect(_register_mouse_systems_on_controller_toggle)
	_register_mouse_systems_on_controller_toggle(Game.controller_connected())
	
func _register_mouse_systems_on_controller_toggle(controller_connected: bool) -> void:
	var signal_connected = CustomCursor.mouse_position_updated.is_connected(_rotate_to_look_at_mouse)
	if controller_connected and signal_connected:
		CustomCursor.mouse_position_updated.disconnect(_rotate_to_look_at_mouse)
	elif !controller_connected and !signal_connected:
		CustomCursor.mouse_position_updated.connect(_rotate_to_look_at_mouse)
	
func handle_physics_process(_delta: float) -> void:
	if _player.velocity != Vector3.ZERO:
		_rotate_to_look_at_mouse(Vec3.truncate(CustomCursor.global_position))
		
func _rotate_to_look_at_mouse(mouse_position: Vector2):
	if !_player or _player.dead or !_player.is_inside_tree():
		return
		
	var target_direction := mouse_position - Vec3.truncate(_player.global_position)
	
	if not target_direction.is_zero_approx():
		_fire_rotation_tween(target_direction.normalized())

		
func handle_input(_event: InputEvent) -> void:
	var input_vector := Input.get_vector(
		"CONTROLLER_LEFT", 
		"CONTROLLER_RIGHT", 
		"CONTROLLER_DOWN",
		"CONTROLLER_UP", 
	)
	if input_vector.length() > 0.0 and !input_vector.is_equal_approx(_last_stick_direction):
		_last_stick_direction = input_vector
		_fire_rotation_tween(input_vector)
	

func _fire_rotation_tween(normalized_direction: Vector2) -> void:
	if _ongoing_rotation:
		_ongoing_rotation.kill()
	
	_ongoing_rotation = _rotation_tween_maker.make_main_rotation_tween(
		normalized_direction
	)
	_ongoing_rotation.tween_callback(_on_main_rotation_tween_done)
	
func _on_main_rotation_tween_done() -> void:
	_ongoing_rotation = _rotation_tween_maker.make_roll_back_tween()
	_ongoing_rotation.tween_callback(
		func(): _ongoing_rotation = null
	)
	
