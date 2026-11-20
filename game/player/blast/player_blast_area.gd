extends Area3D
class_name PlayerBlastArea

const MAX_VISUALIZER_INNER_RADIUS: float = 0.8
const PULSE_FREQUENCY_WHEN_ACTIVE: float = 20.0
const PULSE_FREQUENCY_NAME: String = "pulse_frequency"
const INNER_RADIUS_NAME: String = "inner_radius"

signal blast_used(full_blast_percentage: float)

@export var mesh: MeshInstance3D = null

var _config: PlayerBlastAreaConfig = null
var _player: Player = null
var _material: ShaderMaterial = null
var _energy_manager: PlayerEnergyManager = null
var _damage_causer: DamageCauser = null

var _ongoing_blast_visualizer: Tween = null
	
func _ready() -> void:
	visible = true
	
	var material = mesh.mesh.surface_get_material(0)
	if material is ShaderMaterial:
		_material = material
		_material.set_shader_parameter(PULSE_FREQUENCY_NAME, 0.0)
		_material.set_shader_parameter(INNER_RADIUS_NAME, MAX_VISUALIZER_INNER_RADIUS)
	
func configure(
	player: Player,
	config: PlayerBlastAreaConfig
) -> void:
	_player = player
	_config = config
	_damage_causer = DamageCauser.from_config(_player, _config.blast_damage_causer)
	
	Game.active_level_set.connect(_on_active_level_set)

func handle_physics_process(_delta: float) -> void:
	if _player:
		global_position = _player.position

func handle_input(event: InputEvent) -> void:
	if (
		event.is_action_pressed("BLAST") 
		and _energy_manager
		and _damage_causer
	):
		_blast()
		
func _blast() -> void:
	var energy_taken := _energy_manager.take_energy(_config.required_energy_for_full_attack)
	var full_blast_percentage := energy_taken / _config.required_energy_for_full_attack
	_apply_damage_in_area(full_blast_percentage)
	_visualize_blast(full_blast_percentage)
	blast_used.emit(full_blast_percentage)
	
func _apply_damage_in_area(full_blast_percentage: float) -> void:
	_damage_causer._damage = int(_config.blast_damage_causer.damage * full_blast_percentage)
	var overlapping_bodies := get_overlapping_bodies()
	for body in overlapping_bodies:
		if body is Enemy:
			body.take_damage(_damage_causer)
	
	if full_blast_percentage < _config.required_blast_fraction_for_bullet_dissolve:
		return
	
	var overlapping_areas := get_overlapping_areas()
	for area in overlapping_areas:
		if area is Bullet:
			area.dissolve()
	
func _visualize_blast(full_blast_percentage: float) -> void:
	var min_min_radius := MAX_VISUALIZER_INNER_RADIUS * (1.0 - pow(full_blast_percentage, 2))
	
	_material.set_shader_parameter(PULSE_FREQUENCY_NAME, PULSE_FREQUENCY_WHEN_ACTIVE)
	_material.set_shader_parameter(INNER_RADIUS_NAME, min_min_radius)
	
	if _ongoing_blast_visualizer:
		_ongoing_blast_visualizer.kill()
		
	_ongoing_blast_visualizer = create_tween()
	_ongoing_blast_visualizer.set_ease(Tween.EASE_IN)
	_ongoing_blast_visualizer.set_trans(Tween.TRANS_EXPO)
	_ongoing_blast_visualizer.tween_method(
		_tween_blast_back_to_idle.bind(min_min_radius),
		0.0,
		1.0,
		_config.blast_duration
	)
	_ongoing_blast_visualizer.tween_callback(_free_ongoing_visualizer)
	
func _tween_blast_back_to_idle(
	blast_progress: float,
	min_min_radius: float
) -> void:
	var delta_to_max := MAX_VISUALIZER_INNER_RADIUS - min_min_radius
	var inner_radius := min_min_radius + delta_to_max * blast_progress
	_material.set_shader_parameter(INNER_RADIUS_NAME, inner_radius)
		
func _free_ongoing_visualizer() -> void:
	_ongoing_blast_visualizer = null
	_material.set_shader_parameter(PULSE_FREQUENCY_NAME, 0.0)

func _on_active_level_set(level: Level) -> void:
	if level:
		level.player_energy_set.connect(
			func(energy: PlayerEnergyManager): 
				_energy_manager = energy
		)
		
