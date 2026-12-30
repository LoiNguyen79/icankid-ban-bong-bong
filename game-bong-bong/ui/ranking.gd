extends Control
## Màn hình Bảng xếp hạng đồng bộ 100% phong cách Web Sảnh Vườn Trên Mây ICANKid:
## Khung xanh đậm #003F7D viền trắng dày, sân khấu bục vinh quang 3 bậc có mascot cử động + mây trôi,
## danh sách thẻ bo tròn xanh nhạt #F3FAFF, thẻ của bé nổi bật xanh lá #8CC63F, nút đóng tròn hồng #ED2490.

const COL_NAVY_BG := Color("#003F7D")
const COL_GOLD := Color("#FDB515")
const COL_BLUE := Color("#0057A5")
const COL_PINK := Color("#ED2490")
const COL_GREEN := Color("#8CC63F")
const COL_GREEN_LIP := Color("#66992A")
const COL_GREEN_DARK := Color("#17330A")
const COL_GREEN_SCORE := Color("#4F8519")
const COL_ROW_BG := Color("#F3FAFF")
const COL_ROW_LIP := Color("#C3E0F6")
const COL_SCORE_BG := Color("#C9E4F8")
const COL_SCORE_TOP := Color("#A5CDEB")

var _card: PanelContainer
var _layout_root: BoxContainer
var _stage_host: Control
var _divider: ColorRect
var _list_wrap: MarginContainer
var _close_btn: Button
var _rows: Array = []


