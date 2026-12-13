extends MeshInstance3D
class_name PlayerEnergyIndicator

const FILL_RATIO_NAME: String = "fill_ratio"

@export var full_delta_change_duration: float = 1.0

var _max_energy: float = 1.0

var _mesh_material: ShaderMaterial = null
var _player: Player = null
var _ongoing_tween: Tween = null

func _ready() -> void:
	if mesh is PlaneMesh:
		var material := mesh.surface_get_material(0)
		if material is ShaderMaterial:
			_mesh_material = material
	_set_fill_ratio(1.0)
	visible = true

func configure(
	player: Player,
	energy_manager: PlayerEnergyManager,
) -> void:
	_player = player
	_max_energy = energy_manager.max_energy
	energy_manager.current_energy_set.connect(_on_energy_set)
	
func _physics_process(_delta: float) -> void:
	position = _player.position
	
func _on_energy_set(
	current_energy: float,
	energy_delta: float
) -> void:
	if _ongoing_tween:
		_ongoing_tween.kill()
		
	var energy_factor := clampf(current_energy / _max_energy, 0.0, 1.0)
	var delta_fraction = energy_delta / _max_energy
		
	_ongoing_tween = create_tween()
	_ongoing_tween.set_ease(Tween.EASE_OUT)
	_ongoing_tween.set_trans(Tween.TRANS_QUAD)
	_ongoing_tween.tween_method(
		_set_fill_ratio, 
		_mesh_material.get_shader_parameter(FILL_RATIO_NAME),
		energy_factor,
		delta_fraction * full_delta_change_duration
	)
	_ongoing_tween.tween_callback(func(): _ongoing_tween = null)
	
func _set_fill_ratio(value: float) -> void:
	_mesh_material.set_shader_parameter(FILL_RATIO_NAME, value)
