class_name DamageNumbers
extends RefCounted
## Floating damage numbers ("-12") that pop up and fade.

static func spawn(target: Node3D, amount: int, hurt_player := false, color_override := Color(0, 0, 0, 0)) -> void:
	if target == null or not target.is_inside_tree():
		return
	var l := Label3D.new()
	l.text = str(amount)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.fixed_size = true
	l.pixel_size = 0.0016
	l.font_size = 40
	l.outline_size = 6
	l.modulate = color_override if color_override.a > 0.0 else (Color("ff5a4e") if hurt_player else Color("fff1b0"))
	var scene := target.get_tree().current_scene if target.get_tree().current_scene else target.get_tree().root
	scene.add_child(l)
	l.global_position = target.global_position + Vector3(randf_range(-0.3, 0.3), 2.0, 0)
	var tw := l.create_tween().set_parallel(true)
	tw.tween_property(l, "global_position:y", l.global_position.y + 0.8, 0.7).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.7).set_delay(0.25)
	tw.chain().tween_callback(l.queue_free)
