class_name PlayerDamageFlasher

var _mesh: MeshInstance3D = null
var _config: PlayerDamageFlasherConfig = null
var _albedo_effects: AlbedoEffectMaker = null
var _grace_period_duration: float = 0.0

var _flash_canceller: Timer = null
var _blink_timer: CounterLoopsTimer = null

func _init(
	mesh: MeshInstance3D, 
	damage_taker: DamageTaker,
	config: PlayerDamageFlasherConfig,
	grace_period_config: GracePeriodConfig
) -> void:
	_mesh = mesh
	_config = config
	_albedo_effects = AlbedoEffectMaker.new(mesh)
	_grace_period_duration = grace_period_config.duration
	
	damage_taker.took_damage.connect(_on_damage_taken)
	
	_flash_canceller = null
	_blink_timer = null

func _on_damage_taken(
	_damage_taken: int, 
	_from: DamageCauser,
	_to: DamageTaker
) -> void:
	if _flash_canceller:
		_flash_canceller.queue_free()
	if _blink_timer:
		_blink_timer.queue_free()
		
	_flash_canceller = _albedo_effects.flash_color(
		_config.flash_color_on_hurt,
		_config.flash_duration
	)
	
	if _grace_period_visualization_duration() >= 0.0:
		_flash_canceller.timeout.connect(_on_flash_done)
		
func _on_flash_done() -> void:
	_flash_canceller = null
	var flicker_duration = _grace_period_visualization_duration()
	_blink_timer = _albedo_effects.flash_continuously(
		Color.TRANSPARENT,
		flicker_duration,
		_config.flickers_after_hurt_flash
	)
	_blink_timer.loop_finished.connect(_on_blink_timer_loop_end)
	_blink_timer.finished.connect(
		func(): _blink_timer = null
	)
	
func _on_blink_timer_loop_end(loops_left: int) -> void:
	match loops_left:
		var loops when loops % 2 == 0:
			_mesh.visible = true
		_:
			_mesh.visible = false

func _grace_period_visualization_duration() -> float:
	return _grace_period_duration - _config.flash_duration
