class_name PlayerMovement

var _player: Player = null
var _config: PlayerMovementConfig = null
var _dash_manager: PlayerDashManager = null
var _center_pull_manager: PlayerPullToCenterManager = null
var _rotation_manager: PlayerRotationManager = null
var _velocity_damper: VelocityDamper = null

func _init(
	player: Player, 
	config: PlayerMovementConfig,
):
	_player = player
	_config = config
	
	_dash_manager = PlayerDashManager.new(player, config.dash_config)
	_center_pull_manager = PlayerPullToCenterManager.new(player, config.pull_to_center_config)
	_rotation_manager = PlayerRotationManager.new(player, config.rotation_tween_maker_config)
	
	_velocity_damper = VelocityDamper.new(_player, config.velocity_damp_factor)
	_player.add_child(_velocity_damper)
	
	_dash_manager.toggled_charging_dash.connect(_on_charge_toggle)
	
func handle_process(delta: float) -> void:
	_dash_manager.handle_process(delta)
	
func handle_physics_process(delta: float) -> void:
	_dash_manager.handle_physics_process(delta)
	_center_pull_manager.handle_physics_process(delta)
	
	if !Game.running_on_steam_deck():
		_rotation_manager.handle_physics_process(delta)
	
	_player.move_and_slide()

func handle_input(event: InputEvent) -> void:
	_dash_manager.handle_input(event)
	
	if Game.running_on_steam_deck():
		_rotation_manager.handle_input(event)

func _on_charge_toggle(charging: bool) -> void:
	var damp_factor := (
		_config.velocity_damp_factor_when_charging if charging 
		else _config.velocity_damp_factor
	)
	_velocity_damper.set_damping(damp_factor)
