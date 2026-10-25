class_name PlayerStretcher

const DEFAULT_STRETCH: float = 1.0

var _player: Player = null
var _config: PlayerStretchConfig = null

var _ongoing_stretch_tween = null

func _init(player: Player, config: PlayerStretchConfig) -> void:
	_player = player
	_config = config
	
	player.player_dashing_signal().connect(_on_dash)
	player.charge_fraction_updated_signal().connect(_on_dash_charge)

func _on_dash(charge_fraction: float) -> void:
	_fire_stretch_tween(
		charge_fraction * _config.max_stretch, 
		_config.stretch_on_release_duration,
		_stretch_back_to_default
	)
	
func _stretch_back_to_default() -> void:
	_fire_stretch_tween(
		DEFAULT_STRETCH, 
		_config.stretch_on_release_duration,
		_clean_ongoing_stretch_tween
	)
	
func _on_dash_charge(fraction: float) -> void:
	var target = DEFAULT_STRETCH - (DEFAULT_STRETCH - _config.min_stretch) * fraction
	_fire_stretch_tween(
		target, 
		_config.stretch_on_charge_duration,
		_clean_ongoing_stretch_tween
	)
	
func _fire_stretch_tween(
	target_stretch: float, 
	duration: float,
	on_tween_end: Callable
) -> void:
	if _ongoing_stretch_tween:
		_ongoing_stretch_tween.kill()
		
	_ongoing_stretch_tween = Game.get_scene_tree().create_tween()
	_ongoing_stretch_tween.set_ease(Tween.EASE_OUT)
	_ongoing_stretch_tween.tween_property(
		_player, 
		"scale:y", 
		target_stretch, 
		duration
	)
	_ongoing_stretch_tween.tween_callback(on_tween_end)
	
func _clean_ongoing_stretch_tween() -> void:
	_ongoing_stretch_tween = null
