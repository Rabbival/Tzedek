extends CanvasLayer
class_name GameplayUi

enum BarType{
	HER_HEALTH = 0,
	PLAYER_HEALTH = 1,
	PLAYER_ENERGY = 2,
}

@export var bars: Dictionary[BarType, TextureProgressBar] = {}
@export var full_slide_duration: float = 1.0

var _ongoing_tweens: Dictionary[BarType, Tween] = {}
var _player: Player = null
var _her_ship: HerShip = null

func _ready() -> void:
	for bar: TextureProgressBar in bars.values():
		bar.value = 0.0
		
	Game.active_level_set.connect(
		_on_level_set
	)
	
func _on_level_set(level: Level) -> void:
	if level:
		_configure_player(level.get_player())
		_configure_her(level.get_her_ship())

func _configure_player(player: Player) -> void:
	_player = player
	
	var player_health_bar := bars[BarType.PLAYER_HEALTH]
	if player_health_bar:
		player_health_bar.max_value = player.damage_taker().get_max_health()
		player_health_bar.value = player_health_bar.max_value
	player.signals().player_took_damage.connect(
		_on_player_took_damage
	)
	
func _configure_her(her_ship: HerShip) -> void:
	_her_ship = her_ship
	
	var her_health_bar := bars[BarType.HER_HEALTH]
	if her_health_bar:
		her_health_bar.max_value = her_ship.damage_taker().get_max_health()
		her_health_bar.value = her_health_bar.max_value
	her_ship.signals().took_damage.connect(
		_on_her_ship_took_damage
	)
	
func _on_player_took_damage(
	damage_taken: int, 
	_from: DamageCauser, 
	to: DamageTaker,
) -> void:
	var damage_ratio := float(damage_taken) / float(to.get_max_health())
	_tween_bar_value(
		BarType.PLAYER_HEALTH,
		to.get_current_health(),
		damage_ratio * full_slide_duration
	)

func _on_her_ship_took_damage(
	damage_taken: int, 
	_from: DamageCauser, 
	to: DamageTaker,
) -> void:
	var damage_ratio := float(damage_taken) / float(to.get_max_health())
	_tween_bar_value(
		BarType.HER_HEALTH,
		to.get_current_health(),
		damage_ratio * full_slide_duration
	)

func _tween_bar_value(
	bar_type: BarType,
	new_value: float,
	tween_duration: float
) -> void:
	var parent_node: Node3D = _player
	if bar_type == BarType.HER_HEALTH:
		parent_node = _her_ship
	var current_value := 0.0
	var ongoing_tween: Tween = _ongoing_tweens.get(bar_type, null)
	if ongoing_tween:
		ongoing_tween.kill()
	var tween_fn := func(value: float):
		_set_bar_value(bar_type, value)
	var free_fn := func():
		_ongoing_tweens.erase(bar_type)
	var maybe_bar_value := _get_bar_value(bar_type)
	if maybe_bar_value:
		current_value = maybe_bar_value.value
		
	var tween = parent_node.create_tween()
	tween.tween_method(
		tween_fn, 
		current_value, 
		new_value,
		tween_duration
	)
	tween.tween_callback(free_fn)
	_ongoing_tweens[bar_type] = tween
	
func _set_bar_value(bar_type: BarType, value: float) -> void:
	var bar: TextureProgressBar = bars.get(bar_type, null)
	if bar:
		bar.value = value
		
func _get_bar_value(bar_type: BarType) -> HeapedFloat:
	var bar: TextureProgressBar = bars.get(bar_type, null)
	if bar:
		return HeapedFloat.new(bar.value)
	else:
		return null
