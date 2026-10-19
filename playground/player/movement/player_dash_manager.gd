class_name PlayerDashManager

var _player: Player = null
var _scene_tree: SceneTree = null

var _dash_charge_time: float = 0.0
var _time_to_full_dash_charge: float = 0.0
var _full_dash_velocity: float = 0.0
var _dash_duration: float = 0.0

var _charging_dash: bool = false
var _pulse_next_physics_process: bool = false

func _init(scene_tree: SceneTree, player: Player, movement_config: PlayerMovementConfig) -> void:
	_player = player
	_scene_tree = scene_tree
	
	_charging_dash = false
	_pulse_next_physics_process = false
	_dash_charge_time = 0.0
	_time_to_full_dash_charge = movement_config.time_to_full_dash_charge
	_full_dash_velocity = movement_config.full_dash_velocity	
	_dash_duration = movement_config.dash_duration

func handle_process(delta: float) -> void:
	if _charging_dash:
		_handle_dash_charging(delta)

func _handle_dash_charging(delta: float) -> void:
	_dash_charge_time = clampf(
		_dash_charge_time + delta, 
		0.0, 
		_time_to_full_dash_charge
	)
	
func handle_physics_process(_delta: float) -> void:
	if _pulse_next_physics_process: 
		_dash_forward()
		_pulse_next_physics_process = false
		_dash_charge_time = 0.0
		
func _dash_forward() -> void:
	var charge_fraction = _dash_charge_time / _time_to_full_dash_charge
	var dash_velocity = charge_fraction * _full_dash_velocity * _player.transform.basis.z
	var velocity_applier = VelocityApplier.new(_player, dash_velocity, _dash_duration)
	_scene_tree.current_scene.add_child(velocity_applier)
	
func toggle_dash_charge(is_charging: bool) -> void:
	_charging_dash = is_charging
	if not is_charging:
		_pulse_next_physics_process = true
		
