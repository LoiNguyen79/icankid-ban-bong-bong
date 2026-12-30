class_name SkyBg
extends Node2D
## Nền Vườn Trên Mây tách nhiều lớp chuyển động mượt (bầu trời, mây trôi cao, khinh khí cầu, mây xa, đảo lâu đài & vòng quay, mây giữa, mây tiền cảnh).

const W := 1280.0
const H := 720.0
const ART_SCALE := 0.5  # các lớp nền lưu gấp đôi kích thước vẽ để nét trên màn hình lớn
const TetCornerArt := preload("res://gameplay/tet_corner_art.gd")
const TetPetals := preload("res://gameplay/tet_petals.gd")

var gameplay := false
var _spring_sky: GradientTexture2D
var _sun_glow: GradientTexture2D
var _sky_tex: Texture2D
var _castle_tex: Texture2D
var _ferris_tex: Texture2D
var _clouds_back: Texture2D
var _clouds_mid: Texture2D
var _clouds_front: Texture2D
var _puff_left: Texture2D
var _puff_right: Texture2D
var _cloud_float_1: Texture2D
var _cloud_float_2: Texture2D
var _balloon_tex: Texture2D

var _t := 0.0
var _round_index := 0
var _warning_alpha := 0.0
var _confetti: Array[Dictionary] = []

const ROUND_TINTS := [
	Color(1.0, 1.0, 1.0, 1.0),       # Vòng 1: Trời sáng trong
	Color(0.95, 0.99, 1.0, 1.0),     # Vòng 2: Trời xanh cao
	Color(1.0, 0.93, 0.84, 1.0),     # Vòng 3: Nắng chiều ấm áp
	Color(0.98, 0.94, 1.0, 1.0),     # Vòng 4: Lễ hội rực rỡ
]


func _ready() -> void:
	if Session.is_tet:
		var spring_gradient := Gradient.new()
		spring_gradient.offsets = PackedFloat32Array([0.0, 0.26, 0.66, 1.0])
		spring_gradient.colors = PackedColorArray([
			Color("#83D9F8"), Color("#C1EFFB"), Color("#FFF3C8"), Color("#FFE7A3"),
		])
		_spring_sky = GradientTexture2D.new()
		_spring_sky.gradient = spring_gradient
		_spring_sky.width = 2
		_spring_sky.height = 256
		_spring_sky.fill_to = Vector2(0, 1)
		var sunlight := Gradient.new()
		sunlight.offsets = PackedFloat32Array([0.0, 0.15, 0.18, 0.35, 0.65, 1.0])
		sunlight.colors = PackedColorArray([Color("#FFFFEA"), Color("#FFFBCD"),
			Color("#FFEF9FBB"), Color("#FFF4B680"), Color("#FFF2BC38"), Color("#FFF7D100")])
		_sun_glow = GradientTexture2D.new()
		_sun_glow.gradient = sunlight
		_sun_glow.fill = GradientTexture2D.FILL_RADIAL
		_sun_glow.fill_from = Vector2(0.5, 0.5)
		_sun_glow.fill_to = Vector2(1.0, 0.5)
		_sun_glow.width = 256
		_sun_glow.height = 256
		var spring_material := ShaderMaterial.new()
		spring_material.shader = preload("res://gameplay/spring_clouds.gdshader")
		material = spring_material
		var trim := TetCornerArt.new()
		trim.gameplay = gameplay
		add_child(trim)
		var petals := TetPetals.new()
		petals.gameplay = gameplay
		add_child(petals)
	_sky_tex = Assets.theme_texture("layer-sky")
	_castle_tex = Assets.theme_texture("layer-castle")
	_ferris_tex = Assets.theme_texture("layer-ferris")
	_clouds_back = Assets.theme_texture("layer-clouds-back")
	_clouds_mid = Assets.theme_texture("layer-clouds-mid")
	_clouds_front = Assets.theme_texture("layer-clouds-front")
	_puff_left = Assets.theme_texture("puff-left")
	_puff_right = Assets.theme_texture("puff-right")
	_cloud_float_1 = Assets.theme_texture("cloud-float-1")
	_cloud_float_2 = Assets.theme_texture("cloud-float-2")
	_balloon_tex = Assets.theme_texture("khinh-khi-cau")


