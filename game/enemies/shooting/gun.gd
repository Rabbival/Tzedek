extends MeshInstance3D
class_name Gun

const EnemyState = EnemyStateManager.EnemyState

@export var shot_direction_when_unrotated: Vector3 = Vector3.ZERO
@export var ready_color: Color = Color.WHITE
@export var shot_sounds: AudioStream = null

var _config: GunConfig = null

var _material: StandardMaterial3D = null
var _base_color: Color = Color.WHITE

var _shooting_readiness: float = 0.0
var _shooting_readiness_tween: Tween = null
var _color_change_tween: Tween = null

func _ready() -> void:
	_shooting_readiness = 0.0
	
	var main_material = mesh.surface_get_material(0)
	if main_material is StandardMaterial3D:
		_material = main_material.duplicate()
		mesh.surface_set_material(0, _material)
		_base_color = _material.albedo_color
	
	if shot_direction_when_unrotated.is_zero_approx():
		push_warning("Gun ", name, " has no shot direction configured")
	
func configure(
	config: GunConfig,
) -> void:
	_config = config

func fire_shooting_readiness_tween(warm_up: bool) -> void:
	if _shooting_readiness_tween:
		_shooting_readiness_tween.kill()
		
	var target := 1.0 if warm_up else 0.0
	var delta_to_target := absf(target - _shooting_readiness)
	if delta_to_target <= 0.0:
		return
	
	var change_duration := delta_to_target * _config.shot_charge_duration
	_fire_color_change_tween(warm_up, change_duration)

	_shooting_readiness_tween = create_tween()
	_shooting_readiness_tween.tween_method(
		_set_readiness_value, 
		_shooting_readiness, 
		target, 
		change_duration
	)
	_shooting_readiness_tween.tween_callback(
		_on_readiness_tween_end
	)
	
func _fire_color_change_tween(warm_up: bool, change_duration: float) -> void:
	if _color_change_tween:
		_color_change_tween.kill()
		
	var first_tween_duration := 0.0
	var first_tween_target_color: Color = _base_color
	var first_tween_callback := _on_color_change_tween_end
		
	var down_then_up := warm_up and change_duration > _config.warm_up_duration()
	if down_then_up:
		first_tween_duration = change_duration - _config.warm_up_duration()
		first_tween_callback = func():
			_color_change_tween = create_tween()
			_color_change_tween.tween_method(
				_set_material_color, 
				first_tween_target_color, 
				ready_color, 
				_config.warm_up_duration()
			)
			_color_change_tween.tween_callback(
				_on_color_change_tween_end
			)
	else:
		first_tween_duration = change_duration
		if warm_up:
			first_tween_target_color = ready_color
		
	_color_change_tween = create_tween()
	_color_change_tween.tween_method(
		_set_material_color, 
		_material.albedo_color, 
		first_tween_target_color, 
		first_tween_duration
	)
	_color_change_tween.tween_callback(first_tween_callback)
	
func _set_material_color(value: Color) -> void:
	_material.albedo_color = value
	
func _on_color_change_tween_end() -> void:
	_color_change_tween = null
	
func _set_readiness_value(value: float) -> void:
	_shooting_readiness = value
	
func _on_readiness_tween_end() -> void:
	_shooting_readiness_tween = null
	
func ready() -> bool:
	return _shooting_readiness >= 1.0
	
func global_shooting_direction() -> Vector3:
	return global_basis * shot_direction_when_unrotated
	
func shoot_and_reload() -> void:
	if !ready():
		return

	_shooting_readiness = 0.0
	fire_shooting_readiness_tween(true)
	
	_spawn_bullet(global_shooting_direction())
	AudioManager.spawn_follower_stream_player(
		shot_sounds,
		self
	)

func _spawn_bullet(shot_direction: Vector3) -> void:
	var bullet: Bullet = _config.bullet_scene.instantiate()
	bullet.position = global_position
	var angle_from_y := Vector3.UP.signed_angle_to(shot_direction, Vector3.BACK)
	bullet.rotate_z(angle_from_y)
	Game.get_level().add_child(bullet)

func preferred_distance() -> FloatRange:
	return _config.preferred_distance

func toggle_tween_pause_by_state(
	state: EnemyState
) -> void:
	var should_pause := state == EnemyState.STUNNED
	for tween: Tween in [
		_shooting_readiness_tween,
		_color_change_tween
	]:
		if tween and tween.is_valid():
			if should_pause:
				tween.pause()
			else:
				tween.play()