## Sân khấu bục vinh quang Top 3 (bầu trời gradient + mây trôi + bục 3 bậc + 3 mascot cử động + mây phủ chân bục).
class PodiumStage extends Control:
	var top_rows: Array = []
	var _podium_tex: Texture2D
	var _cloud_back: Texture2D
	var _cloud_front: Texture2D
	var _mascots: Array[Control] = []
	var _font_extra: Font
	var _t := 0.0

	func setup(rows: Array) -> void:
		top_rows = rows
		clip_contents = true
		_podium_tex = Assets.theme_texture("podium")
		_cloud_back = Assets.theme_texture("layer-clouds-back")
		_cloud_front = Assets.theme_texture("layer-clouds-front")
		_font_extra = UiKit.font_extra()

		# 3 mascot đứng trên bục (Top 1 giữa, Top 2 trái, Top 3 phải). Nếu chưa đủ 3 bé thì 3 bạn mascot đứng cổ vũ.
		var defaults := ["fox", "monkey", "hippo"]
		for i in 3:
			var who: String = str(rows[i].get("mascot", defaults[i])) if i < rows.size() else defaults[i]
			var m := Mascot.create("%s_happy" % who, 118)
			m.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(m)
			_mascots.append(m)

	func _process(delta: float) -> void:
		_t += delta
		_layout_mascots()
		queue_redraw()

	func _podium_metrics() -> Dictionary:
		# Bục gốc 1440x510 (tỉ lệ ~2.82), đặt căn giữa đáy sân khấu
		var pad_x := 22.0
		var max_w := maxf(240.0, size.x - pad_x * 2.0)
		var max_h := maxf(110.0, size.y * 0.48)
		var aspect := 1440.0 / 510.0
		var pw := minf(max_w, max_h * aspect)
		var ph := pw / aspect
		var px := (size.x - pw) * 0.5
		var py := size.y - ph - 8.0
		return {"rect": Rect2(px, py, pw, ph), "scale": pw / 480.0}

	func _layout_mascots() -> void:
		var m := _podium_metrics()
		var r: Rect2 = m["rect"]
		var sc: float = m["scale"]
		# Vị trí mặt 3 bậc trong hệ tọa độ 480x170 của bục:
		# Bậc 1 (giữa, cao nhất), Bậc 2 (trái, trung bình), Bậc 3 (phải, thấp nhất)
		var slots := [
			{"x": 0.50, "y": 0.03, "h": 116.0},
			{"x": 0.17, "y": 0.30, "h": 106.0},
			{"x": 0.83, "y": 0.50, "h": 104.0},
		]
		for i in mini(_mascots.size(), 3):
			var sp := _mascots[i]
			var sl: Dictionary = slots[i]
			var mh: float = clampf(float(sl["h"]) * sc, 64.0, 132.0)
			sp.custom_minimum_size = Vector2(mh, mh)
			sp.size = Vector2(mh, mh)
			var cx := r.position.x + r.size.x * float(sl["x"])
			var foot_y := r.position.y + r.size.y * float(sl["y"]) + 10.0 * sc
			var bob := sin(_t * 2.4 + i * 1.4) * 3.5
			sp.position = Vector2(cx - mh * 0.5, foot_y - mh + bob)

	func _draw() -> void:
		if size.x < 10.0 or size.y < 10.0:
			return
		# 1. Nền bầu trời gradient (#36B2FB -> #A8DEFE) giống .san-khau
		var steps := 16
		var sh := size.y / float(steps)
		for i in steps:
			var t := float(i) / float(steps - 1)
			var col := Color("#36B2FB").lerp(Color("#A8DEFE"), t)
			draw_rect(Rect2(0, i * sh, size.x, sh + 1.5), col)

		# 2. Mây trôi nhẹ phía sau bục
		if _cloud_back:
			var drift1 := sin(_t * 0.65) * 14.0
			var ch := size.y * 0.42
			var cw := size.x * 1.16
			draw_texture_rect(_cloud_back, Rect2(-size.x * 0.08 + drift1, size.y * 0.44, cw, ch), false, Color(1, 1, 1, 0.72))

		# 3. Tiêu đề "Bảng xếp hạng" chữ trắng viền xanh đậm #0057A5
		var title := "Bảng xếp hạng"
		var fsize := clampi(int(size.x * 0.082), 28, 40)
		var tw := _font_extra.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x
		var tx := (size.x - tw) * 0.5
		var ty := 48.0
		_draw_outlined_text(title, Vector2(tx, ty), fsize, Color.WHITE, Color("#0057A5"), 6)

		var sub := "Lớp 1–2 · Mức 1" if Session.level == 1 else "Lớp 3–5 · Mức 2"
		var sf := 17
		var sw := _font_extra.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, sf).x
		var pill_r := Rect2((size.x - sw - 28.0) * 0.5, ty + 10.0, sw + 28.0, 28.0)
		var psb := StyleBoxFlat.new()
		psb.bg_color = Color(1, 1, 1, 0.88)
		psb.set_corner_radius_all(14)
		draw_style_box(psb, pill_r)
		draw_string(_font_extra, Vector2(pill_r.position.x + 14.0, pill_r.position.y + 20.0), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, sf, Color("#0057A5"))

		# 4. Bục vinh quang 3 bậc (podium.png từ bac.webp của web-sanh)
		var m := _podium_metrics()
		var r: Rect2 = m["rect"]
		var sc: float = m["scale"]
		if _podium_tex:
			draw_texture_rect(_podium_tex, r, false)

		# 5. Số thứ hạng vàng #FDB515 + Tên ngắn xanh đậm #0057A5 trên mặt 3 bậc
		var face_slots := [
			{"x": 0.50, "y": 0.44, "num_s": 54, "name_y": 0.62},
			{"x": 0.17, "y": 0.62, "num_s": 42, "name_y": 0.78},
			{"x": 0.83, "y": 0.76, "num_s": 34, "name_y": 0.90},
		]
		for i in 3:
			var fs: Dictionary = face_slots[i]
			var cx := r.position.x + r.size.x * float(fs["x"])
			var ny := r.position.y + r.size.y * float(fs["y"])
			var num_sz := clampi(int(float(fs["num_s"]) * sc), 24, 62)
			var n_str := str(i + 1)
			var nw := _font_extra.get_string_size(n_str, HORIZONTAL_ALIGNMENT_LEFT, -1, num_sz).x
			draw_string(_font_extra, Vector2(cx - nw * 0.5, ny), n_str, HORIZONTAL_ALIGNMENT_LEFT, -1, num_sz, Color("#FDB515"))

			var label_name := "—"
			if i < top_rows.size():
				var full := str(top_rows[i].get("nick", "Bé")).strip_edges()
				var parts := full.split(" ", false)
				label_name = (" ".join(parts.slice(maxi(0, parts.size() - 2)))) if parts.size() > 2 else full
				if label_name.length() > 11:
					label_name = label_name.substr(0, 10) + "…"
			var name_sz := clampi(int(20.0 * sc), 14, 22)
			var name_w := _font_extra.get_string_size(label_name, HORIZONTAL_ALIGNMENT_LEFT, -1, name_sz).x
			var name_y := r.position.y + r.size.y * float(fs["name_y"])
			draw_string(_font_extra, Vector2(cx - name_w * 0.5, name_y), label_name, HORIZONTAL_ALIGNMENT_LEFT, -1, name_sz, Color("#0057A5"))

		# 6. Mây trắng bồng bềnh phủ nhẹ chân bục
		if _cloud_front:
			var drift2 := sin(_t * 0.9 + 1.2) * 8.0
			var fh := 42.0
			draw_texture_rect(_cloud_front, Rect2(-24.0 + drift2, size.y - fh + 14.0, size.x + 48.0, fh), false, Color(1, 1, 1, 0.92))

	func _draw_outlined_text(txt: String, pos: Vector2, fsize: int, fill: Color, outline: Color, thick: int) -> void:
		for ang_i in 12:
			var ang := float(ang_i) * TAU / 12.0
			var off := Vector2(cos(ang), sin(ang)) * float(thick)
			draw_string(_font_extra, pos + off, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, outline)
		draw_string(_font_extra, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, fill)


