class_name TetheredMascot
extends Node2D
## Mascot đang treo lơ lửng thật dưới chùm bong bóng (animation _float cử động liên tục + đung đưa nghiêng theo gió; đáp đất đổi sang _happy ăn mừng).

const GROUND_Y := 552.0
const CLOUD_Y := 392.0
const CENTER_X := 640.0

var mascot_id := "hedgehog"
var altitude := Balance.START_ALTITUDE
var target_altitude := Balance.START_ALTITUDE
var bubble_anchors: Array[Vector2] = []

var _pivot: Node2D
var _sprite: Mascot
var _owl: Mascot
var _t := 0.0
var _vel_y := 0.0
var _owl_t := -1.0
var _celebrate_t := 0.0
var _drop_bounce := 0.0


func set_mascot(who: String) -> void:
	mascot_id = who
	if _pivot:
		_pivot.queue_free()
	_pivot = Node2D.new()
	add_child(_pivot)
	_sprite = Mascot.create("%s_float" % who, 152.0)
	_sprite.position = -_sprite.custom_minimum_size * 0.5
	_pivot.add_child(_sprite)
	altitude = Balance.START_ALTITUDE
	target_altitude = Balance.START_ALTITUDE
	_celebrate_t = 0.0
	_drop_bounce = 0.0
	_update_pos(0.016)


func set_altitude_immediate(val: float) -> void:
	altitude = clampf(val, 0.0, 1.0)
	target_altitude = altitude
	_update_pos(0.016)


func set_target_altitude(val: float) -> void:
	var clamped := clampf(val, 0.0, 1.0)
	if clamped < target_altitude - 0.02:
		_drop_bounce = 1.0
	target_altitude = clamped


func trigger_celebrate() -> void:
	_celebrate_t = 1.6
	target_altitude = 0.0
	if _sprite:
		_sprite.play_anim("%s_happy" % mascot_id, mascot_id)


func trigger_owl_assist() -> void:
	_owl_t = 0.0
	if _owl == null:
		_owl = Mascot.create("owl_float", 122.0)
		add_child(_owl)
	_owl.visible = true


func mascot_center_global() -> Vector2:
	return global_position


func _process(delta: float) -> void:
	_t += delta
	var prev_alt := altitude
	altitude = lerpf(altitude, target_altitude, minf(1.0, delta * 5.2))
	_vel_y = (altitude - prev_alt) / maxf(delta, 0.001)
	if _drop_bounce > 0.0:
		_drop_bounce = maxf(0.0, _drop_bounce - delta * 2.6)
	if _celebrate_t > 0.0:
		_celebrate_t = maxf(0.0, _celebrate_t - delta)
	_update_pos(delta)
	if _owl_t >= 0.0:
		_owl_t += delta
		var u := _owl_t / 2.2
		if u >= 1.0:
			_owl_t = -1.0
			if _owl:
				_owl.visible = false
		elif _owl:
			var ox := lerpf(-480.0, 520.0, u)
			var oy := -95.0 - sin(u * PI) * 44.0
			_owl.position = Vector2(ox, oy) - _owl.custom_minimum_size * 0.5
	queue_redraw()


func _update_pos(_delta: float) -> void:
	var vp := get_viewport_rect().size
	var portrait := vp.y > vp.x
	var cx := vp.x * 0.5
	var g_y := vp.y * 0.75 if portrait else GROUND_Y
	var c_y := vp.y * 0.48 if portrait else CLOUD_Y
	var floating := altitude > 0.05
	var sway_x := sin(_t * 1.7) * (18.0 if portrait else 24.0) if floating else 0.0
	var bob_y := sin(_t * 2.55) * (10.0 if floating else 0.0)
	var bounce_y := sin(_drop_bounce * 14.0) * 14.0 * _drop_bounce
	if _celebrate_t > 0.0:
		bob_y = -absf(sin(_celebrate_t * 11.0)) * 32.0
	position = Vector2(cx + sway_x, lerpf(g_y, c_y, altitude) + bob_y + bounce_y)
	if _pivot:
		if floating and _celebrate_t <= 0.0:
			# Đung đưa nghiêng thật như đang bị chùm bóng helium kéo lơ lửng
			var swing_rot := sin(_t * 1.7 - 0.55) * 0.14 + sin(_drop_bounce * 12.0) * 0.12 * _drop_bounce
			_pivot.rotation = swing_rot
			var stretch := 1.0 + clampf(-_vel_y * 0.08, -0.05, 0.07)
			_pivot.scale = Vector2(2.0 - stretch, stretch)
		else:
			_pivot.rotation = lerpf(_pivot.rotation, 0.0, 0.25)
			_pivot.scale = Vector2.ONE


func _draw() -> void:
	var belt_local := Vector2(0, 14.0)
	if _pivot:
		belt_local = Vector2(0, 14.0).rotated(_pivot.rotation)
	for i in bubble_anchors.size():
		var anchor: Vector2 = bubble_anchors[i]
		var local_end := to_local(anchor)
		var mid := (belt_local + local_end) * 0.5 + Vector2(sin(_t * 2.4 + i * 1.2) * 13.0, 18.0)
		var prev := belt_local
		for s in range(1, 11):
			var u := float(s) / 10.0
			var pt := (1.0 - u) * (1.0 - u) * belt_local + 2.0 * (1.0 - u) * u * mid + u * u * local_end
			draw_line(prev, pt, Color(1, 1, 1, 0.94), 3.2, true)
			prev = pt
	if altitude > 0.05 and not bubble_anchors.is_empty():
		var rot := _pivot.rotation if _pivot else 0.0
		var p1 := Vector2(-30, 14).rotated(rot)
		var p2 := Vector2(30, 14).rotated(rot)
		draw_line(p1, p2, Color("#00A7C4"), 8.0, true)
		draw_circle(belt_local, 6.5, Color("#FBB315"), true, -1.0, true)
