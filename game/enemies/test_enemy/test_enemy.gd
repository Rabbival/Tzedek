extends CharacterBody3D
class_name TestEnemy

@export var trigger_collider: TriggerCollider = null
@export var velocity_damp_factor: float = 0.84
@export var damage_taker_config: DamageTakerConfig = null

var _damage_taker: DamageTaker = null

func _ready() -> void:
	trigger_collider.body_entered.connect(_on_trigger_area_entered)
	trigger_collider.velocity_application_request.connect(_on_velocity_application_request)

	_damage_taker = DamageTaker.from_config(damage_taker_config)
	_damage_taker.killed.connect(_on_death)

	var velocity_damper = VelocityDamper.new(self, velocity_damp_factor)
	add_child(velocity_damper)

func _physics_process(_delta: float) -> void:
	move_and_slide()

func _on_trigger_area_entered(body: Node3D) -> void:
	if body == self:
		return 
	
	if body is Player:
		_on_player_intersection(body)
		
func _on_velocity_application_request(velocity_to_apply: Vector3) -> void:
	velocity += velocity_to_apply
	
func _on_player_intersection(player: Player) -> void:
	velocity += player.velocity
	_take_damage_from_player(player)
	
func _take_damage_from_player(player: Player):
	var damage_causer := player.damage_causer()
	var took_damage := _damage_taker.take_damage(damage_causer)
	if took_damage and !_damage_taker.dead():
		print("enemy now has health: ", _damage_taker._current_health)
		
#		TODO: visualize

func _on_death(_by: DamageCauser) -> void:
	queue_free()
