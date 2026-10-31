class_name AlbedoEffectMaker

var _mesh: MeshInstance3D = null
var _mesh_material: StandardMaterial3D = null
var _mesh_original_color: Color = Color.WHITE

func _init(mesh: MeshInstance3D) -> void:
	_mesh = mesh
	var mesh_material = _mesh.mesh.surface_get_material(0)
	if mesh_material is StandardMaterial3D:
		_mesh_material = mesh_material
		_mesh_original_color = mesh_material.albedo_color

func flash_color(
	color: Color, 
	flash_duration: float,
) -> Timer:
	_mesh_material.albedo_color = color
	
	var flash_canceler = Timer.new()
	_mesh.add_child(flash_canceler)
	flash_canceler.wait_time = flash_duration
	flash_canceler.start()
	flash_canceler.timeout.connect(_on_flash_done)
	
	return flash_canceler
	
func _on_flash_done():
	_mesh_material.albedo_color = _mesh_original_color
