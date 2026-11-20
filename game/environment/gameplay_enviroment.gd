extends WorldEnvironment
class_name GameplayEnviorment

@export var focus_toggle_duration: float = 0.1
@export var player_focus_preset: GameplayEnvironmentPreset = null

var _default_preset: GameplayEnvironmentPreset = null
var _preset_tween: Tween = null
var _default_saturation: float = 1.0
var _saturation_reverter: Timer = null

func _ready() -> void:
	Game.active_level_set.connect(_on_level_set)
	_default_saturation = environment.adjustment_saturation
	_default_preset = GameplayEnvironmentPreset.from_environment(self)
	
	Game.game_about_to_restart.connect(func():
		_apply_preset(_default_preset)
		_revert_color_to_default()
	)
	
func _on_level_set(level: Level) -> void:
	if level:
		level.set_environment(self)
	
func flash_black_and_white(flash_duration: float) -> void:
	if _saturation_reverter:
		_saturation_reverter.queue_free()
		
	environment.adjustment_saturation = 0.0
	
	_saturation_reverter = Timer.new()
	add_child(_saturation_reverter)
	_saturation_reverter.wait_time = flash_duration
	_saturation_reverter.set_ignore_time_scale(true)
	_saturation_reverter.one_shot = true
	_saturation_reverter.start()
	_saturation_reverter.timeout.connect(_revert_color_to_default)
	
func _revert_color_to_default() -> void:
	_saturation_reverter = null
	environment.adjustment_saturation = _default_saturation

func toggle_player_focus(focusing: bool) -> void:
	if _preset_tween:
		_preset_tween.kill()
		
	var target_preset := (
		player_focus_preset if focusing
		else _default_preset
	)
		
	_preset_tween = create_tween()
	_preset_tween.set_ease(Tween.EASE_IN)
	_preset_tween.set_trans(Tween.TRANS_QUAD)
	_preset_tween.tween_method(
		_apply_transitioned_environment_preset.bind(
			GameplayEnvironmentPreset.from_environment(self),
			target_preset
		), 
		0.0, 
		1.0,
		focus_toggle_duration
	)
	_preset_tween.tween_callback(_clean_preset_tween)
	
func _apply_transitioned_environment_preset(
	progress: float, 
	start: GameplayEnvironmentPreset,
	end: GameplayEnvironmentPreset
) -> void:
	_apply_preset(start.transitioned_into(end, progress))
		
func _apply_preset(preset: GameplayEnvironmentPreset) -> void:
	environment.glow_intensity = preset.glow_intensity
	environment.glow_strength = preset.glow_strength
	environment.glow_bloom = preset.glow_bloom
	environment.adjustment_brightness = preset.adjustment_brightness
	environment.adjustment_contrast = preset.adjustment_contrast

func _clean_preset_tween() -> void:
	_preset_tween = null
