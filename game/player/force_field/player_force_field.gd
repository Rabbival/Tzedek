extends Area3D
class_name PlayerForceField

const ENERGY_FACTOR_NAME: String = "energy_factor"
const LIT_COLOR_NAME: String = "lit_color"
const MAX_ALPHA_NAME: String = "max_alpha"

@export var mesh: MeshInstance3D = null

var player: Player = null

var _config: PlayerForceFieldConfig = PlayerForceFieldConfig.new()
var _mesh_material: ShaderMaterial = null
var _ongoing_alpha_tween: Tween = null

func _ready() -> void:
	if mesh.mesh is ArrayMesh:
		var material := mesh.mesh.surface_get_material(0)
		if material is ShaderMaterial:
			_mesh_material = material

func configure(
	provided_player: Player,
	config: PlayerForceFieldConfig
) -> void:
	player = provided_player
	_config = config
	
	player.signals().charge_fraction_updated.connect(_on_charge_fraction_update)
	player.signals().player_killed.connect(_on_player_killed)
	
	_mesh_material.set_shader_parameter(LIT_COLOR_NAME, _config.lit_color)
	_mesh_material.set_shader_parameter(MAX_ALPHA_NAME, 0.0)
	

func _on_charge_fraction_update(factor: float) -> void:
	var turning_off := factor <= 0.0
	_set_max_alpha(turning_off)
	if turning_off:
		return
	_mesh_material.set_shader_parameter(ENERGY_FACTOR_NAME, factor)

func _on_player_killed(_damage_causer: DamageCauser) -> void:
	player.signals().charge_fraction_updated.disconnect(_on_charge_fraction_update)
	_disable_self.call_deferred()
	_set_max_alpha(true)

func _disable_self() -> void:
	monitoring = false
	monitorable = false

func _set_max_alpha(turning_off: bool) -> void:
	var target_alpha := 1.0
	if turning_off:
		target_alpha = 0.0
	var current_alpha = _mesh_material.get_shader_parameter(MAX_ALPHA_NAME)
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
		
	_ongoing_alpha_tween = Game.get_scene_tree().create_tween()
	_ongoing_alpha_tween.set_ease(Tween.EASE_OUT)
	_ongoing_alpha_tween.tween_method(
		_make_shader_tween_method(MAX_ALPHA_NAME), 
		current_alpha,
		target_alpha,
		_config.max_alpha_change_duration
	)
	_ongoing_alpha_tween.tween_callback(_make_tween_callback(turning_off))
		
func _make_tween_callback(turning_off: bool) -> Callable:
	if turning_off:
		return func(): 
			_mesh_material.set_shader_parameter(ENERGY_FACTOR_NAME, 0.0)
			_ongoing_alpha_tween = null
	else:
		return func():
			_ongoing_alpha_tween = null
	
func _make_shader_tween_method(parameter_name: String) -> Callable:
	return func (new_value):
		_mesh_material.set_shader_parameter(parameter_name, new_value)
