class_name EnemyDamageVisualizer

var _mesh: MeshInstance3D = null
var _mesh_material: StandardMaterial3D = null
var _config: EnemyDamageVisualizerConfig = null

var _particle_effects: EnemyParticleEffects = null
var _flash_canceler: Timer = null
var _ongoing_effects: Array[GPUParticles3D] = []
var _post_death_parent: ParticlesPostDeathParent = null
var _hurt_sign_manager: HurtSignManager = null

func _init(
	mesh: MeshInstance3D, 
	damage_taker: DamageTaker,
	config: EnemyDamageVisualizerConfig
) -> void:
	_mesh = mesh
	_config = config
	var mesh_material = _mesh.mesh.surface_get_material(0)
	if mesh_material is StandardMaterial3D:
		_mesh_material = mesh_material
	
	damage_taker.took_damage.connect(_on_damage_taken)
	Game.active_level_set.connect(_on_level_set)
	
	_flash_canceler = null
	_ongoing_effects = []
	_post_death_parent = null
	_hurt_sign_manager = HurtSignManager.new(
		mesh,
		damage_taker,
		config.hurt_sign_manager_config
	)

func _on_level_set(level: Level) -> void:
	if level:
		_particle_effects = level.enemy_particles
	
func _on_damage_taken(
	damage_taken: int, 
	_from: DamageCauser,
	to: DamageTaker
) -> void:
	var damage_ratio = 1.0
	if !to.dead():
		damage_ratio = float(damage_taken) / float(to.get_max_health())
	_spawn_particles(damage_ratio)
	_flash_color(
		_config.flash_color_on_hurt,
		_config.damage_taken_flash_duration
	)
	TimeScaleManager.time_freeze_request.emit(
		damage_ratio * _config.time_freeze_on_hit_max_duration
	)
	
func _spawn_particles(
	damage_ratio: float,
) -> void:
	var debris = _create_debris_instance(damage_ratio)
	var ring = _create_ring_instance(damage_ratio)
	
	for effect in [debris, ring]:
		_mesh.add_child(effect)
		effect.emitting = true
		effect.finished.connect(_make_effect_free_callback(effect))
		_ongoing_effects.push_back(effect)

func _create_debris_instance(damage_ratio: float) -> Node:
	var debris := _particle_effects.debris.duplicate()
	debris.amount_ratio = pow(
		damage_ratio, 
		_config.hurt_particle_amount_factor_power
	)
	var debris_material = debris.process_material
	if debris_material is ParticleProcessMaterial:
		debris_material.color = _mesh_material.albedo_color
	return debris

func _create_ring_instance(damage_ratio: float) -> Node:
	var ring := _particle_effects.ring.duplicate()
	var ring_material = ring.process_material
	if ring_material is ParticleProcessMaterial:
		ring_material.color.a = damage_ratio
	return ring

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
	_mesh.add_child(_flash_canceler)
	_flash_canceler.wait_time = flash_duration
	_flash_canceler.start()
	_flash_canceler.timeout.connect(_cancel_material_override)
	
func _cancel_material_override():
	_mesh.material_override = null

func _disconnect_effects_with_velocity(velocity: Vector3) -> void:
	_post_death_parent = ParticlesPostDeathParent.new(_ongoing_effects)
	_post_death_parent.velocity = velocity
	Game.get_level().add_child(_post_death_parent)
