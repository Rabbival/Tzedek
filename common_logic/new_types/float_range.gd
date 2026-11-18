extends Resource
class_name FloatRange

@export var range_min: float = 0.0
@export var range_max: float = 0.0

func _init(
	provided_range_min: float = 0.0,
	provided_range_max: float = 0.0
) -> void:
	range_min = minf(provided_range_min, provided_range_max)
	range_max = maxf(provided_range_max, range_min)

func in_range(number: float) -> bool:
	return number >= range_min and number <= range_max
	
func lerp(factor: float) -> float:
	return range_min + (range_max-range_min) * factor
	
func progress(value: float) -> float:
	var clamped := self.clamp(value)
	var from_min := clamped - range_min
	return from_min / (range_max-range_min)
	
func clamp(value: float) -> float:
	return clampf(value, range_min, range_max)

func random(rng: RandomNumberGenerator) -> float:
	return rng.randf_range(range_min, range_max)
	
	
	
