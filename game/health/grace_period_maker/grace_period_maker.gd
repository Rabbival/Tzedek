extends Node
class_name GracePeriodMaker

signal grace_period_toggled(active: bool)

var _attach_timer_to: Node3D = null
var _config: GracePeriodConfig = null

var _grace_period_canceller: Timer = null

func _init(
	attach_timer_to: Node3D,
	damage_taker: DamageTaker,
	config: GracePeriodConfig
) -> void:
	_config = config
	_attach_timer_to = attach_timer_to
	
	damage_taker.took_damage.connect(_on_damage_taken)
	
	_grace_period_canceller = null

func _on_damage_taken(
	_damage_taken: int, 
	_from: DamageCauser, 
	to: DamageTaker,
) -> void:
	if _grace_period_canceller:
		_grace_period_canceller.queue_free()
		
	if to.dead():
		return
		
	_grace_period_canceller = Timer.new()
	_attach_timer_to.add_child(_grace_period_canceller)
	_grace_period_canceller.one_shot = true
	_grace_period_canceller.wait_time = _config.duration
	_grace_period_canceller.start()
	_grace_period_canceller.timeout.connect(_on_grace_period_done)
	
	grace_period_toggled.emit(true)
	
func _on_grace_period_done() -> void:
	_grace_period_canceller.queue_free()
	grace_period_toggled.emit(false)
