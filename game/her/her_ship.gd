extends CharacterBody3D
class_name HerShip

@export_category("configs")
@export var damage_config: HerDamageConfig
	
@export_category("nodes")
@export var mesh: MeshInstance3D = null
@export var collider: CollisionShape3D = null
