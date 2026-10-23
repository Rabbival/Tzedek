extends Resource
class_name PlayerCenterPullConfig

@export var center: Vector2  = Vector2.ZERO
@export var start_pulling_from: float = 100.0
@export var pull_exponent: float = 1.0

func _init(
	provided_center: Vector2 = Vector2.ZERO,
	provided_start_pulling_from: float = 100.0,
	provided_pull_exponent: float = 1.0
) -> void:
	self.center = provided_center
	self.start_pulling_from = provided_start_pulling_from
	self.pull_exponent = provided_pull_exponent

func pull_speed_to_apply(player_location: Vector2) -> Vector2:
	var pull_speed = Vector2.ZERO
	var distance_from_center := player_location.distance_to(center)
	var delta_from_pull_start := distance_from_center - start_pulling_from
	if delta_from_pull_start > 0:
		return _calculate_pull(delta_from_pull_start, player_location)
	return pull_speed
	
func _calculate_pull(
	delta_from_pull_start: float, 
	player_location: Vector2
) -> Vector2:
	var direction: Vector2 = (center - player_location).normalized()
	var scalar := pow(delta_from_pull_start, pull_exponent)
	return direction * scalar
