extends CanvasLayer
class_name GameplayUi

enum BarType{
	HER_HEALTH = 0,
	PLAYER_HEALTH = 1,
	#PLAYER_ENERGY = 2,
}

@export var bars: Dictionary[BarType, TextureProgressBar] = {}
@export var health_bars_hurt_flash_color: Color = Color.TRANSPARENT
@export var health_bars_healed_flash_color: Color = Color.TRANSPARENT
@export var full_slide_duration: float = 8.0
@export var countdown_label: Label = null
@export var victory_label: Label = null

var _bar_tweeners: Dictionary[BarType, ProgressBarTweener] = {}

func _ready() -> void:
	victory_label.visible = false
	
	for bar: TextureProgressBar in bars.values():
		if bar:
			bar.value = 0.0
		
	Game.active_level_set.connect(
		_on_level_set
	)
	
func _on_level_set(level: Level) -> void:
	if level:
		victory_label.visible = false
		
		_configure_player_health_bar(level.get_player())
		_configure_her(level.get_her_ship())
		#level.player_energy_set.connect(_configure_player_energy_bar)
		
		level.enemy_manager.spawner_signal().connect(_on_enemy_spawner_tick)
		level.level_complete.connect(_on_level_complete)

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
			_on_damage_taker_damaged.bind(health_bar_tweener)
		)
		player.signals().player_healed.connect(
			_on_damage_taker_healed.bind(health_bar_tweener)
		)
		_bar_tweeners[BarType.PLAYER_HEALTH] = health_bar_tweener
	
#func _configure_player_energy_bar(energy: PlayerEnergyManager) -> void:
	#var energy_bar := bars[BarType.PLAYER_ENERGY]
	#if energy_bar:
		#energy_bar.max_value = energy.max_energy
		#energy_bar.value = energy_bar.max_value
		#var energy_bar_tweener := ProgressBarTweener.new(
			#energy_bar,
			#energy
		#)
		#energy.current_energy_set.connect(
			#_update_energy_bar.bind(energy_bar_tweener)
		#)
		#_bar_tweeners[BarType.PLAYER_ENERGY] = energy_bar_tweener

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
			_on_damage_taker_damaged.bind(health_bar_tweener)
		)
		her_ship.signals().healed.connect(
			_on_damage_taker_healed.bind(health_bar_tweener)
		)
		_bar_tweeners[BarType.PLAYER_HEALTH] = health_bar_tweener
		
func _on_damage_taker_damaged(
	damage_taken: int, 
	_from: DamageCauser, 
	to: DamageTaker,
	health_bar_tweener: ProgressBarTweener
) -> void:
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
	
func _on_damage_taker_healed(
	healed: int,
	damage_taker: DamageTaker,
	health_bar_tweener: ProgressBarTweener
) -> void:
	var heal_ratio := float(healed) / float(damage_taker.get_max_health())
	var tween_duration := heal_ratio * full_slide_duration
	health_bar_tweener.tween_bar_value(
		damage_taker.get_current_health(),
		tween_duration
	)
	health_bar_tweener.flash_bar_color_then_revert(
		health_bars_healed_flash_color,
		tween_duration
	) 
		
#func _update_energy_bar(
	#energy: float,
	#energy_delta: float,
	#energy_bar_tweener: ProgressBarTweener
#) -> void:
	#var delta_ratio := energy_delta / energy_bar_tweener.bar_max()
	#var tween_duration := delta_ratio * full_slide_duration
	#energy_bar_tweener.tween_bar_value(
		#energy,
		#tween_duration
	#)

func _on_enemy_spawner_tick(seconds_left: int) -> void:
	match seconds_left:
		1: 
			countdown_label.text = "."
		2: 
			countdown_label.text = ". ."
		3: 
			countdown_label.text = ". . ."
		_: 
			countdown_label.text = ""

func _on_level_complete() -> void:
	victory_label.visible = true
	