func set_round(idx: int) -> void:
	_round_index = clampi(idx, 0, ROUND_TINTS.size() - 1)


func set_warning(altitude: float) -> void:
	_warning_alpha = clampf((altitude - 0.78) / 0.22, 0.0, 1.0)


func burst_confetti(origin: Vector2, count := 36) -> void:
	var colors := [Color("#FF2F7D"), Color("#FBB315"), Color("#8CC63F"), Color("#0058A4"), Color("#3BB5FB")]
	if Session.is_tet:
		colors = [Color("#CA2D49"), Color("#F6AB2D"), Color("#F88B9F"), Color("#FFE388"), Color("#81A96E")]
	for i in count:
		var ang := randf() * TAU
		var spd := randf_range(160.0, 440.0)
		_confetti.append({
			"pos": origin,
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 140.0),
			"col": colors[i % colors.size()],
			"size": randf_range(6.0, 12.0),
			"life": randf_range(0.8, 1.5),
			"age": 0.0,
		})


func _process(delta: float) -> void:
	_t += delta
	var keep: Array[Dictionary] = []
	for c in _confetti:
		c["age"] = float(c["age"]) + delta
		if float(c["age"]) < float(c["life"]):
			c["vel"] = (c["vel"] as Vector2) + Vector2(0, 420.0 * delta)
			c["pos"] = (c["pos"] as Vector2) + (c["vel"] as Vector2) * delta
			keep.append(c)
	_confetti = keep
	queue_redraw()


