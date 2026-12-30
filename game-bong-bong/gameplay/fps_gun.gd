class_name FpsGun
extends Node2D
## Súng bắn bong bóng FPS đặt chính giữa mép dưới (ảnh súng gốc + đạn bọt xà phòng cầu vồng soap-bullet.png).

const BASE_POS := Vector2(640.0, 718.0)

var aim_pos := Vector2(640.0, 320.0)
var locked_target := false

var _gun_tex: Texture2D
var _soap_tex: Texture2D
var _t := 0.0
var _recoil := 0.0
var _shots: Array[Dictionary] = []


func _ready() -> void:
	_gun_tex = Assets.theme_texture("fps-gun")
	_soap_tex = Assets.theme_texture("soap-bullet")


func _base_pos() -> Vector2:
	var vp := get_viewport_rect().size
	return Vector2(vp.x * 0.5, vp.y - 2.0)


func set_aim(pos: Vector2, is_locked: bool) -> void:
	var vp := get_viewport_rect().size
	aim_pos = Vector2(clampf(pos.x, 30.0, vp.x - 30.0), clampf(pos.y, 120.0, vp.y - 120.0))
	locked_target = is_locked


func muzzle_pos() -> Vector2:
	var bp := _base_pos()
	var dir := (aim_pos - bp).normalized()
	var tilt := clampf(dir.x, -0.78, 0.78)
	return bp + Vector2(tilt * 64.0, -184.0 + _recoil * 22.0)


func fire_at(target: Vector2, on_hit: Callable) -> void:
	_recoil = 1.0
	Assets.sfx("shoot", randf_range(0.95, 1.12))
	var start := muzzle_pos()
	_shots.append({
		"start": start,
		"end": target,
		"t": 0.0,
		"dur": 0.18,
		"cb": on_hit,
	})


func _process(delta: float) -> void:
	_t += delta
	_recoil = move_toward(_recoil, 0.0, delta * 6.8)
	var alive: Array[Dictionary] = []
	for s in _shots:
		s["t"] = float(s["t"]) + delta
		if float(s["t"]) >= float(s["dur"]):
			var cb: Callable = s["cb"]
			if cb.is_valid():
				cb.call()
		else:
			alive.append(s)
	_shots = alive
	queue_redraw()


func _draw() -> void:
	var muzzle := muzzle_pos()

	# 1. Đường ngắm bọt bóng nhỏ mờ nối từ miệng nòng súng tới tâm ngắm
	var dots := 10
	for i in range(1, dots):
		var u := float(i) / float(dots)
		var p := muzzle.lerp(aim_pos, u)
		p.y -= sin(u * PI) * 14.0
		var r := lerpf(7.5, 3.0, u)
		var col := Color("#FFF6A8") if locked_target else Color.WHITE
		col.a = lerpf(0.75, 0.32, u)
		draw_circle(p, r, col, true, -1.0, true)

	# 2. Chuỗi bóng xà phòng cầu vồng thu nhỏ theo chiều sâu phối cảnh FPS (giống ảnh mẫu!)
	for s in _shots:
		var u := clampf(float(s["t"]) / float(s["dur"]), 0.0, 1.0)
		for trail in range(4, -1, -1):
			var tu := clampf(u - trail * 0.08, 0.0, 1.0)
			if tu <= 0.0:
				continue
			var tp := (s["start"] as Vector2).lerp(s["end"] as Vector2, tu)
			tp.y -= sin(tu * PI) * 24.0
			var sz := lerpf(76.0, 26.0, tu) * (1.0 - trail * 0.12)
			if _soap_tex:
				draw_texture_rect(_soap_tex, Rect2(tp - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), false, Color(1, 1, 1, 1.0 - trail * 0.14))
			else:
				draw_circle(tp, sz * 0.5, Color(0.8, 0.96, 1.0, 0.6))

	# 3. Tâm ngắm FPS (khi chưa khóa bong bóng; khi khóa rồi thì bong bóng tự phát sáng vòng ngắm!)
	if not locked_target:
		var cr_r := 22.0 + sin(_t * 6.0) * 1.2
		draw_arc(aim_pos, cr_r, 0, TAU, 32, Color(1, 1, 1, 0.88), 3.0, true)
		for dir_v in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			draw_line(aim_pos + dir_v * (cr_r - 5.0), aim_pos + dir_v * (cr_r + 9.0), Color(1, 1, 1, 0.9), 3.2, true)
		draw_circle(aim_pos, 3.5, Color.WHITE, true, -1.0, true)

	# 4. Súng bắn bong bóng FPS (hình gốc sắc nét xoay nghiêng theo hướng ngắm + giật nòng)
	var bp := _base_pos()
	var dir := (aim_pos - bp).normalized()
	var tilt_angle := clampf(dir.x * 0.36, -0.30, 0.30)
	var recoil_y := _recoil * 22.0
	var pivot := bp + Vector2(0, recoil_y)
	draw_set_transform(pivot, tilt_angle, Vector2.ONE)
	if _gun_tex:
		var draw_w := 248.0 if Session.is_portrait() else 230.0
		var draw_h := draw_w * float(_gun_tex.get_height()) / float(maxi(1, _gun_tex.get_width()))
		draw_texture_rect(_gun_tex, Rect2(-draw_w * 0.5, -draw_h + 14.0, draw_w, draw_h), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
