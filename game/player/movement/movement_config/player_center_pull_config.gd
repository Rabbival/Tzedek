extends Resource
class_name PlayerCenterPullConfig

@export var pull_exponent: float = 1.0

func _init(
	provided_pull_exponent: float = 1.0
) -> void:
	pull_exponent = provided_pull_exponent

func pull_speed_to_apply(
	delta_to_her_ship: Vector2
) -> Vector2:
	var pull_speed := Vector2.ZERO
	
#	DEBUG
	print(delta_to_her_ship)
	
	var delta_from_pull_start := delta_to_her_ship.length() - GlobalConsts.ARENA_RADIUS
	if delta_from_pull_start > 0:
		return _calculate_pull(delta_from_pull_start, delta_to_her_ship)
	return pull_speed
	
func _calculate_pull(
	delta_from_pull_start: float, 
	delta_to_her_ship: Vector2
) -> Vector2:
	var direction: Vector2 = delta_to_her_ship.normalized()
	var scalar := pow(delta_from_pull_start, pull_exponent)
	return direction * scalar
