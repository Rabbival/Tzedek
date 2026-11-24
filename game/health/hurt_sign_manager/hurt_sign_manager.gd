class_name HurtSignManager

const INTENSITY_PARAMETER_NAME: String = "crack_intensity"

var _mesh: MeshInstance3D = null
var _cracks_material: ShaderMaterial = null
var _config: HurtSignManagerConfig = null

var _ongoing_fade: Tween = null

func _init(
	mesh: MeshInstance3D, 
	damage_taker: DamageTaker,
	config: HurtSignManagerConfig
) -> void:
	_mesh = mesh
	_config = config
	
	var main_mesh_material = mesh.mesh.surface_get_material(0)
	var mesh_material_next_pass = main_mesh_material.next_pass
	if mesh_material_next_pass is ShaderMaterial:
		_cracks_material = mesh_material_next_pass
	
	damage_taker.took_damage.connect(_on_damage_taken)
	damage_taker.healed.connect(_on_healed)
	damage_taker.killed.connect(_on_killed)
	
	_set_cracks_intensity(1.0 - damage_taker.remaining_health_ratio())

func _on_damage_taken(
	_damage_taken: int, 
	_from: DamageCauser,
	to: DamageTaker
) -> void:
	_fade_signs(1.0 - to.remaining_health_ratio())
	
func _on_healed(
	_by: int,
	damage_taker: DamageTaker
) -> void:
	_fade_signs(1.0 - damage_taker.remaining_health_ratio())
	
func _fade_signs(target_intensity: float) -> void:
	if _ongoing_fade:
		_ongoing_fade.kill()
		
	_ongoing_fade = _mesh.create_tween()
	_ongoing_fade.tween_method(
		_set_cracks_intensity,
		_cracks_material.get_shader_parameter(INTENSITY_PARAMETER_NAME),
		target_intensity,
		_config.change_duration
	)
	_ongoing_fade.tween_callback(func(): _ongoing_fade = null)
	
func _set_cracks_intensity(value: float):
	_cracks_material.set_shader_parameter(INTENSITY_PARAMETER_NAME, value)
	
func _on_killed(_by: DamageCauser) -> void:
	_fade_signs(0.0)
	
