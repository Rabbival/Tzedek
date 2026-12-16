class_name LevelId

enum Id {
	TUTORIAL = 0,
	MAIN = 1
}

var id: Id = Id.TUTORIAL

func _init(provided_id: Id) -> void:
	id = provided_id
