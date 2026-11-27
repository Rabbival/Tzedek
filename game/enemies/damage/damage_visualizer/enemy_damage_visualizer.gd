class_name EnemyDamageVisualizer

const MAX_DAMAGE_TO_VISUALIZE_BY_PARTICLES: int = 60

var _mesh: MeshInstance3D = null
var _config: EnemyDamageVisualizerConfig = null

var _mesh_color: Color = Color.WHITE
var _particle_effects: EnemyParticleEffects = null
var _flash_canceler: Timer = null
var _ongoing_effects: Array[GPUParticles3D] = []
var _post_death_parent: ParticlesPostDeathParent = null
var _hurt_sign_manager: HurtSignManager = null
var _albedo_effects: AlbedoEffectMaker = null

func _init(
	mesh: MeshInstance3D, 
	damage_taker: DamageTaker,
	config: EnemyDamageVisualizerConfig,
) -> void:
	_mesh = mesh
	_config = config
	_particle_effects = Game.get_level().enemy_particles
	
	var mesh_material = _mesh.mesh.surface_get_material(0)
	if mesh_material is StandardMaterial3D:
		_mesh_color = mesh_material.albedo_color
	
	damage_taker.took_damage.connect(_on_damage_taken)
	
	_hurt_sign_manager = HurtSignManager.new(
		mesh,
		damage_taker,
		config.hurt_sign_manager_config
	)
	_albedo_effects = AlbedoEffectMaker.new(mesh)
	
	_flash_canceler = null
	_ongoing_effects = []
	_post_death_parent = null
	
	
func _on_damage_taken(
	damage_taken: int, 
	_from: DamageCauser,
	to: DamageTaker
) -> void:
	var damage_ratio := 1.0
	if !to.dead():
		var raw_ratio = float(damage_taken) / float(MAX_DAMAGE_TO_VISUALIZE_BY_PARTICLES)
		damage_ratio = minf(raw_ratio, 1.0)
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
	
	for effect: GPUParticles3D in [debris, ring]:
		_mesh.add_child(effect)
		effect.emitting = true
		effect.finished.connect(_on_effect_finished.bind(effect))
		_ongoing_effects.push_back(effect)

func _create_debris_instance(damage_ratio: float) -> Node:
	var debris: GPUParticles3D = _particle_effects.debris.duplicate()
	debris.amount_ratio = pow(
		damage_ratio, 
		_config.hurt_particle_amount_factor_power
	)
	var debris_material := debris.process_material.duplicate_deep()
	if debris_material is ParticleProcessMaterial:
		debris_material.color = _mesh_color
		debris.process_material = debris_material
	return debris

func _create_ring_instance(damage_ratio: float) -> Node:
	var ring := _particle_effects.ring.duplicate()
	var ring_material: Material = ring.process_material.duplicate_deep()
	if ring_material is ParticleProcessMaterial:
		ring_material.color.a = damage_ratio
		ring.process_material = ring_material
	return ring
	
func create_death_energy_instance(ship_health: bool) -> Node:
	return _particle_effects.get_death_particles(ship_health)

func _on_effect_finished(effect: GPUParticles3D) -> void:
	_ongoing_effects = _ongoing_effects.filter(
		func(e): return e != effect
	)
	effect.queue_free()
	
func _flash_color(color: Color, flash_duration: float) -> void:
	if _flash_canceler:
		_flash_canceler.queue_free()
		
	_flash_canceler = _albedo_effects.flash_color(
		color,
		flash_duration,
		true
	)
		
func _disconnect_effects_with_velocity(velocity: Vector3) -> void:
	_post_death_parent = ParticlesPostDeathParent.new(_ongoing_effects)
	_post_death_parent.velocity = velocity
	Game.get_level().add_child(_post_death_parent)
	_ongoing_effects = []

func death_energy_duration() -> float:
	return _particle_effects.death_energy.lifetime
