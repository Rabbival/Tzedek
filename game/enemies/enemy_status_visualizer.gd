class_name EnemyStatusVisualizer

const DAMAGE_TAKEN_FLASH_DURATION: float = 0.1

var _mesh: MeshInstance3D

var _flash_canceler: Timer = null

func _init(mesh: MeshInstance3D, damage_taker: DamageTaker) -> void:
	_mesh = mesh
	damage_taker.took_damage.connect(_on_damage_taken)
	
func _on_damage_taken(
	_damage_taken: int, 
	_from: DamageCauser,
	to: DamageTaker
) -> void:
	if to.dead():
		return
		
	_flash_color(Color.WHITE, DAMAGE_TAKEN_FLASH_DURATION)
	
func _flash_color(color: Color, flash_duration: float) -> void:
	if _flash_canceler:
		_flash_canceler.queue_free()
		
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	_mesh.material_override = material
	
	_flash_canceler = Timer.new()
	Game.make_child_of_root(_flash_canceler)
	_flash_canceler.wait_time = flash_duration
	_flash_canceler.start()
	_flash_canceler.timeout.connect(_cancel_material_override)
	
func _cancel_material_override():
	_mesh.material_override = null
