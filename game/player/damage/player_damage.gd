class_name PlayerDamage

signal toggled_damage_taker_active(active: bool)

var _player: Player = null
var _config: PlayerDamageConfig = PlayerDamageConfig.new()

var _damage_taker: DamageTaker = null
var _damage_causer: DamageCauser = null

var _damage_flasher: PlayerDamageFlasher = null
var _hurt_signs_manager: HurtSignManager = null
var _grace_period_maker: GracePeriodMaker = null

func _init(player: Player, config: PlayerDamageConfig) -> void:
	_player = player
	_damage_taker = DamageTaker.from_config(config.damage_taker)
	_config = config
	
	var damage_causer_config = DamageCauserConfig.new(0, config.damage_layers)
	_damage_causer = DamageCauser.from_config(damage_causer_config)

	_grace_period_maker = GracePeriodMaker.new(
		_player,
		_damage_taker,
		config.grace_period_config
	)
	_damage_flasher = PlayerDamageFlasher.new(
		_player.mesh,
		_damage_taker,
		_config.flasher_config,
		config.grace_period_config
	)
	_hurt_signs_manager = HurtSignManager.new(
		_player.mesh,
		_damage_taker,
		_config.hurt_signs_config
	)

	GlobalSignals.bullet_hit.connect(_on_bullet_hit)
	player.signals().player_dashing.connect(_on_player_dash)
	player.signals().charge_fraction_updated.connect(_on_charge_fraction_update)
	_damage_taker.took_damage.connect(_freeze_time_on_damage)
	_damage_taker.killed.connect(_on_player_death)

func _on_bullet_hit(bullet: Bullet, hit: Node3D) -> void:
	if (
		_damage_taker.is_active() 
		and hit is Player 
		and hit == _player
	):
		_damage_taker.take_damage(bullet.get_damage_causer())

func _on_player_dash(fraction: float) -> void:
	_damage_causer._damage = int(float(_config.max_damage) * fraction)
	_set_damage_taker_if_different(false)

func _on_charge_fraction_update(fraction: float) -> void:
	match fraction:
		var f when f <= 0.0:
			_damage_causer._damage = 0
			_set_damage_taker_if_different(true)
		var f when f >= _config.charged_enough_to_shield:
			_set_damage_taker_if_different(false)
		_:
			return

func _set_damage_taker_if_different(should_activate: bool) -> void:
	if should_activate != _damage_taker.is_active():
		_damage_taker.set_active(should_activate)
		toggled_damage_taker_active.emit(should_activate)

func _freeze_time_on_damage(
	_damage_taken: int, 
	_from: DamageCauser, 
	_to: DamageTaker,
) -> void:
	TimeScaleManager.time_freeze_request.emit(
		_config.time_freeze_on_player_taking_hit
	)
	
func _on_player_death(_killed_by: DamageCauser) -> void:
	var delay_timer = Timer.new()
	Game.get_level().add_child(delay_timer)
	delay_timer.one_shot = true
	delay_timer.wait_time = _config.player_death_duration
	delay_timer.start()
	delay_timer.timeout.connect(_declare_player_done_dying)
	
func _declare_player_done_dying() -> void:
	GlobalSignals.player_done_dying.emit()
