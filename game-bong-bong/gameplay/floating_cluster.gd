class_name FloatingMascotCluster
extends Node2D
## Cụm mascot treo dưới chùm bong bóng có vật lý lơ lửng thật (bong bóng bồng bềnh lệch pha, dây cong mềm nối động, mascot đung đưa nghiêng theo gió).

var _mascot: Mascot
var _mascot_pivot: Node2D
var _balloons: Array[Dictionary] = []
var _t := 0.0
var _phase := 0.0
var _base_pos := Vector2.ZERO
var _float_amp := Vector2(12.0, 16.0)
var _has_balloons := false


func setup(who: String, anim_suffix: String, pos: Vector2, height: float, color_indices: Array, phase := 0.0) -> void:
	_base_pos = pos
	position = pos
	_phase = phase
	_has_balloons = not color_indices.is_empty()

	# Mascot trong pivot để xoay nghiêng lơ lửng tự nhiên
	_mascot_pivot = Node2D.new()
	add_child(_mascot_pivot)
	_mascot = Mascot.create("%s_%s" % [who, anim_suffix], height)
	_mascot.position = -_mascot.custom_minimum_size * 0.5
	_mascot_pivot.add_child(_mascot)

	# Chùm bong bóng 3D bồng bềnh riêng từng quả phía trên mascot
	var count := color_indices.size()
	var presets: Array[Vector2] = []
	if count == 2:
		presets = [Vector2(-44, -144), Vector2(44, -152)]
	elif count >= 3:
		presets = [Vector2(-58, -138), Vector2(0, -172), Vector2(58, -136)]
	for i in mini(count, presets.size()):
		var b := BubbleItem.new()
		b.position = presets[i]
		b.configure(i, BubbleItem.ContentMode.LETTER, "", "", null, false, int(color_indices[i]))
		b.radius = 38.0
		b.float_phase = phase + i * 1.35
		add_child(b)
		_balloons.append({
			"node": b,
			"base": presets[i],
			"phase": phase + i * 1.45,
			"freq": 1.65 + i * 0.25,
		})


func _process(delta: float) -> void:
	_t += delta
	var p := _t + _phase
	# Cả cụm bồng bềnh nhẹ theo luồng khí (có độ trễ nhẹ giữa bóng và mascot)
	var cluster_dx := sin(p * 0.95) * _float_amp.x
	var cluster_dy := sin(p * 1.45) * _float_amp.y
	position = _base_pos + Vector2(cluster_dx, cluster_dy)

	# Mascot đung đưa nghiêng như con lắc nhẹ dưới dây bóng
	if _mascot_pivot:
		if _has_balloons:
			_mascot_pivot.position = Vector2(sin(p * 1.3 - 0.5) * 6.0, sin(p * 1.45 - 0.55) * 7.0)
			_mascot_pivot.rotation = sin(p * 1.25) * 0.11
		else:
			_mascot_pivot.position = Vector2(0.0, sin(p * 2.1) * 9.0)
			_mascot_pivot.rotation = sin(p * 1.4) * 0.05

	# Từng quả bong bóng bồng bềnh độc lập + nghiêng nhẹ theo gió
	for info in _balloons:
		var b: BubbleItem = info["node"]
		var base: Vector2 = info["base"]
		var bp: float = _t * float(info["freq"]) + float(info["phase"])
		b.position = base + Vector2(sin(bp * 0.9) * 9.0, cos(bp * 1.15) * 10.0)
		b.rotation = sin(bp * 0.85) * 0.13

	queue_redraw()


func _draw() -> void:
	if _balloons.is_empty() or _mascot_pivot == null:
		return
	var anchor := _mascot_pivot.position + Vector2(0, 12.0)
	for info in _balloons:
		var b: BubbleItem = info["node"]
		var knot := b.position + Vector2(0, b.radius * 1.12).rotated(b.rotation)
		var mid := (anchor + knot) * 0.5 + Vector2(sin(_t * 2.2 + float(info["phase"])) * 10.0, 14.0)
		var prev := anchor
		for s in range(1, 9):
			var u := float(s) / 8.0
			var pt := (1.0 - u) * (1.0 - u) * anchor + 2.0 * (1.0 - u) * u * mid + u * u * knot
			draw_line(prev, pt, Color(1, 1, 1, 0.92), 2.8, true)
			prev = pt
