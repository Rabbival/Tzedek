extends Resource
class_name DamageFlasherConfig

@export var flash_color_on_hurt: Color = Color.WHITE
@export var color_when_blinking: Color = Color.TRANSPARENT
@export var flash_duration: float = 0.3
@export var flickers_after_hurt_flash: int = 4
@export var fade_out_and_destroy_duration: float = 3.0

func _init(
	provided_flash_color_on_hurt: Color = Color.WHITE,
	provided_color_when_blinking: Color = Color.TRANSPARENT,
	provided_flash_duration: float = 0.3,
	provided_flickers_after_hurt_flash: int = 4,
	provided_fade_out_and_destroy_duration: float = 3.0
) -> void:
	flash_color_on_hurt = provided_flash_color_on_hurt
	color_when_blinking = provided_color_when_blinking
	flash_duration = provided_flash_duration
	flickers_after_hurt_flash = provided_flickers_after_hurt_flash
	fade_out_and_destroy_duration = provided_fade_out_and_destroy_duration
	
