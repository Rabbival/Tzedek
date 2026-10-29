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
	if !_player or _player.dead:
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
	var tween_duration = _config.rotation_duration * rotation_pi_ratio

	_ongoing_rotation = Game.get_scene_tree().create_tween()
	_ongoing_rotation.set_process_mode(Tween.TweenProcessMode.TWEEN_PROCESS_PHYSICS)
	_ongoing_rotation.set_ease(Tween.EASE_OUT)
	_ongoing_rotation.tween_method(
		_set_player_z_rotation, 
		current_rotation, 
		current_rotation + angle_delta, 
		tween_duration
	)
	_ongoing_rotation.parallel().tween_method(
		_set_mesh_y_rotation, 
		_player.mesh.rotation.y, 
		-angle_delta * _config.max_roll_in_pis, 
		_config.roll_duration()
	)
	_ongoing_rotation.tween_callback(_on_main_rotation_tween_done)

func _on_main_rotation_tween_done():
	_ongoing_rotation = null
	_fire_roll_revert_tween()
	
func _fire_roll_revert_tween() -> void:
	if !_player:
		return 
		
	_ongoing_rotation = Game.get_scene_tree().create_tween()
	_ongoing_rotation.set_ease(Tween.EASE_OUT)
	_ongoing_rotation.set_process_mode(Tween.TweenProcessMode.TWEEN_PROCESS_PHYSICS)
	_ongoing_rotation.tween_method(
		_set_mesh_y_rotation, 
		_player.mesh.rotation.y, 
		0.0, 
		_config.roll_duration()
	)
	_ongoing_rotation.tween_callback(func(): _ongoing_rotation = null)

func _set_mesh_y_rotation(value: float) -> void:
	if _player:
		_player.mesh.rotation.y = value
	
func _set_player_z_rotation(value: float) -> void:
	if _player:
		_player.rotation.z = value
