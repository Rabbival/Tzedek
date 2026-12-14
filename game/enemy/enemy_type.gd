class_name EnemyType

enum Type{
	TEST = 0,
	FIRST = 1,
	ADVANCED = 2,
}

var _type: Type = Type.TEST

func _init(type: Type) -> void:
	_type = type

func energy_on_death() -> float:
	match _type:
		Type.TEST:
			return 20.0
		Type.FIRST:
			return 10.0
		Type.ADVANCED:
			return 40.0
		_: 
			push_error("unimpl enemy type energy_on_death")
			return 0.0

func health_on_death() -> int:
	match _type:
		Type.TEST:
			return 3
		Type.FIRST:
			return 1
		Type.ADVANCED:
			return 6
		_: 
			push_error("unimpl enemy type health_on_death")
			return 0

func get_type() -> Type:
	return _type
