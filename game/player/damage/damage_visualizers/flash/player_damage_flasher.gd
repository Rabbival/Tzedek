class_name PlayerDamageFlasher

var _config: PlayerDamageFlasherConfig = null
var _mesh: MeshInstance3D = null
var _mesh_material: StandardMaterial3D = null

var _flash_canceler: Timer = null

func _init(
	mesh: MeshInstance3D, 
	damage_taker: DamageTaker,
	config: PlayerDamageFlasherConfig
) -> void:
	_mesh = mesh
	_config = config
	var mesh_material = _mesh.mesh.surface_get_material(0)
	if mesh_material is StandardMaterial3D:
		_mesh_material = mesh_material
	
	damage_taker.took_damage.connect(_on_damage_taken)
	
	_flash_canceler = null

func _on_damage_taken(
	_damage_taken: int, 
	_from: DamageCauser,
	_to: DamageTaker
) -> void:
	_flash_color(
		_config.flash_color_on_hurt,
		_config.flash_duration
	)
	
func _flash_color(color: Color, flash_duration: float) -> void:
	if _flash_canceler:
		_flash_canceler.queue_free()
		
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	_mesh.material_override = material
	
	_flash_canceler = Timer.new()
	Game.get_level().add_child(_flash_canceler)
	_flash_canceler.wait_time = flash_duration
	_flash_canceler.start()
	_flash_canceler.timeout.connect(_cancel_material_override)
	
func _cancel_material_override():
	if _mesh:
		_mesh.material_override = null
