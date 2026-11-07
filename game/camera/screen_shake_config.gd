extends Resource
class_name ScreenShakeConfig

@export var amplitude: float = 10.0
@export var frequency: float = 3.0
@export var duration: float = 1.0

func _init(
	provided_amplitude: float = 10.0,
	provided_frequency: float = 3.0,
	provided_duration: float = 1.0
) -> void:
	amplitude = provided_amplitude
	frequency = provided_frequency
	duration = provided_duration

func reduced_by_factor(factor: float) -> ScreenShakeConfig:
	return ScreenShakeConfig.new(
		self.amplitude * factor,
		self.frequency * factor,
		self.duration * factor
	)
