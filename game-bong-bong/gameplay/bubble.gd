class_name BubbleItem
extends Node2D
## Quả bong bóng 3D căng bóng (dùng ảnh balloon-*.png sắc nét giống mẫu K/T/B/M) chứa Hình / Từ / Chữ cái.

const BALLOON_NAMES := ["balloon-pink", "balloon-yellow", "balloon-green", "balloon-blue"]
const PALETTE := [
	Color("#FF3A94"),
	Color("#FFBC0A"),
	Color("#84D222"),
	Color("#0E80E8"),
]

enum ContentMode { IMAGE, WORD, LETTER, LEARN }

var bubble_index := 0
var choice_value := ""
var display_text := ""
var sub_text := ""
var is_correct := false
var content_mode: ContentMode = ContentMode.WORD
var texture: Texture2D = null
var radius := 78.0
var base_color := Color("#FFBC0A")
var hovered := false
var hinted := false
var popped := false
var big_picture := false  # hình soạn sẵn nhiều chi tiết: phóng gần kín quả bóng
var float_phase := 0.0

var _balloon_tex: Texture2D
var _font_extra: Font
var _t := 0.0
var _wobble := 0.0
var _pop_t := 0.0
var _pop_particles: Array[Dictionary] = []


func _ready() -> void:
	_font_extra = load("res://ui/fonts/Baloo2-ExtraBold.ttf") as Font
	if _font_extra == null:
		_font_extra = ThemeDB.fallback_font


func configure(idx: int, mode: ContentMode, value: String, label: String, tex: Texture2D, correct: bool, color_idx: int, sub := "") -> void:
	bubble_index = idx
	content_mode = mode
	choice_value = value
	display_text = label
	sub_text = sub
	texture = tex
	is_correct = correct
	var ci := posmod(color_idx, BALLOON_NAMES.size())
	base_color = PALETTE[ci]
	_balloon_tex = Assets.theme_texture(BALLOON_NAMES[ci])
	popped = false
	hinted = false
	_wobble = 0.0
	_pop_t = 0.0
	_pop_particles.clear()
	radius = 84.0 if mode == ContentMode.LEARN else 78.0
	queue_redraw()


func set_balloon_color_index(color_idx: int) -> void:
	var ci := posmod(color_idx, BALLOON_NAMES.size())
	base_color = PALETTE[ci]
	_balloon_tex = Assets.theme_texture(BALLOON_NAMES[ci])
	queue_redraw()


func contains_point(global_pt: Vector2) -> bool:
	if popped:
		return false
	return global_pt.distance_to(global_position) <= radius + 12.0


func knot_global_pos() -> Vector2:
	return global_position + Vector2(0, radius * 1.16)


func trigger_boing() -> void:
	_wobble = 1.0


func trigger_pop() -> void:
	if popped:
		return
	popped = true
	_pop_t = 0.001
	_pop_particles.clear()
	for i in 16:
		var ang := (TAU / 16.0) * i + randf_range(-0.16, 0.16)
		var spd := randf_range(130.0, 310.0)
		_pop_particles.append({
			"pos": Vector2.ZERO,
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd),
			"r": randf_range(6.0, 15.0),
			"col": base_color.lerp(Color.WHITE, randf_range(0.15, 0.7)),
		})
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	if _wobble > 0.0:
		_wobble = maxf(0.0, _wobble - delta * 2.8)
	if popped and _pop_t > 0.0:
		_pop_t += delta
		for p in _pop_particles:
			p["pos"] = (p["pos"] as Vector2) + (p["vel"] as Vector2) * delta
			p["vel"] = (p["vel"] as Vector2) * (1.0 - 2.3 * delta)
	queue_redraw()


