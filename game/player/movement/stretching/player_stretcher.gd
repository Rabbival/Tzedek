class_name PlayerStretcher

const DEFAULT_STRETCH: Vector2 = Vector2.ONE

var _player: Player = null
var _config: PlayerStretchConfig = null

var _ongoing_stretch_tween = null

func _init(player: Player, config: PlayerStretchConfig) -> void:
	_player = player
	_config = config
	
	player.signals().player_dashing.connect(_on_dash)
	player.signals().charge_fraction_updated.connect(_on_dash_charge)

func _on_dash(charge_fraction: float) -> void:
	var stretch := charge_fraction * _config.stretch_on_max_dash
	if stretch.length() < DEFAULT_STRETCH.length():
		return 
		
	_fire_stretch_tween(
		stretch, 
		_config.stretch_on_release_duration,
		Tween.EASE_OUT,
		_stretch_back_to_default
	)
	
func _stretch_back_to_default() -> void:
	_fire_stretch_tween(
		DEFAULT_STRETCH, 
		_config.stretch_on_release_duration,
		Tween.EASE_IN,
		_clean_ongoing_stretch_tween
	)
	
func _on_dash_charge(fraction: float) -> void:
	var target := (
		DEFAULT_STRETCH 
		- (DEFAULT_STRETCH - _config.stretch_on_max_charge) * fraction
	)
	_fire_stretch_tween(
		target, 
		_config.stretch_on_charge_duration,
		Tween.EASE_IN,
		_clean_ongoing_stretch_tween
	)
	
func _fire_stretch_tween(
	target_stretch: Vector2, 
	duration: float,
	ease_type: Tween.EaseType,
	on_tween_end: Callable
) -> void:
	if _ongoing_stretch_tween:
		_ongoing_stretch_tween.kill()
		
	_ongoing_stretch_tween = _player.create_tween()
	_ongoing_stretch_tween.set_process_mode(Tween.TweenProcessMode.TWEEN_PROCESS_PHYSICS)
	_ongoing_stretch_tween.set_ease(ease_type)
	_ongoing_stretch_tween.set_trans(Tween.TRANS_QUAD)
	_ongoing_stretch_tween.tween_method(
		_set_player_stretch,
		Vec3.truncate(_player.scale),
		target_stretch, 
		duration
	)
	_ongoing_stretch_tween.tween_callback(on_tween_end)
	
func _set_player_stretch(value: Vector2) -> void:
	_player.scale.y = value.y
	_player.scale.x = value.x
	
func _clean_ongoing_stretch_tween() -> void:
	_ongoing_stretch_tween = null