## Nút đóng tròn màu hồng #ED2490 viền trắng dày giống nút .dong trên web-sanh.
class PinkCloseButton extends Button:
	func _init() -> void:
		flat = true
		custom_minimum_size = Vector2(48, 48)
		size = Vector2(48, 48)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		pressed.connect(func() -> void: Assets.sfx("tap"))

	func _draw() -> void:
		var down := 3.0 if is_pressed() else 0.0
		var c := Vector2(size.x * 0.5, size.y * 0.5 + down)
		var rad := minf(size.x, size.y) * 0.5 - 2.0
		draw_circle(Vector2(size.x * 0.5, size.y * 0.5 + 4.0), rad, Color(0, 0.34, 0.65, 0.28), true, -1.0, true)
		draw_circle(c, rad, Color.WHITE, true, -1.0, true)
		var bg := Color("#ED2490").lightened(0.06) if is_hovered() else Color("#ED2490")
		draw_circle(c, rad - 4.0, bg, true, -1.0, true)
		var d := rad * 0.36
		draw_line(c + Vector2(-d, -d), c + Vector2(d, d), Color.WHITE, 4.2, true)
		draw_line(c + Vector2(d, -d), c + Vector2(-d, d), Color.WHITE, 4.2, true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Router.go("home")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).pressed and (event as InputEventKey).keycode == KEY_ESCAPE:
		Router.go("home")


func _ready() -> void:
	get_viewport().snap_2d_transforms_to_pixel = true  # chữ bám lưới điểm ảnh cho nét
	set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(SkyBg.new())

	# Lớp phủ xanh đậm trong suốt giống .phu (#00346bb0)
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.41, 0.10, 0.16, 0.42) if Session.is_tet else Color(0.0, 0.20, 0.42, 0.68)
	add_child(dim)

	_rows = Leaderboard.top(Session.pack_id, Session.level, 10)
	_build_modal()
	_apply_responsive_layout()
	Session.layout_changed.connect(func(_p: bool, _s: Vector2) -> void: _apply_responsive_layout())


