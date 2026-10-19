extends Node
class_name PlayerMovement

var _scene_tree: SceneTree = null
var _player: Player = null
var _camera: Camera3D = null
var _config: PlayerMovementConfig

var _ongoing_rotation: Tween = null

var _charging_dash: bool = false
var _dash_charge_time: float = 0.0

func _init(scene_tree: SceneTree, player: Player, camera: Camera3D, config: PlayerMovementConfig):
	_scene_tree = scene_tree
	_camera = camera
	_player = player
	_config = config
	
	_charging_dash = false

func handle_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_rotate_to_look_at_mouse(event)
	elif event.is_action_pressed("DASH"):
		_toggle_dash_charge(true)
	elif event.is_action_released("DASH"):
		_toggle_dash_charge(false)
		
func handle_process(delta: float) -> void:
	if _charging_dash:
		_handle_dash_charging(delta)

func _handle_dash_charging(delta: float) -> void:
	_dash_charge_time = clampf(
		_dash_charge_time + delta, 
		0.0, 
		_config.time_to_full_dash_charge
	)
	
func _toggle_dash_charge(is_charging: bool) -> void:
	_charging_dash = is_charging
	if not is_charging:
		_dash_charge_time = 0.0

func _rotate_to_look_at_mouse(event: InputEvent):
	var mouse_screen_origin = _camera.project_ray_origin(event.position)
	var mouse_ray_direction = _camera.project_ray_normal(event.position)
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
	var wrapped_target_angle = rotation_y + wrapf(target_angle - rotation_y, -PI, PI)

	_ongoing_rotation = _scene_tree.create_tween()
	_ongoing_rotation.set_ease(Tween.EASE_OUT)
	_ongoing_rotation.tween_property(
		_player, 
		"rotation:y", 
		wrapped_target_angle, 
		_config.rotation_duration
	)
	_ongoing_rotation.tween_callback(_on_rotation_tween_done)

func _on_rotation_tween_done():
	_ongoing_rotation = null
