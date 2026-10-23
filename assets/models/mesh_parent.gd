extends Node3D
class_name MeshParent

const MESH_TYPE_NAME: String = "MeshInstance3D"

@onready var mesh: MeshInstance3D = find_child(MESH_TYPE_NAME, false, false) as MeshInstance3D
