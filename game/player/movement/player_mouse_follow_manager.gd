class_name PlayerMouseFollowManager

var _player: Player = null
var _config: PlayerMouseFollowConfig = null

var _ongoing_rotation: Tween = null
var _rotation_tween_maker: RotationTweenMaker = null

func _init(
	player: Player, 
	config: PlayerMouseFollowConfig,
):
	_player = player
	_config = config
	
	_rotation_tween_maker = RotationTweenMaker.new(
		_player,
		_player.mesh,
		_config.rotation_duration,
		_config.max_roll_in_pis,
		_config.roll_duration(),
	)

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
	
	_ongoing_rotation = _rotation_tween_maker.make_main_rotation_tween(
		normalized_direction
	)
	_ongoing_rotation.tween_callback(_on_main_rotation_tween_done)
	
func _on_main_rotation_tween_done() -> void:
	_ongoing_rotation = _rotation_tween_maker.make_roll_back_tween()
	_ongoing_rotation.tween_callback(
		func(): _ongoing_rotation = null
	)
	
