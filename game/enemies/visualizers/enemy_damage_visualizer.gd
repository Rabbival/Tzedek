class_name EnemyDamageVisualizer

const DAMAGE_TAKEN_FLASH_DURATION: float = 0.1
const PARTICLE_FACTOR_POWER: float = 2.0

var _mesh: MeshInstance3D

var _particle_effects: EnemyParticleEffects = null
var _flash_canceler: Timer = null

func _init(mesh: MeshInstance3D, damage_taker: DamageTaker) -> void:
	_mesh = mesh
	damage_taker.took_damage.connect(_on_damage_taken)
	
	Game.active_level_set.connect(_on_level_set)

func _on_level_set(level: Level) -> void:
	if level:
		_particle_effects = level.enemy_particles
	
func _on_damage_taken(
	damage_taken: int, 
	_from: DamageCauser,
	to: DamageTaker,
	offset: Vector3
) -> void:
	var damage_percentage = float(damage_taken) / float(to.get_max_health())
	_spawn_particles(damage_percentage, offset)
	_flash_color(Color.WHITE, DAMAGE_TAKEN_FLASH_DURATION)
	
func _spawn_particles(
	damage_percentage: float,
	offset: Vector3
) -> void:
	var effect = _particle_effects.hurt.duplicate()
	effect.position = offset
	_mesh.add_child(effect)
	effect.emitting = true
	effect.amount_ratio = pow(damage_percentage, PARTICLE_FACTOR_POWER)
	effect.finished.connect(func(): effect.queue_free())
	
#	TODO: spawn in relative position
#	TODO: think how to disconnect on death (should retain velocity)
	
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