func _draw() -> void:
	var vp := get_viewport_rect().size
	var vw := maxf(vp.x, 360.0)
	var vh := maxf(vp.y, 360.0)
	var portrait := vh > vw
	var tint: Color = ROUND_TINTS[_round_index]
	var cloud_tint := tint

	# Layer 0: Nền trời mượt (co giãn mọi tỉ lệ Desktop 16:9 & Mobile 9:16)
	if _spring_sky:
		draw_texture_rect(_spring_sky, Rect2(0, 0, vw, vh), false)
		tint = Color.WHITE
		cloud_tint = Color.CYAN
		var radius := minf(vw, vh) * 0.27
		var sun_center := Vector2(vw * (0.86 if portrait else 0.735), vh * 0.13)
		draw_texture_rect(_sun_glow, Rect2(sun_center - Vector2.ONE * radius,
			Vector2.ONE * radius * 2.0), false)
	elif _sky_tex:
		draw_texture_rect(_sky_tex, Rect2(0, 0, vw, vh), false, tint)
	else:
		draw_rect(Rect2(0, 0, vw, vh), Color("#3BB5FB") * tint)

	if _round_index == 2 and not _spring_sky:
		draw_rect(Rect2(0, 0, vw, vh), Color(1.0, 0.68, 0.35, 0.14))

	# Layer 1: Mây minh họa thật trôi nhẹ nhàng ở tầng cao
	var float_configs := [
		[_cloud_float_1, 0.11, 0.14, 0.85, 8.0, 0.82],
		[_cloud_float_2, 0.48, 0.22, 0.72, 6.0, 0.72],
		[_cloud_float_1, 0.82, 0.16, 0.90, 9.5, 0.84],
	]
	for i in float_configs.size():
		var cfg: Array = float_configs[i]
		var ctex: Texture2D = cfg[0]
		if ctex:
			var sc: float = float(cfg[3]) * (0.85 if portrait else 1.0)
			var cw := ctex.get_width() * ART_SCALE * sc
			var ch := ctex.get_height() * ART_SCALE * sc
			var cx := fmod(vw * float(cfg[1]) + _t * float(cfg[4]), vw + cw + 100.0) - cw - 30.0
			var cy := vh * float(cfg[2]) + sin(_t * 0.65 + i * 1.7) * 5.0
			draw_texture_rect(ctex, Rect2(cx, cy, cw, ch), false, Color(cloud_tint, float(cfg[5])))

	if _balloon_tex and not _spring_sky:
		var bx := fmod(vw * 0.18 + _t * 6.5, vw + 180.0) - 90.0
		var by := vh * 0.26 + sin(_t * 1.1) * 12.0
		draw_texture_rect(_balloon_tex, Rect2(bx, by, 58, 80), false, Color(1, 1, 1, 0.82))

	if _puff_left:
		var lx := -8.0 + sin(_t * 0.45) * 12.0
		draw_texture_rect(_puff_left, Rect2(lx, vh * 0.38 + cos(_t * 0.6) * 5.0, _puff_left.get_width() * ART_SCALE, _puff_left.get_height() * ART_SCALE), false, cloud_tint)
	if _puff_right:
		var rx := vw - _puff_right.get_width() * ART_SCALE + 8.0 - sin(_t * 0.42) * 12.0
		draw_texture_rect(_puff_right, Rect2(rx, vh * 0.33 + sin(_t * 0.55) * 5.0, _puff_right.get_width() * ART_SCALE, _puff_right.get_height() * ART_SCALE), false, cloud_tint)

	# Layer 2: Dải mây xa trôi chậm sang trái
	var back_tint := Color(0, 1, 0.60) if _spring_sky else tint
	_draw_scrolling_strip(_clouds_back, vh - 254.0 + sin(_t * 0.55) * 4.0, -_t * 12.0, vw, back_tint)

	# Layer 3: Đảo Lâu Đài (trái) & Đảo Vòng Quay + Cầu Trượt (phải)
	var isl_s := 0.72 if portrait else 0.92
	if _castle_tex:
		var cw := _castle_tex.get_width() * ART_SCALE * isl_s
		var ch := _castle_tex.get_height() * ART_SCALE * isl_s
		var cy := vh - ch - (36.0 if portrait else 26.0) + sin(_t * 0.85) * 4.5
		draw_texture_rect(_castle_tex, Rect2(0.0, cy, cw, ch), false, tint)
	if _ferris_tex:
		var fw := _ferris_tex.get_width() * ART_SCALE * isl_s
		var fh := _ferris_tex.get_height() * ART_SCALE * isl_s
		var fy := vh - fh - (36.0 if portrait else 26.0) + sin(_t * 0.85 + 1.4) * 4.5
		draw_texture_rect(_ferris_tex, Rect2(vw - fw, fy, fw, fh), false, tint)

	# Layer 4: Dải mây giữa trôi ngược chiều sang phải
	var mid_tint := Color(0, 1, 0.81) if _spring_sky else tint
	_draw_scrolling_strip(_clouds_mid, vh - 188.0 + cos(_t * 0.65) * 5.0, _t * 18.0, vw, mid_tint)

	# Layer 5: Dải mây tiền cảnh sát đáy trôi mượt sang trái
	_draw_scrolling_strip(_clouds_front, vh - 134.0 + sin(_t * 0.8 + 0.8) * 4.0, -_t * 26.0, vw, cloud_tint)

	# Dải mây cảnh báo mềm trên đỉnh khi mascot bay sát nóc
	if _warning_alpha > 0.01:
		var pulse := 0.55 + 0.45 * sin(_t * 7.0)
		var wy := 182.0 if portrait else 110.0
		draw_rect(Rect2(0, wy, vw, 28), Color(1.0, 0.35, 0.55, 0.28 * _warning_alpha * pulse))

	# Pháo giấy chúc mừng
	for c in _confetti:
		var a := 1.0 - float(c["age"]) / float(c["life"])
		var col: Color = c["col"]
		col.a = a
		draw_circle(c["pos"], float(c["size"]) * 0.55, col)


func _draw_scrolling_strip(tex: Texture2D, y_pos: float, offset_x: float, vw: float, tint: Color) -> void:
	if tex == null:
		return
	var tw := tex.get_width() * ART_SCALE
	var th := tex.get_height() * ART_SCALE
	var ox := fposmod(offset_x, tw)
	var start_x := ox - tw
	while start_x < vw:
		draw_texture_rect(tex, Rect2(start_x, y_pos, tw, th), false, tint)
		start_x += tw


func _draw_soft_puff(center: Vector2, r: float, col: Color) -> void:
	draw_circle(center, r, col)
	draw_circle(center + Vector2(-r * 0.72, r * 0.2), r * 0.72, col)
	draw_circle(center + Vector2(r * 0.75, r * 0.22), r * 0.68, col)
