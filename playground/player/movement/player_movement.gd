class_name PlayerMovement

const MINIMAL_VELOCITY: float = 0.01;

var _scene_tree: SceneTree = null
var _player: Player = null
var _camera: Camera3D = null
var _config: PlayerMovementConfig = null
var _dash_manager: PlayerDashManager = null

var _ongoing_rotation: Tween = null


func _init(scene_tree: SceneTree, player: Player, camera: Camera3D, config: PlayerMovementConfig):
	_scene_tree = scene_tree
	_camera = camera
	_player = player
	_config = config
	
	_dash_manager = PlayerDashManager.new(scene_tree, player, config)
	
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
	var mouse_screen_origin = _camera.project_ray_origin(mouse_position)
	var mouse_ray_direction = _camera.project_ray_normal(mouse_position)
	var world_mouse_position = mouse_screen_origin + mouse_ray_direction
	var target_direction = world_mouse_position - _player.global_position
	var normalized_target = Vec3.with_y(target_direction.normalized(), 0.0)
	
	if not target_direction.is_zero_approx():
		_fire_rotation_tween(normalized_target)

func _fire_rotation_tween(normalized_target: Vector3) -> void:
	if _ongoing_rotation:
		_ongoing_rotation.kill()

	var rotation_y = _player.rotation.y
	var target_angle = atan2(normalized_target.x, normalized_target.z)
	var wrapped_tween_angle = rotation_y + wrapf(target_angle - rotation_y, -PI, PI)

	_ongoing_rotation = _scene_tree.create_tween()
	_ongoing_rotation.set_ease(Tween.EASE_OUT)
	_ongoing_rotation.tween_property(
		_player, 
		"rotation:y", 
		wrapped_tween_angle, 
		_config.rotation_duration
	)
	_ongoing_rotation.tween_callback(_on_rotation_tween_done)

func _on_rotation_tween_done():
	_ongoing_rotation = null
