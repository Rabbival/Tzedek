extends MeshInstance3D
class_name PlayerShield

const ALPHA_PARAMETER_NAME: String = "alpha"

var _config: PlayerShieldConfig = null
var _signals: PlayerSignals = null

var _ongoing_fade_tween: Tween = null
var _material: ShaderMaterial = null 

var _is_clone: bool = false

func _ready() -> void:
	visible = true
	
	var material = mesh.surface_get_material(0)
	if material is ShaderMaterial:
		_material = material
	_set_shader_alpha(0.0)
	
	_is_clone = false
		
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
	var shielded := !active
	_fade_shield(shielded)
	if shielded and !_is_clone:
		_spawn_shielded_indicator()
	
func _fade_shield(fade_in: bool) -> void:
	var target_alpha := _config.max_shield_alpha if fade_in else 0.0
	_tween_alpha(
		target_alpha,
		_config.shield_fade_duration
	)

func _tween_alpha(
	target_alpha: float,
	tween_duration: float
) -> void:
	if _ongoing_fade_tween:
		_ongoing_fade_tween.kill()

	_ongoing_fade_tween = create_tween()
	_ongoing_fade_tween.set_ease(Tween.EASE_OUT)
	_ongoing_fade_tween.set_trans(Tween.TRANS_SINE) 
	_ongoing_fade_tween.tween_method(
		_set_shader_alpha, 
		_material.get_shader_parameter(ALPHA_PARAMETER_NAME), 
		target_alpha, 
		tween_duration
	)
	_ongoing_fade_tween.tween_callback(_clean_fade_tween)
	
func _set_shader_alpha(value: float) -> void:
	_material.set_shader_parameter(ALPHA_PARAMETER_NAME, value)
	
func _clean_fade_tween() -> void:
	_ongoing_fade_tween = null

func _spawn_shielded_indicator() -> void:
	var parent = get_parent()
	if !parent:
		push_error("tried to spawn shield indicator but it had no parent")
		return
	var indicator := _clone_fully(self)
	parent.add_child(indicator)
	indicator._set_shader_alpha(_config.shield_indicator_intial_alpha)
	indicator._tween_alpha(0.0, _config.shield_indicator_fade_duration)
	indicator._scale_up_and_destroy()
	
func _scale_up_and_destroy() -> void:
	var scale_tween := create_tween()
	scale_tween.set_ease(Tween.EASE_IN)
	scale_tween.set_trans(Tween.TRANS_QUINT)
	scale_tween.tween_method(
		func(value: Vector3): scale = value, 
		scale, 
		scale * _config.shield_indicator_target_scale, 
		_config.shield_indicator_fade_duration
	)
	scale_tween.tween_callback(func(): queue_free())

func _clone_fully(shield: PlayerShield) -> PlayerShield:
	var clone := shield.duplicate()
	clone.configure(_signals, _config)
	clone._material = shield._material.duplicate_deep()
	clone.name += " clone"
	clone._is_clone = true
	return clone
