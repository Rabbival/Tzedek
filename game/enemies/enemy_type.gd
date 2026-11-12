class_name EnemyType

enum Type{
	TEST = 0
}

var _type: Type = Type.TEST

func _init(type: Type) -> void:
	_type = type

func energy_on_death() -> float:
	match _type:
		Type.TEST:
			return 20.0
		_: 
			push_error("unimpl enemy type energy_on_death")
			return 0.0
