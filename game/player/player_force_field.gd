extends Area3D
class_name PlayerForceField

const ENERGY_FACTOR_NAME: String = "energy_factor"

@export var mesh: MeshInstance3D = null

var player: Player = null
var _mesh_material: ShaderMaterial = null

func _ready() -> void:
	if mesh.mesh is CapsuleMesh:
		var material = mesh.get_active_material(0)
		if material is ShaderMaterial:
			_mesh_material = material

func set_player(provided_player: Player) -> void:
	player = provided_player
	player.charge_fraction_updated_signal().connect(_on_charge_fraction_update)

func _on_charge_fraction_update(factor: float) -> void:
	_mesh_material.set_shader_parameter(ENERGY_FACTOR_NAME, factor)
