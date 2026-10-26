class_name EnemyDamageVisualizer

const DAMAGE_TAKEN_FLASH_DURATION: float = 0.1
const PARTICLE_FACTOR_POWER: float = 2.0
const TIME_FREEZE_ON_HIT_DURATION: float = 0.2

var _mesh: MeshInstance3D

var _particle_effects: EnemyParticleEffects = null
var _flash_canceler: Timer = null
var _ongoing_effects: Array[GPUParticles3D] = []
var _post_death_parent: ParticlesPostDeathParent = null

func _init(mesh: MeshInstance3D, damage_taker: DamageTaker) -> void:
	_mesh = mesh
	damage_taker.took_damage.connect(_on_damage_taken)
	
	Game.active_level_set.connect(_on_level_set)
	
	_flash_canceler = null
	_ongoing_effects = []
	_post_death_parent = null

func _on_level_set(level: Level) -> void:
	if level:
		_particle_effects = level.enemy_particles
	
func _on_damage_taken(
	damage_taken: int, 
	_from: DamageCauser,
	to: DamageTaker,
	offset: Vector3
) -> void:
	var damage_ratio = 1.0
	if !to.dead():
		damage_ratio = float(damage_taken) / float(to.get_max_health())
	_spawn_particles(damage_ratio, offset)
	_flash_color(Color.WHITE, DAMAGE_TAKEN_FLASH_DURATION)
	TimeScaleManager.time_freeze_request.emit(TIME_FREEZE_ON_HIT_DURATION)
	
func _spawn_particles(
	damage_ratio: float,
	offset: Vector3
) -> void:
	var effect = _particle_effects.hurt.duplicate()
	effect.position = offset
	_mesh.add_child(effect)
	effect.emitting = true
	effect.amount_ratio = pow(damage_ratio, PARTICLE_FACTOR_POWER)
	effect.finished.connect(_make_effect_free_callback(effect))
	_ongoing_effects.push_back(effect)

func _make_effect_free_callback(effect: GPUParticles3D) -> Callable:
	return func():
		_ongoing_effects = _ongoing_effects.filter(
			func(e): return e != effect
		)
		effect.queue_free()
		if _ongoing_effects.is_empty() and _post_death_parent:
			_post_death_parent.queue_free()
	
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
	if _mesh:
		_mesh.material_override = null

func _disconnect_effects_with_velocity(velocity: Vector3) -> void:
	_post_death_parent = ParticlesPostDeathParent.new(_ongoing_effects)
	_post_death_parent.velocity = velocity
	Game.make_child_of_root(_post_death_parent)
