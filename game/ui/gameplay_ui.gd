extends CanvasLayer
class_name GameplayUi

enum BarType{
	HER_HEALTH = 0,
	PLAYER_HEALTH = 1,
	PLAYER_ENERGY = 2,
}

@export var bars: Dictionary[BarType, TextureProgressBar] = {}
@export var health_bars_hurt_flash_color: Color = Color.TRANSPARENT
@export var full_slide_duration: float = 8.0

var _bar_tweeners: Dictionary[BarType, ProgressBarTweener] = {}

func _ready() -> void:
	for bar: TextureProgressBar in bars.values():
		bar.value = 0.0
		
	Game.active_level_set.connect(
		_on_level_set
	)
	
func _on_level_set(level: Level) -> void:
	if level:
		_configure_player_health_bar(level.get_player())
		_configure_her(level.get_her_ship())
		level.player_energy_set.connect(_configure_player_energy_bar)

func _configure_player_health_bar(player: Player) -> void:
	var player_health_bar := bars[BarType.PLAYER_HEALTH]
	if player_health_bar:
		player_health_bar.max_value = player.damage_taker().get_max_health()
		player_health_bar.value = player_health_bar.max_value
		var health_bar_tweener := ProgressBarTweener.new(
			player_health_bar,
			player,
		)
		player.signals().player_took_damage.connect(
			_make_health_bar_update_fn(health_bar_tweener)
		)
		_bar_tweeners[BarType.PLAYER_HEALTH] = health_bar_tweener
	
func _configure_player_energy_bar(energy: PlayerEnergyManager) -> void:
	var energy_bar := bars[BarType.PLAYER_ENERGY]
	if energy_bar:
		energy_bar.max_value = energy.max_energy
		energy_bar.value = energy_bar.max_value
		var energy_bar_tweener := ProgressBarTweener.new(
			energy_bar,
			energy
		)
		energy.current_energy_set.connect(
			_make_energy_update_fn(energy_bar_tweener)
		)
		_bar_tweeners[BarType.PLAYER_ENERGY] = energy_bar_tweener

func _configure_her(her_ship: HerShip) -> void:
	var her_health_bar := bars[BarType.HER_HEALTH]
	if her_health_bar:
		her_health_bar.max_value = her_ship.damage_taker().get_max_health()
		her_health_bar.value = her_health_bar.max_value
		var health_bar_tweener := ProgressBarTweener.new(
			her_health_bar,
			her_ship,
		)
		her_ship.signals().took_damage.connect(
			_make_health_bar_update_fn(health_bar_tweener)
		)
		_bar_tweeners[BarType.PLAYER_HEALTH] = health_bar_tweener
		
func _make_health_bar_update_fn(
	health_bar_tweener: ProgressBarTweener
) -> Callable:
	return func(
		damage_taken: int, 
		_from: DamageCauser, 
		to: DamageTaker,
	):
		var damage_ratio := float(damage_taken) / float(to.get_max_health())
		var tween_duration := damage_ratio * full_slide_duration
		health_bar_tweener.tween_bar_value(
			to.get_current_health(),
			tween_duration
		)
		health_bar_tweener.flash_bar_color_then_revert(
			health_bars_hurt_flash_color,
			tween_duration
		) 
		
func _make_energy_update_fn(
	energy_bar_tweener: ProgressBarTweener
) -> Callable:
	return func(
		energy: float,
		energy_delta: float
	):
		var delta_ratio := energy_delta / energy_bar_tweener.bar_max()
		var tween_duration := delta_ratio * full_slide_duration
		energy_bar_tweener.tween_bar_value(
			energy,
			tween_duration
		)
