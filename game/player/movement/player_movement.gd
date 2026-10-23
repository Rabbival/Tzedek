class_name PlayerMovement

const MINIMAL_VELOCITY: float = 0.01
const MINIMAL_ROTATION_DURATION_FACTOR: float = 0.01

var _player: Player = null
var _config: PlayerMovementConfig = null
var _dash_manager: PlayerDashManager = null
var _center_pull_manager: PlayerPullToCenterManager = null

var _ongoing_rotation: Tween = null

func _init(
	player: Player, 
	config: PlayerMovementConfig,
):
	_player = player
	_config = config
	
	_dash_manager = PlayerDashManager.new(player, config)
	_center_pull_manager = PlayerPullToCenterManager.new(player, config.pull_to_center_config)
	
	CustomCursor.mouse_position_updated.connect(_rotate_to_look_at_mouse)
	
func handle_process(delta: float) -> void:
	_dash_manager.handle_process(delta)
	
func handle_physics_process(delta: float) -> void:
	_dash_manager.handle_physics_process(delta)
	_center_pull_manager.handle_physics_process(delta)
	
#	TODO: move to external component
	_player.velocity *= _config.velocity_damp_factor
	if _player.velocity.length() <= MINIMAL_VELOCITY:
		_player.velocity = Vector3.ZERO

	if _player.velocity != Vector3.ZERO:
		_rotate_to_look_at_mouse(Vec3.truncate(CustomCursor.global_position))
	_player.move_and_slide()

func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed("DASH"):
		_dash_manager.toggle_dash_charge(true)
	elif event.is_action_released("DASH"):
		_dash_manager.toggle_dash_charge(false)

func _rotate_to_look_at_mouse(mouse_position: Vector2):
	var target_direction := mouse_position - Vec3.truncate(_player.global_position)
	
	if not target_direction.is_zero_approx():
		_fire_rotation_tween(target_direction.normalized())

func _fire_rotation_tween(normalized_direction: Vector2) -> void:
	if _ongoing_rotation:
		_ongoing_rotation.kill()

	var current_rotation := wrapf(_player.rotation.z, -PI, PI)
	var target_angle := atan2(-normalized_direction.x, normalized_direction.y)
	var angle_delta := wrapf(target_angle - current_rotation, -PI, PI)
	var rotation_pi_ratio := maxf(absf(angle_delta) / PI, MINIMAL_ROTATION_DURATION_FACTOR)

	_ongoing_rotation = Game.get_scene_tree().create_tween()
	_ongoing_rotation.set_ease(Tween.EASE_OUT)
	_ongoing_rotation.tween_property(
		_player, 
		"rotation:z", 
		current_rotation + angle_delta, 
		_config.rotation_duration * rotation_pi_ratio
	)
	_ongoing_rotation.tween_callback(_on_rotation_tween_done)

func _on_rotation_tween_done():
	_ongoing_rotation = null