func _build_modal() -> void:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	# Khung .hop-hang: nền xanh đậm #003F7D, viền trắng dày 5px, bo tròn 32px
	_card = PanelContainer.new()
	_card.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var sb := StyleBoxFlat.new()
	sb.bg_color = UiKit.TET_RED_DARK if Session.is_tet else COL_NAVY_BG
	sb.set_corner_radius_all(32)
	sb.border_color = UiKit.TET_GOLD if Session.is_tet else Color.WHITE
	sb.set_border_width_all(5)
	sb.shadow_color = Color(0, 0.14, 0.30, 0.42)
	sb.shadow_size = 24
	sb.shadow_offset = Vector2(0, 10)
	sb.content_margin_left = 5
	sb.content_margin_right = 5
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	_card.add_theme_stylebox_override("panel", sb)
	center.add_child(_card)

	var inner := Control.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_card.add_child(inner)

	_layout_root = BoxContainer.new()
	_layout_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layout_root.add_theme_constant_override("separation", 0)
	inner.add_child(_layout_root)

	# 1. Sân khấu bục Top 3 (.san-khau)
	_stage_host = PodiumStage.new()
	(_stage_host as PodiumStage).setup(_rows)
	_layout_root.add_child(_stage_host)
	UiKit.add_tet_ornament(_stage_host, UiKit.TET_MAI, Vector2.ZERO, Vector2(49, 30), 94)
	UiKit.add_tet_ornament(_stage_host, UiKit.TET_DAO, Vector2.RIGHT, Vector2(-49, 30), 94, true)

	# 2. Đường viền vàng #FDB515 ngăn cách sân khấu & danh sách
	_divider = ColorRect.new()
	_divider.color = COL_GOLD
	_layout_root.add_child(_divider)

	# 3. Danh sách xếp hạng (.ds) trên nền xanh đậm #003F7D
	_list_wrap = MarginContainer.new()
	_list_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list_wrap.add_theme_constant_override("margin_left", 14)
	_list_wrap.add_theme_constant_override("margin_right", 14)
	_list_wrap.add_theme_constant_override("margin_top", 14)
	_list_wrap.add_theme_constant_override("margin_bottom", 14)
	_layout_root.add_child(_list_wrap)

	var list_col := VBoxContainer.new()
	list_col.add_theme_constant_override("separation", 10)
	_list_wrap.add_child(list_col)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list_col.add_child(scroll)

	var ul := VBoxContainer.new()
	ul.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ul.add_theme_constant_override("separation", 10)
	scroll.add_child(ul)

	if _rows.is_empty():
		var empty_card := PanelContainer.new()
		empty_card.add_theme_stylebox_override("panel", _row_style(false))
		var ev := VBoxContainer.new()
		ev.alignment = BoxContainer.ALIGNMENT_CENTER
		ev.add_theme_constant_override("separation", 10)
		var em_title := UiKit.make_label("Chưa có lượt chơi nào ở bài này!", 22, COL_BLUE, true)
		em_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		em_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var em_sub := UiKit.make_label("Bé hãy chơi một lượt để ghi tên lên bục vinh quang nhé!", 18, Color("#33608C"), false)
		em_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		em_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ev.add_child(em_title)
		ev.add_child(em_sub)
		empty_card.add_child(ev)
		ul.add_child(empty_card)

		var play_now := UiKit.make_button("Chơi ngay để ghi điểm!", UiKit.GREEN, Color.WHITE, 21, 24, 5)
		play_now.custom_minimum_size = Vector2(0, 52)
		play_now.pressed.connect(func() -> void: Router.go("run"))
		ul.add_child(play_now)
	else:
		for i in _rows.size():
			ul.add_child(_make_rank_row(i, _rows[i]))

	# Nút đóng tròn hồng (.dong) góc trên phải của khung bảng xếp hạng
	_close_btn = PinkCloseButton.new()
	_close_btn.anchor_left = 1.0
	_close_btn.anchor_right = 1.0
	_close_btn.offset_left = -58.0
	_close_btn.offset_right = -10.0
	_close_btn.offset_top = 10.0
	_close_btn.offset_bottom = 58.0
	_close_btn.pressed.connect(func() -> void: Router.go("home"))
	inner.add_child(_close_btn)


