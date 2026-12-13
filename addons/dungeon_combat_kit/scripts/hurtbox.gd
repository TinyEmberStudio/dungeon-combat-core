class_name Hurtbox
extends Area3D
## The vulnerable part of a character. Forwards hits to a Health node (by default its sibling or parent's child "Health").

@export var team := &"enemy"
@export var health: Health
@export var radius := 0.45
@export var height := 1.6
## Physics layer (1-32) used for hurtboxes. Hitboxes must scan the same layer (Hitbox.hurtbox_layer).
@export_range(1, 32) var hurtbox_layer := 9


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	set_collision_layer_value(hurtbox_layer, true)
	monitorable = true
	monitoring = false
	if get_child_count() == 0:
		var cs := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = radius
		cap.height = height
		cs.shape = cap
		cs.position.y = height * 0.5
		add_child(cs)
	if health == null:
		health = get_parent().get_node_or_null("Health") as Health


func receive(amount: int, source: Node) -> int:
	return health.take_damage(amount, source) if health else 0
