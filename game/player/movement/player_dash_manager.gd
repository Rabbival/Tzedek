class_name PlayerDashManager

var _player: Player = null

const FEAR: bool = false

signal charge_fraction_updated(fraction: float)

var _dash_charge_time: float = 0.0
var _time_to_full_dash_charge: float = 0.0
var _full_dash_velocity: float = 0.0
var _dash_duration: float = 0.0

var _charging_dash: bool = false
var _pulse_next_physics_process: bool = false
var _active_velocity_applier_count: int = 0

func _init(player: Player, movement_config: PlayerMovementConfig) -> void:
	_player = player
	
	_charging_dash = false
	_pulse_next_physics_process = false
	_active_velocity_applier_count = 0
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
	var new_fraction = _dash_charge_time / _time_to_full_dash_charge
	charge_fraction_updated.emit(new_fraction)
	
func handle_physics_process(_delta: float) -> void:
	if _pulse_next_physics_process: 
		_dash_forward()
		_pulse_next_physics_process = false
		_dash_charge_time = 0.0
		
func _dash_forward() -> void:
	var charge_fraction := _dash_charge_time / _time_to_full_dash_charge
	_apply_velocities(charge_fraction)
	_player._damage.set_damage_causer_by_fraction(charge_fraction)
	
func _apply_velocities(charge_fraction: float) -> void:
	var dash_velocity_size := charge_fraction * _full_dash_velocity
	var velocity_applier := VelocityApplier.new(
		_player, 
		dash_velocity_size * Vector3.UP, 
		_dash_duration, 
		true
	)
	_active_velocity_applier_count += 1
	velocity_applier.velocity_applier_finished.connect(_on_velocity_applier_finished)
	Game.make_child_of_root(velocity_applier)
	_push_back_intersecting_areas(dash_velocity_size * _player.transform.basis.y)
	
func _push_back_intersecting_areas(push_velocity: Vector3) -> void:
	for intersecting_area in _player.force_field.get_overlapping_areas():
		if intersecting_area is TriggerCollider:
			intersecting_area.request_velocity_application(push_velocity)
	
func _on_velocity_applier_finished(_applier: VelocityApplier) -> void:
	_active_velocity_applier_count -= 1
	if _active_velocity_applier_count == 0:
		_player._damage.reset_damage_causer()
		charge_fraction_updated.emit(0.0)
	
func toggle_dash_charge(is_charging: bool) -> void:
	_charging_dash = is_charging
	if not is_charging:
		_pulse_next_physics_process = true
		
