extends Node2D
## Cành đào, cành mai và đèn lồng nằm sát rìa, phía sau giao diện và bong bóng.

const INK := Color("#823E42")
const GOLD := Color("#FFE397")
const RUBY := Color("#C52847")
const PETALS := [Color("#FF96AB"), Color("#FFE07B")]
const PETAL_LIGHT := [Color("#FFD0DA"), Color("#FFF0AE")]
const PETAL_SHADOW := [Color("#DE5F7A"), Color("#EBA044")]

var gameplay := false


func _ready() -> void:
	get_viewport().size_changed.connect(queue_redraw)


func _draw() -> void:
	var vp := get_viewport_rect().size
	var portrait := vp.y > vp.x
	var scale_factor := clampf(vp.x / 1240.0, 0.55, 1.2)
	if gameplay:
		scale_factor *= 0.84

	for side in 2:
		var origin := Vector2(0.0 if side == 0 else vp.x, 0.0)
		var direction := 1.0 if side == 0 else -1.0
		draw_set_transform(origin, 0.0, Vector2(direction, 1.0) * scale_factor)
		_draw_branch(side)
		_draw_lantern(Vector2(80.0, 37.0), 1.0, 45.0)
		_draw_lantern(Vector2(166.0, 22.0), 0.63, 37.0)

		var lower := origin + Vector2(0.0, vp.y)
		draw_set_transform(lower, 0.0, Vector2(direction, -1.0) * scale_factor)
		_draw_cloud_trim()

	if not gameplay:
		var y := vp.y * (0.19 if portrait else 0.28)
		draw_set_transform(Vector2(vp.x * 0.2, y), 0.0, Vector2.ONE * scale_factor)
		_draw_sparkles()
		draw_set_transform(Vector2(vp.x * 0.8, y), 0.0, Vector2(-1, 1) * scale_factor)
		_draw_sparkles()
	draw_set_transform(Vector2.ZERO)


func _draw_branch(side: int) -> void:
	var branch := PackedVector2Array([Vector2(-14, 28), Vector2(39, 33), Vector2(93, 26),
		Vector2(146, 19), Vector2(206, 4), Vector2(239, -12)])
	draw_polyline(branch, INK, 9.0, true)
	draw_polyline(branch, Color("#A95E51"), 4.0, true)
	draw_line(Vector2(20, 31), Vector2(53, 63), INK, 5.0, true)
	draw_line(Vector2(53, 63), Vector2(124, 65), INK, 3.0, true)
	draw_line(Vector2(103, 26), Vector2(143, 49), INK, 4.0, true)
	draw_line(Vector2(143, 49), Vector2(198, 45), INK, 2.5, true)
	draw_line(Vector2(66, 31), Vector2(115, -3), INK, 3.5, true)

	draw_line(Vector2(53, 63), Vector2(74, 82), INK, 2.0, true)
	draw_line(Vector2(143, 49), Vector2(166, 64), INK, 2.0, true)
	_draw_leaf(Vector2(72, 57), -0.6, side)
	_draw_leaf(Vector2(154, 23), 0.5, side)
	_draw_leaf(Vector2(197, 45), -0.5, side)

	_draw_flower(Vector2(25, 23), 13, side)
	_draw_flower(Vector2(52, 57), 12, side)
	_draw_flower(Vector2(75, 76), 8, side)
	_draw_flower(Vector2(117, 6), 15, side)
	_draw_flower(Vector2(145, 43), 13, side)
	_draw_flower(Vector2(161, 62), 8, side)
	_draw_flower(Vector2(207, 8), 11, side)
	_draw_flower(Vector2(187, 46), 7, side)
	draw_circle(Vector2(102, 66), 3.5, PETALS[side], true)
	draw_circle(Vector2(217, 33), 3.0, PETALS[side], true)


func _draw_leaf(at: Vector2, angle: float, side: int) -> void:
	var shape := PackedVector2Array([Vector2.ZERO, Vector2(10, -6), Vector2(23, -4),
		Vector2(17, 3), Vector2(8, 5)])
	for i in shape.size():
		shape[i] = at + shape[i].rotated(angle)
	draw_colored_polygon(shape, Color("#6B936D") if side == 0 else Color("#7B9952"))


