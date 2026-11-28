extends Area3D
class_name PlayerForceField

const ENERGY_FACTOR_NAME: String = "energy_factor"
const LIT_COLOR_NAME: String = "lit_color"
const MAX_ALPHA_NAME: String = "max_alpha"

@export var mesh: MeshInstance3D = null

var _player: Player = null
var _config: PlayerForceFieldConfig = PlayerForceFieldConfig.new()
var _mesh_material: ShaderMaterial = null
var _ongoing_alpha_tween: Tween = null

func _ready() -> void:
	if mesh.mesh is ArrayMesh:
		var material := mesh.mesh.surface_get_material(0)
		if material is ShaderMaterial:
			_mesh_material = material

func configure(
	player: Player,
	config: PlayerForceFieldConfig
) -> void:
	_player = player
	_config = config
	
	player.signals().charge_fraction_updated.connect(_on_charge_fraction_update)
	player.signals().player_killed.connect(_on_player_killed)
	
	_mesh_material.set_shader_parameter(LIT_COLOR_NAME, _config.lit_color)
	_mesh_material.set_shader_parameter(MAX_ALPHA_NAME, 0.0)
	
	visible = true
	

func _on_charge_fraction_update(factor: float) -> void:
	var turning_off := factor <= 0.0
	_set_max_alpha(turning_off)
	if turning_off:
		return
	_mesh_material.set_shader_parameter(ENERGY_FACTOR_NAME, factor)

func _on_player_killed(_damage_causer: DamageCauser) -> void:
	_player.signals().charge_fraction_updated.disconnect(_on_charge_fraction_update)
	_disable_self.call_deferred()
	_set_max_alpha(true)

func _disable_self() -> void:
	monitoring = false
	monitorable = false

func _set_max_alpha(turning_off: bool) -> void:
	var target_alpha := 0.0 if turning_off else 1.0
	var current_alpha: float = _mesh_material.get_shader_parameter(MAX_ALPHA_NAME)
	if target_alpha == current_alpha:
		return
	
	_fire_max_alpha_tween(current_alpha, target_alpha, turning_off)
	
func _fire_max_alpha_tween(
	current_alpha: float, 
	target_alpha: float,
	turning_off: bool	
) -> void:
	if _ongoing_alpha_tween:
		_ongoing_alpha_tween.kill()
		
	_ongoing_alpha_tween = create_tween()
	_ongoing_alpha_tween.set_ease(Tween.EASE_OUT)
	_ongoing_alpha_tween.set_trans(Tween.TRANS_QUAD)
	_ongoing_alpha_tween.tween_method(
		_on_shader_tween_value_update.bind(MAX_ALPHA_NAME), 
		current_alpha,
		target_alpha,
		_config.max_alpha_change_duration
	)
	_ongoing_alpha_tween.tween_callback(_on_alpha_tween_done.bind(turning_off))
		
func _on_alpha_tween_done(turning_off: bool) -> void:
	_ongoing_alpha_tween = null
	if turning_off:
		_mesh_material.set_shader_parameter(ENERGY_FACTOR_NAME, 0.0)
	
func _on_shader_tween_value_update(value: float, parameter_name: String) -> void:
	_mesh_material.set_shader_parameter(parameter_name, value)

func velocity_to_apply_on_intersection() -> Vector3:
	return _player.velocity * _config.velocity_applied_to_enemies_multiplier

func get_player() -> Player:
	return _player
