extends Area3D
class_name PlayerBlastArea

const MAX_VISUALIZER_INNER_RADIUS: float = 0.8
const PULSE_FREQUENCY_WHEN_ACTIVE: float = 20.0
const PULSE_FREQUENCY_NAME: String = "pulse_frequency"
const INNER_RADIUS_NAME: String = "inner_radius"
const BLAST_COLOR_NAME: String = "base_color"

signal blast_used
signal cant_blast

@export var mesh: MeshInstance3D = null

var _config: PlayerBlastAreaConfig = null
var _player: Player = null
var _material: ShaderMaterial = null
var _energy_manager: PlayerEnergyManager = null
var _damage_causer: DamageCauser = null

var _available: bool = true
var _ongoing_blast_visualizer: Tween = null
var _ongoing_blast_color_changer: Tween = null
var _blast_available_color: Color = Color.TRANSPARENT
	
func _ready() -> void:
	_available = true
	visible = true
	
	var material = mesh.mesh.surface_get_material(0)
	if material is ShaderMaterial:
		_material = material
		_material.set_shader_parameter(PULSE_FREQUENCY_NAME, 0.0)
		_material.set_shader_parameter(INNER_RADIUS_NAME, MAX_VISUALIZER_INNER_RADIUS)
		_blast_available_color = _material.get_shader_parameter(BLAST_COLOR_NAME)
		
	Game.game_about_to_restart.connect(func(): _material.set_shader_parameter(BLAST_COLOR_NAME, _blast_available_color))
	
func configure(
	player: Player,
	config: PlayerBlastAreaConfig
) -> void:
	_player = player
	_config = config
	_damage_causer = DamageCauser.from_config(_player, _config.blast_damage_causer)
	
	Game.active_level_set.connect(_on_active_level_set)

func _on_active_level_set(level: Level) -> void:
	if level:
		level.player_energy_set.connect(_set_energy_manager)
		
func _set_energy_manager(energy: PlayerEnergyManager) -> void:
	_energy_manager = energy
	_energy_manager.current_energy_set.connect(
		func(
			_current_energy: float,
			_energy_delta: float
		):
			_toggle_visualizer_by_energy_availability()
	)

func handle_physics_process(_delta: float) -> void:
	if _player:
		global_position = _player.position

func handle_input(event: InputEvent) -> void:
	if (
		event.is_action_pressed("BLAST") 
		and !_ongoing_blast_visualizer
		and _energy_manager
		and _damage_causer
	):
		_blast()
		
func _blast() -> void:
	if _has_enough_energy_to_blast():
		_apply_damage_in_area()
		_visualize_blast()
		_energy_manager.take_energy(_config.required_energy_for_full_attack)
		blast_used.emit()
	else:
		_visualize_cant_blast()
		cant_blast.emit()
	
func _visualize_cant_blast() -> void:
	if _ongoing_blast_color_changer:
		_ongoing_blast_color_changer.kill()
		
	_ongoing_blast_color_changer = create_tween()
	_ongoing_blast_color_changer.set_ease(Tween.EASE_IN)
	_ongoing_blast_color_changer.set_trans(Tween.TRANS_EXPO)
	_ongoing_blast_color_changer.tween_method(
		func(value: Color): _material.set_shader_parameter(BLAST_COLOR_NAME, value),
		_config.color_when_blast_unavailable,
		Color.TRANSPARENT,
		_config.unavailable_indication_duration
	)
	_ongoing_blast_color_changer.tween_callback(func(): _ongoing_blast_color_changer = null)
	
func _apply_damage_in_area() -> void:
	var overlapping_bodies := get_overlapping_bodies()
	for body in overlapping_bodies:
		if body is Enemy:
			body.take_damage(_damage_causer)
	var overlapping_areas := get_overlapping_areas()
	for area in overlapping_areas:
		if area is Bullet:
			area.dissolve()
	
func _visualize_blast() -> void:
	_material.set_shader_parameter(PULSE_FREQUENCY_NAME, PULSE_FREQUENCY_WHEN_ACTIVE)
	_material.set_shader_parameter(INNER_RADIUS_NAME, 0.0)
	
	if _ongoing_blast_visualizer:
		_ongoing_blast_visualizer.kill()
		
	_ongoing_blast_visualizer = create_tween()
	_ongoing_blast_visualizer.set_ease(Tween.EASE_IN)
	_ongoing_blast_visualizer.set_trans(Tween.TRANS_EXPO)
	_ongoing_blast_visualizer.tween_method(
		_tween_blast_back_to_idle,
		0.0,
		1.0,
		_config.blast_duration
	)
	_ongoing_blast_visualizer.tween_callback(_on_ongoing_blast_done)
	
func _tween_blast_back_to_idle(
	blast_progress: float
) -> void:
	var inner_radius := MAX_VISUALIZER_INNER_RADIUS * blast_progress
	_material.set_shader_parameter(INNER_RADIUS_NAME, inner_radius)
		
func _on_ongoing_blast_done() -> void:
	_ongoing_blast_visualizer = null
	_material.set_shader_parameter(PULSE_FREQUENCY_NAME, 0.0)
	_toggle_visualizer_by_energy_availability()
	
func _toggle_visualizer_by_energy_availability() -> void:
	if _ongoing_blast_visualizer:
#		Wouldn't want it to turn off while showing blast
		return 

	var should_be_available := _has_enough_energy_to_blast() 
	if !_available and should_be_available:
		kill_color_changer_and_set_to_default()
	elif _available and !should_be_available:
		_material.set_shader_parameter(BLAST_COLOR_NAME, Color.TRANSPARENT)
	_available = should_be_available
	
func kill_color_changer_and_set_to_default() -> void:
	if _ongoing_blast_color_changer:
		_ongoing_blast_color_changer.kill()
	_material.set_shader_parameter(BLAST_COLOR_NAME, _blast_available_color)

func _has_enough_energy_to_blast() -> bool:
	return _energy_manager.has_energy(_config.required_energy_for_full_attack)
