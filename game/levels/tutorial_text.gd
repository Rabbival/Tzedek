extends Label
class_name TutorialText

const TutorialPhase = TutorialManager.TutorialPhase

@export var tutorial_manager: TutorialManager = null
@export var text_by_phase: Dictionary[TutorialPhase, String] = {}

func _ready() -> void:
	tutorial_manager.tutorial_phase_started.connect(_on_phase_started)
	
func _on_phase_started(phase: TutorialPhase) -> void:
	text = text_by_phase.get(phase, "")
