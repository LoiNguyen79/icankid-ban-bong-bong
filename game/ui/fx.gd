class_name Fx
## Hiệu ứng ánh sáng và hạt bay dùng chung cho màn chơi và màn kết quả.


## Hình phát sáng: cộng màu vào nền, đặt theo tâm.
static func light(parent: Node, texture_name: String, at: Vector2, width: float) -> Sprite2D:
	var node := picture(parent, texture_name, at, width)
	var glow := CanvasItemMaterial.new()
	glow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	node.material = glow
	return node


static func picture(parent: Node, texture_name: String, at: Vector2, width: float) -> Sprite2D:
	var node := Sprite2D.new()
	node.texture = Assets.theme_texture(texture_name)
	if node.texture:
		node.scale = Vector2.ONE * width / node.texture.get_width()
	node.position = at
	parent.add_child(node)
	return node


## Quầng sáng lóe lên rồi tắt.
static func flash(parent: Node, at: Vector2, width: float, seconds := 0.45) -> void:
	var node := light(parent, "glow", at, width)
	var full := node.scale
	node.scale = full * 0.3
	var tween := node.create_tween().set_parallel()
	tween.tween_property(node, "scale", full, seconds).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "modulate:a", 0.0, seconds).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(node.queue_free)


## Một chùm hạt bắn ra mọi phía rồi rơi, tự xóa khi hết. power: tốc độ bắn.
static func burst(parent: Node, texture_name: String, at: Vector2, amount: int, width: float,
		power := 420.0, seconds := 0.8) -> void:
	var texture := Assets.theme_texture(texture_name)
	if texture == null:
		return
	var node := CPUParticles2D.new()
	node.texture = texture
	node.position = at
	node.amount = amount
	node.one_shot = true
	node.explosiveness = 1.0
	node.lifetime = seconds
	node.direction = Vector2.UP
	node.spread = 180.0
	node.initial_velocity_min = power * 0.45
	node.initial_velocity_max = power
	node.damping_min = power * 0.5
	node.damping_max = power * 0.8
	node.gravity = Vector2(0, power * 0.9)
	node.angle_max = 360.0
	node.angular_velocity_min = -200.0
	node.angular_velocity_max = 200.0
	node.scale_amount_min = width * 0.55 / texture.get_width()
	node.scale_amount_max = width / texture.get_width()
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	fade.colors = PackedColorArray([Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	node.color_ramp = fade
	node.finished.connect(node.queue_free)
	parent.add_child(node)
	node.emitting = true


## Chữ điểm cộng nảy lên rồi bay đi.
static func points(parent: Node, text: String, at: Vector2) -> void:
	var node := Kit.label(text, 60, Kit.YELLOW)
	node.size = Vector2(300, 90)
	node.position = at - node.size / 2
	node.pivot_offset = node.size / 2
	node.scale = Vector2.ONE * 0.3
	parent.add_child(node)
	var tween := node.create_tween()
	tween.tween_property(node, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.25)
	tween.tween_property(node, "position:y", node.position.y - 110, 0.35)
	tween.parallel().tween_property(node, "modulate:a", 0.0, 0.35)
	tween.tween_callback(node.queue_free)


## Nảy một cái quanh tâm.
static func bounce(node: Control, amount := 1.12) -> void:
	node.pivot_offset = node.size / 2
	var tween := node.create_tween()
	tween.tween_property(node, "scale", Vector2.ONE * amount, 0.09)
	tween.tween_property(node, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