func _draw() -> void:
	if popped:
		if _pop_t < 0.45:
			var prog := _pop_t / 0.45
			var ring_col := base_color.lerp(Color.WHITE, 0.45)
			ring_col.a = 1.0 - prog
			draw_arc(Vector2.ZERO, radius * (0.9 + prog * 0.78), 0, TAU, 36, ring_col, 7.0 * (1.0 - prog), true)
			for p in _pop_particles:
				var col: Color = p["col"]
				col.a = 1.0 - prog
				draw_circle(p["pos"], float(p["r"]) * (1.0 - prog * 0.4), col)
		return

	var sx := 1.0 + sin(_wobble * 18.0) * 0.14 * _wobble + sin(_t * 2.4 + float_phase) * 0.022
	var sy := 1.0 - sin(_wobble * 18.0) * 0.14 * _wobble - sin(_t * 2.4 + float_phase) * 0.022
	if hovered:
		sx *= 1.06
		sy *= 1.06
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(sx, sy))

	# 1. Hào quang & vòng ngắm phát sáng giống hệt quả chữ K trong ảnh mẫu khi khóa mục tiêu / gợi ý
	if hinted or hovered:
		var glow_r := radius + 12.0
		var pulse := 0.7 + 0.3 * sin(_t * 8.0)
		draw_circle(Vector2.ZERO, glow_r + 14.0, Color(1.0, 0.94, 0.45, 0.28 * pulse), true, -1.0, true)
		draw_arc(Vector2.ZERO, glow_r, 0, TAU, 48, Color(1.0, 0.96, 0.72, 0.96), 6.0, true)
		for d_vec in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			draw_line(d_vec * (glow_r - 12.0), d_vec * (glow_r + 14.0), Color(1, 0.98, 0.85, 0.98), 6.0, true)

	# 2. Vẽ thân bóng 3D căng bóng (tỉ lệ 512x580 với tâm quả bóng tại y = 0.455*H)
	if _balloon_tex:
		var bw := radius * 2.38
		var bh := bw * (580.0 / 512.0)
		draw_texture_rect(_balloon_tex, Rect2(-bw * 0.5, -bh * 0.455, bw, bh), false)
	else:
		draw_circle(Vector2.ZERO, radius, base_color, true, -1.0, true)

	# 3. Nội dung bên trong bong bóng
	match content_mode:
		ContentMode.IMAGE:
			_draw_image_content()
		ContentMode.WORD:
			_draw_word_content()
		ContentMode.LETTER:
			_draw_letter_content()
		ContentMode.LEARN:
			_draw_learn_content()

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_image_content() -> void:
	draw_circle(Vector2.ZERO, radius * (0.88 if big_picture else 0.66), Color(1, 1, 1, 0.95), true, -1.0, true)
	if texture:
		var side := radius * (1.36 if big_picture else 1.1)
		draw_texture_rect(texture, Rect2(-side * 0.5, -side * 0.5, side, side), false)
	else:
		_draw_centered_text(display_text, 24, Color("#0E3A6C"), Vector2(0, 8), radius * 1.2)


func _draw_word_content() -> void:
	var pill_w := radius * 1.66
	var cut := display_text.rfind(" ") if display_text.length() >= 10 else -1
	if cut > 0:
		# Cụm dài ("taking photos") xuống hai dòng để chữ vẫn to
		_draw_pill(Rect2(-pill_w * 0.5, -36, pill_w, 72), Color(1, 1, 1, 0.96), Color(0, 0.18, 0.38, 0.14))
		_draw_centered_text(display_text.substr(0, cut), 26, Color("#0E3A6C"), Vector2(0, -3), pill_w - 26.0)
		_draw_centered_text(display_text.substr(cut + 1), 26, Color("#0E3A6C"), Vector2(0, 23), pill_w - 26.0)
		return
	var pill_h := 52.0
	_draw_pill(Rect2(-pill_w * 0.5, -pill_h * 0.5, pill_w, pill_h), Color(1, 1, 1, 0.96), Color(0, 0.18, 0.38, 0.14))
	var fsize := 30 if display_text.length() <= 7 else (24 if display_text.length() <= 11 else 19)
	_draw_centered_text(display_text, fsize, Color("#0E3A6C"), Vector2(0, fsize * 0.34), pill_w - 14.0)


func _draw_letter_content() -> void:
	if display_text.is_empty():
		return
	var fsize := 72
	var pos := Vector2(0, 24)
	# Chữ trắng bo tròn nổi bật sạch sẽ giống hệt K / T / B / M trong ảnh mẫu
	_draw_centered_text(display_text, fsize, base_color.darkened(0.32), pos + Vector2(0, 4), radius * 1.4)
	_draw_centered_text(display_text, fsize, Color.WHITE, pos, radius * 1.4)


func _draw_learn_content() -> void:
	draw_circle(Vector2(0, -10), radius * 0.52, Color(1, 1, 1, 0.95), true, -1.0, true)
	if texture:
		var side := radius * 0.82
		draw_texture_rect(texture, Rect2(-side * 0.5, -10 - side * 0.5, side, side), false)
	var pill_w := radius * 1.66
	_draw_pill(Rect2(-pill_w * 0.5, 22, pill_w, 38), Color(1, 1, 1, 0.96), Color(0, 0.18, 0.38, 0.14))
	var fsize := 21 if display_text.length() <= 10 else 17
	_draw_centered_text(display_text, fsize, Color("#0E3A6C"), Vector2(0, 48), pill_w - 10.0)


func _draw_pill(rect: Rect2, fill: Color, shadow: Color) -> void:
	var r := rect.size.y * 0.5
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.corner_radius_top_left = int(r)
	sb.corner_radius_top_right = int(r)
	sb.corner_radius_bottom_left = int(r)
	sb.corner_radius_bottom_right = int(r)
	sb.shadow_color = shadow
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(0, 2)
	draw_style_box(sb, rect)


func _draw_centered_text(txt: String, size: int, col: Color, baseline_center: Vector2, max_w: float) -> void:
	var measured := _font_extra.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, size)
	var use_size := size
	while measured.x > max_w and use_size > 13:
		use_size -= 2
		measured = _font_extra.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, use_size)
	var x := baseline_center.x - measured.x * 0.5
	draw_string(_font_extra, Vector2(x, baseline_center.y), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, use_size, col)