func _draw_flower(at: Vector2, radius: float, side: int) -> void:
	for i in 5:
		var direction := Vector2.from_angle(i * TAU / 5.0 - PI / 2.0)
		var petal := at + direction * radius * 0.6
		draw_circle(petal + Vector2(0, 1.4), radius * 0.56, PETAL_SHADOW[side], true)
		draw_circle(petal, radius * 0.55, PETALS[side], true)
		draw_circle(petal + direction * radius * 0.19 + Vector2(-1, -1), radius * 0.29,
			PETAL_LIGHT[side], true)
	draw_circle(at, radius * 0.28, Color("#C65D4D"), true)
	draw_circle(at - Vector2(0, 0.7), radius * 0.19, GOLD, true)


func _draw_lantern(hook: Vector2, size_factor: float, cord: float) -> void:
	var center := hook + Vector2(0, cord + 25.0 * size_factor)
	var radii := Vector2(29, 24) * size_factor
	draw_line(hook, center - Vector2(0, radii.y), INK, 2.0, true)
	draw_line(center + Vector2(0, radii.y), center + Vector2(0, 40) * size_factor, Color("#AC5633"), 2.2, true)
	draw_circle(center + Vector2(0, 33) * size_factor, 3.5 * size_factor, GOLD, true)
	for i in range(-2, 3):
		draw_line(center + Vector2(0, 38) * size_factor,
			center + Vector2(2.2 * i, 52 - absi(i)) * size_factor, Color("#ECA040"), 1.5, true)
	_draw_oval(center + Vector2(0, 1.8), radii + Vector2(1.5, 1.5), Color("#9E2945"))
	_draw_oval(center, radii, RUBY)
	_draw_oval(center - Vector2(1.5, 2), radii * Vector2(0.76, 0.91), Color("#E84650"))
	_draw_oval(center - Vector2(1.5, 3), radii * Vector2(0.37, 0.86), Color("#F65D57"))
	for lean in [-1.0, 1.0]:
		var rib := PackedVector2Array()
		for j in 13:
			var progress := float(j) / 12.0
			rib.append(center + Vector2(lean * radii.x * 0.63 * sin(PI * progress),
				lerpf(-radii.y * 0.91, radii.y * 0.91, progress)))
		draw_polyline(rib, Color("#FFAF73"), 1.3 * size_factor, true)
	for end in [-1.0, 1.0]:
		var cap := center + Vector2(-12.0 * size_factor, end * radii.y - 2.5 * size_factor)
		draw_rect(Rect2(cap, Vector2(24, 5) * size_factor), Color("#D18A3F"))
		draw_line(cap + Vector2(0, 1), cap + Vector2(24 * size_factor, 1), GOLD, 1.6 * size_factor, true)
	_draw_diamond(center, 7.5 * size_factor, GOLD)
	_draw_diamond(center, 3.2 * size_factor, Color("#F98653"))


func _draw_oval(at: Vector2, radii: Vector2, color: Color) -> void:
	var shape := PackedVector2Array()
	for i in 44:
		shape.append(at + radii * Vector2.from_angle(i * TAU / 44.0))
	draw_colored_polygon(shape, color)


func _draw_diamond(at: Vector2, radius: float, col: Color) -> void:
	var shape := PackedVector2Array([at + Vector2(0, -radius), at + Vector2(radius * 0.8, 0),
		at + Vector2(0, radius), at + Vector2(-radius * 0.8, 0)])
	draw_colored_polygon(shape, col)


func _draw_sparkles() -> void:
	var glint := Color("#FFF1BB")
	_draw_diamond(Vector2(-22, 1), 10, glint)
	_draw_diamond(Vector2(16, 35), 5, glint)
	_draw_diamond(Vector2(19, -17), 5, Color("#FFD48D"))
	draw_circle(Vector2(-50, 37), 3.0, glint, true)


func _draw_cloud_trim() -> void:
	var glint := Color(1.0, 0.92, 0.69, 0.8)
	for i in 3:
		var start := Vector2(8.0 + i * 48.0, 16.0 - i * 7.0)
		draw_arc(start, 30, 0.0, PI, 25, glint, 2.4, true)
		draw_arc(start, 24, 0.0, PI, 25, glint, 1.3, true)
	_draw_diamond(Vector2(125, 45), 4.0, GOLD)
