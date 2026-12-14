extends Resource
class_name EnemyDamageTrackerConfig

@export var max_shake: ScreenShakeConfig = null
@export var damage_taken_responded_with_screen_shake: FloatRange = null

func _init(
	provided_max_shake: ScreenShakeConfig = null,
	provided_damage_taken_responded_with_screen_shake: FloatRange = null
) -> void:
	max_shake = provided_max_shake
	damage_taken_responded_with_screen_shake = provided_damage_taken_responded_with_screen_shake
