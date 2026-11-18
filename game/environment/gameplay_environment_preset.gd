extends Resource
class_name GameplayEnvironmentPreset

@export var glow_intensity: float = 0.0
@export var glow_strength: float = 0.0
@export var glow_bloom: float = 0.0
@export var adjustment_brightness: float = 0.0
@export var adjustment_contrast: float = 0.0

func _init(
 provided_glow_intensity: float = 0.0,
 provided_glow_strength: float = 0.0,
 provided_glow_bloom: float = 0.0,
 provided_adjustment_brightness: float = 0.0,
 provided_adjustment_contrast: float = 0.0,
) -> void:
	glow_intensity = provided_glow_intensity
	glow_strength = provided_glow_strength
	glow_bloom = provided_glow_bloom
	adjustment_brightness = provided_adjustment_brightness
	adjustment_contrast = provided_adjustment_contrast

static func from_environment(gameplay_environment: GameplayEnviorment) -> GameplayEnvironmentPreset:
	var preset := GameplayEnvironmentPreset.new()
	var env := gameplay_environment.environment
	preset.glow_intensity = env.glow_intensity
	preset.glow_strength = env.glow_strength
	preset.glow_bloom = env.glow_bloom
	preset.adjustment_brightness = env.adjustment_brightness
	preset.adjustment_contrast = env.adjustment_contrast
	return preset

func transitioned_into(other: GameplayEnvironmentPreset, progress: float) -> GameplayEnvironmentPreset:
	var result := self.duplicate_deep()
	result.glow_intensity = result.glow_intensity + progress * (other.glow_intensity - result.glow_intensity)
	result.glow_strength = result.glow_strength + progress * (other.glow_strength - result.glow_strength)
	result.glow_bloom = result.glow_bloom + progress * (other.glow_bloom - result.glow_bloom)
	result.adjustment_brightness = result.adjustment_brightness + progress * (other.adjustment_brightness - result.adjustment_brightness)
	result.adjustment_contrast = result.adjustment_contrast + progress * (other.adjustment_contrast - result.adjustment_contrast)
	return result
	
