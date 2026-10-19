extends Node
class_name PlayerDashManager

var _charging_dash: bool = false
var _dash_charge_time: float = 0.0
var _time_to_full_dash_charge: float = 0.0


func _init(time_to_full_dash_charge: float) -> void:
	_charging_dash = false
	_dash_charge_time = 0.0
	_time_to_full_dash_charge = time_to_full_dash_charge
	

func handle_process(delta: float) -> void:
	if _charging_dash:
		_handle_dash_charging(delta)

func _handle_dash_charging(delta: float) -> void:
	_dash_charge_time = clampf(
		_dash_charge_time + delta, 
		0.0, 
		_time_to_full_dash_charge
	)
	
	print(_dash_charge_time)
	
func toggle_dash_charge(is_charging: bool) -> void:
	_charging_dash = is_charging
	if not is_charging:
		_dash_charge_time = 0.0
