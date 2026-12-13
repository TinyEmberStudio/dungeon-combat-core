extends Node3D
## Dungeon Combat Core example: a capsule "knight" and three training dummies.
## WASD move, Space attack. Uses only Health, Hitbox, Hurtbox and DamageNumbers.

const SPEED := 4.0
var _player: CharacterBody3D
var _body: MeshInstance3D
var _hitbox: Hitbox
var _cooldown := 0.0
var _info: Label
var _hits := 0


func _ready() -> void:
	_world()
	_player = _capsule_body(Color("4a7bd8"))
	_player.position = Vector3(0, 0, 2)
	add_child(_player)
	_body = _player.get_child(0)
	# a small "nose" so you can see which way the player faces
	var nose := MeshInstance3D.new()
	var nm := BoxMesh.new()
	nm.size = Vector3(0.2, 0.2, 0.35)
	nose.mesh = nm
	nose.position = Vector3(0, 1.3, -0.45)
	_player.add_child(nose)
	# the attack: a Hitbox in front of the player, opened briefly on each swing
	_hitbox = Hitbox.new()
	_hitbox.team = &"player"
	_hitbox.damage = 10
	_hitbox.radius = 0.8
	_hitbox.position = Vector3(0, 1.0, -0.9)
	_hitbox.hit.connect(func(_hurtbox, _dealt): _hits += 1)
	_player.add_child(_hitbox)
	for i in 3:
		_dummy(Vector3(-2.5 + i * 2.5, 0, -1.5))
	_hud()


func _world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("15111b")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("8a80a0")
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var ground := StaticBody3D.new()
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(12, 0.2, 9)
	mi.mesh = bm
	ground.add_child(mi)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = bm.size
	cs.shape = bs
	ground.add_child(cs)
	ground.position.y = -0.1
	add_child(ground)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 6, 6.5)
	add_child(cam)
	cam.look_at(Vector3(0, 0.5, 0))


func _capsule_body(color: Color) -> CharacterBody3D:
	var b := CharacterBody3D.new()
	var mesh := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	cm.material = mat
	mesh.mesh = cm
	mesh.position.y = 1.0
	b.add_child(mesh)
	var cs := CollisionShape3D.new()
	cs.shape = CapsuleShape3D.new()
	cs.position.y = 1.0
	b.add_child(cs)
	return b


func _dummy(pos: Vector3) -> void:
	var d := _capsule_body(Color("c8b89a"))
	d.position = pos
	add_child(d)
	var mesh: MeshInstance3D = d.get_child(0)
	# Health + Hurtbox make it damageable (the Hurtbox finds the sibling named "Health")
	var health := Health.new()
	health.name = "Health"
	health.max_hp = 30
	health.hp = 30
	d.add_child(health)
	d.add_child(Hurtbox.new())
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = 2.4
	label.pixel_size = 0.008
	d.add_child(label)
	health.changed.connect(func(hp, max_hp): label.text = "%d / %d" % [hp, max_hp])
	label.text = "30 / 30"
	health.damaged.connect(func(amount, _source):
		DamageNumbers.spawn(d, amount)
		var tw := d.create_tween()  # quick flinch
		tw.tween_property(mesh, "scale", Vector3(1.15, 0.85, 1.15), 0.06)
		tw.tween_property(mesh, "scale", Vector3.ONE, 0.12))
	health.died.connect(func(_source):
		var tw := d.create_tween()  # fall over, wait, get back up
		tw.tween_property(mesh, "rotation_degrees:x", -85.0, 0.3)
		tw.tween_interval(2.0)
		tw.tween_property(mesh, "rotation_degrees:x", 0.0, 0.3)
		tw.tween_callback(health.revive))


func _physics_process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	var dir := Vector3.ZERO
	if Input.is_physical_key_pressed(KEY_A): dir.x -= 1
	if Input.is_physical_key_pressed(KEY_D): dir.x += 1
	if Input.is_physical_key_pressed(KEY_W): dir.z -= 1
	if Input.is_physical_key_pressed(KEY_S): dir.z += 1
	dir = dir.normalized()
	_player.velocity = dir * SPEED
	_player.move_and_slide()
	if dir != Vector3.ZERO:
		_player.rotation.y = atan2(-dir.x, -dir.z)  # face the movement (-Z is forward)
	_info.text = "WASD move · Space attack    Hits: %d" % _hits


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_SPACE and _cooldown == 0.0:
		attack()


## Opens the hit window for a moment, with a little squash so the swing is visible.
func attack() -> void:
	_cooldown = 0.45
	_hitbox.activate(0.15)
	var tw := _body.create_tween()
	tw.tween_property(_body, "scale", Vector3(1.2, 0.85, 1.2), 0.07)
	tw.tween_property(_body, "scale", Vector3.ONE, 0.15)


func _hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_info = Label.new()
	_info.position = Vector2(16, 12)
	layer.add_child(_info)
