class_name PlayerDamageFlasher

var _config: PlayerDamageFlasherConfig = null
var _color_flasher: ColorFlasher = null

var _flash_canceler: Timer = null

func _init(
	mesh: MeshInstance3D, 
	damage_taker: DamageTaker,
	config: PlayerDamageFlasherConfig
) -> void:
	_config = config
	_color_flasher = ColorFlasher.new(mesh)
	
	damage_taker.took_damage.connect(_on_damage_taken)
	
	_flash_canceler = null

func _on_damage_taken(
	_damage_taken: int, 
	_from: DamageCauser,
	_to: DamageTaker
) -> void:
	if _flash_canceler:
		_flash_canceler.queue_free()
		
	_flash_canceler = _color_flasher.flash_color(
		_config.flash_color_on_hurt,
		_config.flash_duration
	)
	
	
