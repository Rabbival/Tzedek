class_name PlayerDashManager

var _player: Player = null

signal charge_fraction_updated(fraction: float)
signal player_dashing(charge_fraction: float)
signal player_done_dashing
signal toggled_charging_dash(charging: bool)

var _config: PlayerDashConfig = PlayerDashConfig.new()

var _energy_manager: PlayerEnergyManager = null
var _dash_charge_time: float = 0.0
var _charging_dash: bool = false
var _pulse_next_physics_process: bool = false
var _active_velocity_applier_count: int = 0

func _init(player: Player, config: PlayerDashConfig) -> void:
	_player = player
	_config = config
	
	_charging_dash = false
	_pulse_next_physics_process = false
	_active_velocity_applier_count = 0
	_dash_charge_time = 0.0
	
	Game.active_level_set.connect(_on_active_level_set)

func handle_process(delta: float) -> void:
	if _charging_dash:
		_handle_dash_charging(delta)

func _handle_dash_charging(delta: float) -> void:
	var energy_taken := _energy_manager.take_energy(delta * _config.energy_required_per_charge_second)
	if energy_taken <= 0:
		return
	var fraction_of_required_energy := energy_taken / (_config.energy_required_per_charge_second * delta)
	_dash_charge_time = clampf(
		_dash_charge_time + (delta * fraction_of_required_energy), 
		0.0, 
		_config.time_to_full_charge
	)
	var new_fraction := _dash_charge_time / _config.time_to_full_charge
	charge_fraction_updated.emit(sqrt(new_fraction))
	
func handle_physics_process(_delta: float) -> void:
	if _pulse_next_physics_process: 
		_dash_forward()
		_pulse_next_physics_process = false
		_dash_charge_time = 0.0
		
func _dash_forward() -> void:
	var charge_fraction := _dash_charge_time / _config.time_to_full_charge
	_apply_velocities(charge_fraction)
	player_dashing.emit(charge_fraction)
	TimeScaleManager.time_scale_request.emit(
		TimeScaleManager.DEFAULT_TIME_SCALE, 
		_config.time_scaling_on_dash_duration
	)
	
func _apply_velocities(charge_fraction: float) -> void:
	var dash_velocity_size := charge_fraction * _config.full_dash_velocity
	var velocity_applier := PulseVelocityApplier.new(
		_player, 
		dash_velocity_size * Vector3.UP, 
		_config.dash_duration, 
		_config.dash_slope_power,
		true
	)
	_active_velocity_applier_count += 1
	velocity_applier.velocity_applier_finished.connect(_on_velocity_applier_finished)
	_player.add_child(velocity_applier)
	_push_back_intersecting_areas(
		-dash_velocity_size 
		* _player.transform.basis.y
		* _config.dash_start_push_back_multiplier
	)
	
func _push_back_intersecting_areas(push_velocity: Vector3) -> void:
	for intersecting_area in _player.force_field.get_overlapping_areas():
		if intersecting_area is TriggerCollider:
			var area_push_velocity = push_velocity
			var delta_from_trigger = intersecting_area.global_position - _player.global_position
			if delta_from_trigger.angle_to(push_velocity) > PI/2:
				area_push_velocity *= -1 
			intersecting_area.request_velocity_application(area_push_velocity)
	
func _on_velocity_applier_finished(_applier: PulseVelocityApplier) -> void:
	_active_velocity_applier_count -= 1
	if _active_velocity_applier_count == 0:
		player_done_dashing.emit()
		charge_fraction_updated.emit(0.0)
	
func handle_input(event: InputEvent) -> void:
	if !_energy_manager:
		push_error("Player tried to toggle dash but no energy manager was set")
		return
		
	if Game.running_on_steam_deck():
		_handle_input_steam_deck(event)
	else:
		_handle_input_pc(event)
		
func _handle_input_steam_deck(_event: InputEvent) -> void:
	var input_vector := Input.get_vector(
		"STEAM_DECK_LEFT", 
		"STEAM_DECK_RIGHT", 
		"STEAM_DECK_UP", 
		"STEAM_DECK_DOWN"
	)
	var pressing_strong_enough := input_vector.length() > _config.vector_threshold_for_charge_on_controller
	if pressing_strong_enough:
		_toggle_dash_charge(true)
	else:
		_toggle_dash_charge(false)
		
func _handle_input_pc(event: InputEvent) -> void:
	if event.is_action_pressed("DASH"):
		_toggle_dash_charge(true)
	elif event.is_action_released("DASH"):
		_toggle_dash_charge(false)
	
func _toggle_dash_charge(is_charging: bool) -> void:
	_charging_dash = is_charging
	if is_charging:
		_request_time_scaling_on_charge()
	else:
		_pulse_next_physics_process = true
	toggled_charging_dash.emit(is_charging)

func _request_time_scaling_on_charge() -> void:
	var in_mid_movement := has_dash_velocity()
	var target_scale := (
		_config.time_scale_on_charge_mid_movement if in_mid_movement
		else _config.time_scale_on_charge
	)
	var change_duration := (
		_config.time_scaling_on_charge_duration_mid_movement if in_mid_movement
		else _config.time_scaling_on_charge_duration
	)
		
	TimeScaleManager.time_scale_request.emit(
		target_scale,
		change_duration
	)
		
func _on_active_level_set(level: Level) -> void:
	if level:
		level.player_energy_set.connect(
			func(energy: PlayerEnergyManager): 
				_energy_manager = energy
		)
		
func has_dash_velocity() -> bool:
	return _active_velocity_applier_count != 0
