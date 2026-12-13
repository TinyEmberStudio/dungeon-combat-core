class_name Hitbox
extends Area3D
## The damaging part of an attack (a sword swing, a bite). Call activate() for the frames the attack can hit.
## Every Hurtbox of another team is hit at most once per activation.

signal hit(hurtbox: Hurtbox, damage_dealt: int)

@export var damage := 10
## Hitboxes never hurt Hurtboxes of the same team.
@export var team := &"player"
@export var radius := 0.7:
	set(v):
		radius = v
		if _shape:
			_shape.radius = v

## Physics layer the hurtboxes live on (default 9; must match Hurtbox.hurtbox_layer).
@export_range(1, 32) var hurtbox_layer := 9

var _shape: SphereShape3D
var _already_hit: Array = []
var _owner_body: Node
var _generation := 0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	monitoring = false
	monitorable = false
	_owner_body = get_parent()
	if get_child_count() == 0:
		var cs := CollisionShape3D.new()
		_shape = SphereShape3D.new()
		_shape.radius = radius
		cs.shape = _shape
		add_child(cs)
	# The hitbox only scans the hurtbox layer, so it ignores walls, bodies and your other areas.
	set_collision_mask_value(hurtbox_layer, true)
	area_entered.connect(_on_area_entered)


## Opens the hit window for `duration` seconds.
func activate(duration := 0.15) -> void:
	_already_hit.clear()
	_generation += 1
	var gen := _generation
	set_deferred("monitoring", true)
	await get_tree().physics_frame
	await get_tree().physics_frame
	for a in get_overlapping_areas():
		_on_area_entered(a)
	get_tree().create_timer(duration).timeout.connect(func():
		if gen == _generation:
			set_deferred("monitoring", false))


func _on_area_entered(a: Area3D) -> void:
	var hb := a as Hurtbox
	if hb == null or hb.team == team or hb in _already_hit or not monitoring:
		return
	_already_hit.append(hb)
	var dealt := hb.receive(damage, _owner_body)
	if dealt > 0:
		hit.emit(hb, dealt)
