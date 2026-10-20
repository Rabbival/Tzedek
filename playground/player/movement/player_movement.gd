class_name PlayerMovement

const MINIMAL_VELOCITY: float = 0.01;

var _scene_tree: SceneTree = null
var _player: Player = null
var _camera: Camera3D = null
var _config: PlayerMovementConfig = null
var _dash_manager: PlayerDashManager = null

var _ongoing_rotation: Tween = null

var _debug_cube: MeshInstance3D = null


func _init(
	scene_tree: SceneTree, 
	player: Player, 
	camera: Camera3D, 
	config: PlayerMovementConfig,
	debug_cube: MeshInstance3D
):
	_scene_tree = scene_tree
	_camera = camera
	_player = player
	_config = config
	
	_dash_manager = PlayerDashManager.new(scene_tree, player, config)
	_debug_cube = debug_cube
	
func handle_process(delta: float) -> void:
	_dash_manager.handle_process(delta)
	
func handle_physics_process(delta: float) -> void:
	_dash_manager.handle_physics_process(delta)
	_player.velocity *= _config.velocity_damp_factor
	if _player.velocity.length() <= MINIMAL_VELOCITY:
		_player.velocity = Vector3.ZERO
	if _player.velocity != Vector3.ZERO:
		_rotate_to_look_at_mouse(_player.get_viewport().get_mouse_position())
	_player.move_and_slide()

func handle_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_rotate_to_look_at_mouse(event.position)
	elif event.is_action_pressed("DASH"):
		_dash_manager.toggle_dash_charge(true)
	elif event.is_action_released("DASH"):
		_dash_manager.toggle_dash_charge(false)

func _rotate_to_look_at_mouse(mouse_position: Vector2):
	var mouse_screen_origin = _camera.project_ray_normal(mouse_position)
	var camera_zoom = _camera.position.y
	var world_mouse_position = _camera.position + mouse_screen_origin * camera_zoom
	var target_direction = world_mouse_position - _player.global_position
	var normalized_direction = Vec3.with_y(target_direction.normalized(), 0.0)
	
#	DEBUG
	_debug_cube.position = Vec3.with_y(world_mouse_position, _player.position.y)
	
	if not target_direction.is_zero_approx():
		_fire_rotation_tween(normalized_direction)

func _fire_rotation_tween(normalized_direction: Vector3) -> void:
	if _ongoing_rotation:
		_ongoing_rotation.kill()

	var rotation_y = _player.rotation.y
	var target_angle = atan2(normalized_direction.x, normalized_direction.z)
	var clamped_angle_delta = wrapf(target_angle - rotation_y, -PI, PI)
	var rotation_pi_ratio = absf(clamped_angle_delta) / PI

	_ongoing_rotation = _scene_tree.create_tween()
	_ongoing_rotation.set_ease(Tween.EASE_OUT)
	_ongoing_rotation.tween_property(
		_player, 
		"rotation:y", 
		rotation_y + clamped_angle_delta, 
		_config.rotation_duration * rotation_pi_ratio
	)
	_ongoing_rotation.tween_callback(_on_rotation_tween_done)

func _on_rotation_tween_done():
	_ongoing_rotation = null