func _row_style(is_me: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = COL_GREEN if is_me else COL_ROW_BG
	sb.set_corner_radius_all(20)
	sb.border_color = COL_GREEN_LIP if is_me else COL_ROW_LIP
	sb.border_width_bottom = 5
	sb.content_margin_left = 10
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 11
	return sb


func _make_rank_row(idx: int, r: Dictionary) -> PanelContainer:
	var is_me := str(r.get("id", "")) == Session.profile_id
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _row_style(is_me))

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	card.add_child(hb)

	# 1. Cột thứ hạng (.hang / .h1 .h2 .h3)
	var rank_wrap := CenterContainer.new()
	rank_wrap.custom_minimum_size = Vector2(46, 46)
	if idx < 3:
		var badge := PanelContainer.new()
		badge.custom_minimum_size = Vector2(42, 42)
		var fill_cols := [Color("#FDB515"), Color("#1B8BE0"), Color("#ED2490")]
		var border_cols := [Color("#FFDC7A"), Color("#8FD0FF"), Color("#FFA6D3")]
		var stroke_cols := [Color("#9A5B00"), Color("#0057A5"), Color("#A3125F")]
		var bsb := StyleBoxFlat.new()
		bsb.bg_color = fill_cols[idx]
		bsb.set_corner_radius_all(21)
		bsb.border_color = border_cols[idx]
		bsb.set_border_width_all(4)
		badge.add_theme_stylebox_override("panel", bsb)
		var n_lbl := UiKit.make_label(str(idx + 1), 22, Color.WHITE, true, 5, stroke_cols[idx])
		n_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_child(n_lbl)
		rank_wrap.add_child(badge)
	else:
		var stroke := Color("#2F5C0C") if is_me else COL_BLUE
		var n_lbl := UiKit.make_label(str(idx + 1), 25, Color.WHITE, true, 6, stroke)
		n_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rank_wrap.add_child(n_lbl)
	hb.add_child(rank_wrap)

	# 2. Avatar mascot khung vuông bo góc viền xanh nhạt (#8CCBF8 / #E4F7CB)
	var av_box := PanelContainer.new()
	av_box.custom_minimum_size = Vector2(56, 56)
	var av_sb := StyleBoxFlat.new()
	av_sb.bg_color = Color("#E4F7CB") if is_me else Color("#DFF1FE")
	av_sb.set_corner_radius_all(15)
	av_sb.border_color = Color("#E4F7CB") if is_me else Color("#8CCBF8")
	av_sb.set_border_width_all(4)
	av_sb.content_margin_left = 4
	av_sb.content_margin_right = 4
	av_sb.content_margin_top = 4
	av_sb.content_margin_bottom = 4
	av_box.add_theme_stylebox_override("panel", av_sb)
	var av := TextureRect.new()
	av.texture = Assets.icon("avatar-%s" % str(r.get("mascot", "fox")))
	av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	av_box.add_child(av)
	hb.add_child(av_box)

	# 3. Tên bé + Sao / Mức (.ai)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 2)
	var name_txt := str(r.get("nick", "Bé")) + (" (Con)" if is_me else "")
	var nm := UiKit.make_label(name_txt, 22, COL_GREEN_DARK if is_me else COL_BLUE, true)
	nm.clip_text = true
	info.add_child(nm)

	var sub_row := HBoxContainer.new()
	sub_row.add_theme_constant_override("separation", 4)
	var lvl_txt := "Lớp 1–2" if Session.level == 1 else "Lớp 3–5"
	sub_row.add_child(UiKit.make_label(lvl_txt, 15, COL_GREEN_DARK if is_me else Color("#33608C"), false))
	var stars := int(r.get("stars", 0))
	for s_i in stars:
		sub_row.add_child(UiKit.make_icon_tex("star", 16))
	info.add_child(sub_row)
	hb.add_child(info)

	# 4. Hộp điểm số (.diem) có nhãn "Điểm" + ô nền xanh chìm chữ trắng viền đậm
	var diem := VBoxContainer.new()
	diem.alignment = BoxContainer.ALIGNMENT_CENTER
	diem.add_theme_constant_override("separation", 2)
	var d_cap := UiKit.make_label("Điểm", 14, COL_GREEN_DARK if is_me else Color("#33608C"), false)
	d_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	diem.add_child(d_cap)

	var d_pill := PanelContainer.new()
	d_pill.custom_minimum_size = Vector2(96, 36)
	var dsb := StyleBoxFlat.new()
	dsb.bg_color = COL_GREEN_SCORE if is_me else COL_SCORE_BG
	dsb.set_corner_radius_all(12)
	dsb.border_color = Color("#3F6D12") if is_me else COL_SCORE_TOP
	dsb.border_width_top = 3
	dsb.content_margin_left = 10
	dsb.content_margin_right = 10
	dsb.content_margin_top = 2
	dsb.content_margin_bottom = 2
	d_pill.add_theme_stylebox_override("panel", dsb)
	var d_val := UiKit.make_label(_fmt_score(int(r.get("score", 0))), 22, Color.WHITE, true, 5, Color("#2F5C0C") if is_me else COL_BLUE)
	d_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d_val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	d_pill.add_child(d_val)
	diem.add_child(d_pill)
	hb.add_child(diem)

	return card


func _fmt_score(n: int) -> String:
	var s := str(n)
	var out := ""
	var cnt := 0
	for i in range(s.length() - 1, -1, -1):
		if cnt > 0 and cnt % 3 == 0:
			out = "." + out
		out = s[i] + out
		cnt += 1
	return out


func _apply_responsive_layout() -> void:
	var vp := get_viewport_rect().size
	var portrait := vp.y > vp.x
	if portrait:
		_card.custom_minimum_size = Vector2(minf(vp.x - 32.0, 680.0), minf(vp.y - 44.0, 1180.0))
		_layout_root.vertical = true
		_stage_host.custom_minimum_size = Vector2(0, 410.0)
		_stage_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_stage_host.size_flags_vertical = Control.SIZE_FILL
		_divider.custom_minimum_size = Vector2(0, 5.0)
		_list_wrap.add_theme_constant_override("margin_right", 12)
	else:
		_card.custom_minimum_size = Vector2(minf(vp.x - 96.0, 1060.0), minf(vp.y - 68.0, 632.0))
		_layout_root.vertical = false
		_stage_host.custom_minimum_size = Vector2(465.0, 0)
		_stage_host.size_flags_horizontal = Control.SIZE_FILL
		_stage_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_divider.custom_minimum_size = Vector2(5.0, 0)
		# Chừa khoảng phải cho nút đóng tròn hồng trên Desktop không che hộp điểm
		_list_wrap.add_theme_constant_override("margin_right", 62)
