extends Node3D
class_name TutorialManager

signal tutorial_phase_started(phase: TutorialPhase)

enum TutorialPhase{
	MOVEMENT = 0,
	BLAST = 1,
	FIGHT = 2,
	DONE = 3
}

@export var fight_batch: EnemySpawnBatch = null

var _current_phase: TutorialPhase = TutorialPhase.MOVEMENT
var _enemy_manager: EnemyManager = null

func _ready() -> void:
	_set_phase(TutorialPhase.MOVEMENT)
	Game.active_level_set.connect(_on_level_set)
	
func _input(event: InputEvent) -> void:
	if (
		_current_phase == TutorialPhase.MOVEMENT
		 and event.is_action_released("DASH")
	):
		_set_phase(TutorialPhase.BLAST)
	elif (
		_current_phase == TutorialPhase.BLAST
		 and event.is_action_pressed("BLAST")
	):
		_set_phase(TutorialPhase.FIGHT)
	
func _on_level_set(level: Level) -> void:
	_enemy_manager = level.enemy_manager

func _set_phase(phase: TutorialPhase) -> void:
	_current_phase = phase
	tutorial_phase_started.emit(phase)
	if phase == TutorialPhase.FIGHT:
		_enemy_manager.spawn_batch(fight_batch)
