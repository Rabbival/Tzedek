extends MeshInstance3D
class_name PlayerShield

const ALPHA_PARAMETER_NAME: String = "alpha"

var _config: PlayerShieldConfig = null
var _signals: PlayerSignals = null

var _ongoing_fade_tween: Tween = null
var _material: ShaderMaterial = null 

func _ready() -> void:
	visible = true
	
	var material = mesh.surface_get_material(0)
	if material is ShaderMaterial:
		_material = material
	_set_shader_alpha(0.0)
		
func configure(
	signals: PlayerSignals,
	config: PlayerShieldConfig
) -> void:
	_signals = signals
	_config = config
	
	signals.toggled_damage_taker_active.connect(
		_on_damage_taker_active_toggle
	)
	signals.player_killed.connect(_on_player_killed)
	
func _on_player_killed(_damage_causer: DamageCauser) -> void:
	_signals.toggled_damage_taker_active.disconnect(
		_on_damage_taker_active_toggle
	)
	_fade_shield(false)

func _on_damage_taker_active_toggle(active: bool) -> void:
	_fade_shield(!active)
	
func _fade_shield(fade_in: bool) -> void:
	if _ongoing_fade_tween:
		_ongoing_fade_tween.kill()

	var target_alpha = _config.max_shield_alpha
	if !fade_in:
		target_alpha = 0.0

	_ongoing_fade_tween = Game.get_scene_tree().create_tween()
	_ongoing_fade_tween.set_ease(Tween.EASE_OUT)
	_ongoing_fade_tween.tween_method(
		_set_shader_alpha, 
		_material.get_shader_parameter(ALPHA_PARAMETER_NAME), 
		target_alpha, 
		_config.shield_fade_duration
	)
	_ongoing_fade_tween.tween_callback(_clean_fade_tween)
	
func _set_shader_alpha(value: float) -> void:
	_material.set_shader_parameter(ALPHA_PARAMETER_NAME, value)
	
func _clean_fade_tween() -> void:
	_ongoing_fade_tween = null
