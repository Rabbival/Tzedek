extends Node3D
class_name TutorialManager

signal tutorial_phase_started(phase: TutorialPhase)

enum TutorialPhase{
	MOVEMENT = 0,
	BLAST = 1,
	FIGHT = 2
}

var _current_phase: TutorialPhase = TutorialPhase.MOVEMENT

func _ready() -> void:
	_set_phase(TutorialPhase.MOVEMENT)

func _set_phase(phase: TutorialPhase) -> void:
	_current_phase = phase
	tutorial_phase_started.emit(phase)
