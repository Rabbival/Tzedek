class_name HerShipDamage

const SPEED_FROM_BULLET_HIT_MULTIPLIER: float = 10.0

var _ship: HerShip = null
var _config: HerDamageConfig = HerDamageConfig.new()

var _damage_taker: DamageTaker = null

var _damage_flasher: DamageFlasher = null
var _hurt_signs_manager: HurtSignManager = null
var _grace_period_maker: GracePeriodMaker = null
var _screen_shaker: ScreenShakerOnHurt = null

func _init(ship: HerShip, config: HerDamageConfig) -> void:
	_ship = ship
	_damage_taker = DamageTaker.from_config(config.damage_taker)
	_config = config
	
	_grace_period_maker = GracePeriodMaker.new(
		ship,
		_damage_taker,
		config.grace_period_config
	)
	_damage_flasher = DamageFlasher.new(
		ship.mesh,
		_damage_taker,
		config.flasher_config,
		config.grace_period_config
	)
	_hurt_signs_manager = HurtSignManager.new(
		ship.mesh,
		_damage_taker,
		config.hurt_signs_config
	)
	_screen_shaker = ScreenShakerOnHurt.new(
		_damage_taker,
		config.max_shake_on_hit,
		config.max_health_reduction_factor_for_shake
	)

	GlobalSignals.bullet_hit.connect(_on_bullet_hit)
	GlobalSignals.an_enemy_died.connect(_on_enemy_death)
	_damage_taker.took_damage.connect(_on_damage_taken)
	_damage_taker.killed.connect(_on_her_ship_death)

func _on_bullet_hit(bullet: Bullet, hit: Node3D) -> void:
	if (
		_damage_taker.is_active() 
		and hit is HerShip 
		and hit == _ship
	):
		_damage_taker.take_damage(bullet.get_damage_causer())
		_ship.velocity += bullet.directed_velocity() * SPEED_FROM_BULLET_HIT_MULTIPLIER

func _on_enemy_death(enemy: Enemy) -> void:
	_damage_taker.heal(enemy.health_on_death())

func _on_damage_taken(
	_damage_taken: int, 
	_from: DamageCauser, 
	_to: DamageTaker,
) -> void:
	TimeScaleManager.time_freeze_request.emit(
		_config.time_freeze_when_taking_hit
	)
	
func _on_her_ship_death(_killed_by: DamageCauser) -> void:
	_declare_death_after_delay()
	var camera = Game.get_camera()
	if camera is GameplayCamera:
		camera.request_new_target.emit(_ship)
	Transitioner.perform_transition(true, _config.death_duration)
	
func _declare_death_after_delay() -> void:
	var delay_timer := Timer.new()
	Game.get_level().add_child(delay_timer)
	delay_timer.one_shot = true
	delay_timer.wait_time = _config.death_duration
	delay_timer.start()
	delay_timer.timeout.connect(_declare_player_done_dying)
	
func _declare_player_done_dying() -> void:
	GlobalSignals.game_reset_request.emit()
