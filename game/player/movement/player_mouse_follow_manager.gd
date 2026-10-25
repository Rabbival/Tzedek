class_name PlayerMouseFollowManager

const MINIMAL_ROTATION_DURATION_FACTOR: float = 0.01

var _player: Player = null
var _config: PlayerMouseFollowConfig = null

var _ongoing_rotation: Tween = null

func _init(
	player: Player, 
	config: PlayerMouseFollowConfig,
):
	_player = player
	_config = config

	CustomCursor.mouse_position_updated.connect(_rotate_to_look_at_mouse)
	
func handle_physics_process(_delta: float) -> void:
	if _player.velocity != Vector3.ZERO:
		_rotate_to_look_at_mouse(Vec3.truncate(CustomCursor.global_position))

func _rotate_to_look_at_mouse(mouse_position: Vector2):
	if !_player:
		return
	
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
