extends Resource
class_name PlayerDamageFlasherConfig

@export var flash_color_on_hurt: Color = Color.WHITE
@export var flash_duration: float = 0.3

func _init(
	provided_flash_color_on_hurt: Color = Color.WHITE,
	provided_flash_duration: float = 0.3,
) -> void:
	flash_color_on_hurt = provided_flash_color_on_hurt
	flash_duration = provided_flash_duration
	
