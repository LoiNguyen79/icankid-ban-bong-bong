class_name UiKit
## Bộ UI Kit Soft-3D sạch mượt chuẩn theo mẫu nút casual game (Green / Blue / Red / Yellow / Cream + Counter Badge).

const SKY := Color("#3BB5FB")
const NAVY := Color("#0058A4")
const DARK_NAVY := Color("#133D6E")
const GREEN := Color("#54C81E")
const GREEN_DARK := Color("#35960D")
const BLUE := Color("#1696F6")
const BLUE_DARK := Color("#0B6DC2")
const RED := Color("#F24A32")
const RED_DARK := Color("#BA2B18")
const GOLD := Color("#FFBE18")
const AMBER := Color("#FBA616")
const AMBER_DARK := Color("#D67E06")
const PINK := Color("#EC368D")
const PINK_DARK := Color("#B01B63")
const CREAM := Color("#FFF7E4")
const CREAM_DARK := Color("#DFC8A0")
const WHITE := Color("#FFFFFF")
const SOFT_BLUE := Color("#EAF6FF")
const TET_RED := Color("#C52B48")
const TET_RED_DARK := Color("#931D3B")
const TET_PAPER := Color("#FFFAEE")
const TET_GOLD := Color("#FFD07B")
const TET_MAI := preload("res://ui/icons/tet-mai.svg")
const TET_DAO := preload("res://ui/icons/tet-dao.svg")
const TET_LIXI := preload("res://ui/icons/tet-lixi.svg")
const TET_BANH_CHUNG := preload("res://ui/icons/tet-banh-chung.svg")


static func font_bold() -> Font:
	var f := load("res://ui/fonts/Baloo2-Bold.ttf") as Font
	return f if f else ThemeDB.fallback_font


static func font_extra() -> Font:
	var f := load("res://ui/fonts/Baloo2-ExtraBold.ttf") as Font
	return f if f else ThemeDB.fallback_font


static func pill_box(bg: Color, radius := 28, border_col := Color.TRANSPARENT, border_w := 0, bottom_lip := 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	if border_w > 0:
		sb.border_color = border_col
		sb.border_width_left = border_w
		sb.border_width_right = border_w
		sb.border_width_top = border_w
		sb.border_width_bottom = border_w + bottom_lip
	elif bottom_lip > 0:
		sb.border_color = bg.darkened(0.24)
		sb.border_width_bottom = bottom_lip
	sb.shadow_color = Color(0.0, 0.22, 0.44, 0.18)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 5)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8 + bottom_lip * 0.35
	return sb


## Nút Soft-3D chuẩn UI Kit: thân bo tròn mềm, đế 3D dày êm phía dưới, bóng đổ nhẹ, không viền thừa.
class GlossyPillButton extends Button:
	var fill_color := Color("#54C81E")
	var lip_color := Color("#35960D")
	var top_tint := Color(1, 1, 1, 0.18)
	var lip_height := 7.0

	func _init(bg: Color, lip: Color, _border_unused := Color.TRANSPARENT, _sparkles_unused := false) -> void:
		fill_color = bg
		lip_color = lip
		flat = true
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		pressed.connect(func() -> void: Assets.sfx("tap"))

	func _draw() -> void:
		var down := 3.5 if is_pressed() else 0.0
		var face := fill_color.lightened(0.05) if is_hovered() else fill_color
		var h := size.y - lip_height
		var r := h * 0.5

		# 1. Bóng đổ mềm phía dưới
		_draw_capsule(Rect2(2, lip_height + 2, size.x - 4, h), r, Color(0.02, 0.18, 0.36, 0.18))
		# 2. Phần đế 3D đậm phía dưới
		_draw_capsule(Rect2(0, lip_height, size.x, h), r, lip_color)
		# 3. Mặt nút chính phẳng-mịn Soft-3D
		_draw_capsule(Rect2(0, down, size.x, h), r, face)
		# 4. Ánh sáng mềm trên đỉnh mặt nút
		var sheen := Rect2(r * 0.45, down + 3.0, size.x - r * 0.9, h * 0.34)
		if sheen.size.x > 8.0:
			_draw_capsule(sheen, sheen.size.y * 0.5, top_tint)

	func _draw_capsule(rect: Rect2, radius: float, col: Color) -> void:
		var sb := StyleBoxFlat.new()
		sb.bg_color = col
		var ir := int(minf(radius, minf(rect.size.x, rect.size.y) * 0.5))
		sb.corner_radius_top_left = ir
		sb.corner_radius_top_right = ir
		sb.corner_radius_bottom_left = ir
		sb.corner_radius_bottom_right = ir
		draw_style_box(sb, rect)


static func make_button(text: String, bg: Color, text_col := WHITE, font_size := 22, radius := 24, lip := 6) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", font_extra())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", text_col)
	btn.add_theme_color_override("font_pressed_color", text_col)
	btn.add_theme_stylebox_override("normal", pill_box(bg, radius, Color.TRANSPARENT, 0, lip))
	btn.add_theme_stylebox_override("hover", pill_box(bg.lightened(0.06), radius, Color.TRANSPARENT, 0, lip))
	btn.add_theme_stylebox_override("pressed", pill_box(bg.darkened(0.04), radius, Color.TRANSPARENT, 0, maxi(lip - 3, 2)))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.pressed.connect(func() -> void: Assets.sfx("tap"))
	return btn


## Nút tròn Soft-3D chuẩn UI Kit (giữ đúng hình tròn không bị kéo giãn trong HBox/VBox).
static func make_icon_circle_button(icon_name: String, bg: Color = AMBER, size_px := 54, icon_px := 26, icon_tint := Color.WHITE) -> Button:
	var btn := GlossyPillButton.new(bg, bg.darkened(0.24))
	btn.lip_height = 5.0
	btn.custom_minimum_size = Vector2(size_px, size_px + 4)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.offset_bottom = -4
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr := make_icon_tex(icon_name, icon_px)
	if icon_tint != Color.WHITE:
		tr.modulate = icon_tint
	center.add_child(tr)
	btn.add_child(center)
	return btn


## Thẻ đếm chỉ số kiểu UI Kit (icon tròn lớn nổi bên trái + thanh kem bo tròn chứa số bên phải).
static func make_counter_pill(icon_name: String, badge_col: Color, initial_text := "0", min_w := 126.0) -> Dictionary:
	var root := Control.new()
	root.custom_minimum_size = Vector2(min_w, 48)
	root.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var bar := PanelContainer.new()
	bar.position = Vector2(18, 4)
	bar.custom_minimum_size = Vector2(min_w - 18.0, 40)
	var sb := pill_box(CREAM, 20, Color.TRANSPARENT, 0, 4)
	sb.content_margin_left = 30
	sb.content_margin_right = 14
	sb.content_margin_top = 4
	sb.content_margin_bottom = 6
	bar.add_theme_stylebox_override("panel", sb)
	root.add_child(bar)

	var lbl := make_label(initial_text, 22, DARK_NAVY, true)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(lbl)

	var badge := PanelContainer.new()
	badge.position = Vector2(0, 1)
	badge.custom_minimum_size = Vector2(44, 44)
	var bsb := pill_box(badge_col, 22, WHITE, 3, 2)
	bsb.content_margin_left = 0
	bsb.content_margin_right = 0
	bsb.content_margin_top = 0
	bsb.content_margin_bottom = 2
	badge.add_theme_stylebox_override("panel", bsb)
	var ic_center := CenterContainer.new()
	ic_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic_center.add_child(make_icon_tex(icon_name, 22))
	badge.add_child(ic_center)
	root.add_child(badge)

	return {"root": root, "label": lbl}


## Thanh nhấn màu mỏng bo tròn đặt trên đỉnh thẻ Soft-3D (thay mái hiên sọc để không lem viền).
static func make_accent_bar(col: Color, width := 120.0, height := 6.0) -> CenterContainer:
	var wrap := CenterContainer.new()
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bar := Panel.new()
	bar.custom_minimum_size = Vector2(width, height)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	var r := int(height * 0.5)
	sb.corner_radius_top_left = r
	sb.corner_radius_top_right = r
	sb.corner_radius_bottom_left = r
	sb.corner_radius_bottom_right = r
	bar.add_theme_stylebox_override("panel", sb)
	wrap.add_child(bar)
	return wrap


static func make_icon_tex(icon_name: String, size_px := 28) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = Assets.icon(icon_name)
	tr.custom_minimum_size = Vector2(size_px, size_px)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


## Tọa độ theo khung, tránh ảnh hưởng tới khoảng trống của chữ và vùng bấm.
static func add_tet_ornament(host: Control, art: Texture2D, anchor: Vector2, offset: Vector2,
		width: float, flip := false) -> void:
	if not Session.is_tet:
		return
	var ornament := Sprite2D.new()
	ornament.texture = art
	ornament.scale = Vector2.ONE * (width / art.get_width())
	ornament.flip_h = flip
	host.add_child(ornament)
	var update_position := func() -> void:
		ornament.position = host.size * anchor + offset
	update_position.call()
	host.resized.connect(update_position)


static func add_tet_frame_flowers(host: Control) -> void:
	add_tet_ornament(host, TET_MAI, Vector2.ZERO, Vector2(34, 10), 86)
	add_tet_ornament(host, TET_DAO, Vector2.RIGHT, Vector2(-34, 10), 86, true)


static func make_circle_button(label_txt: String, bg: Color = AMBER, text_col: Color = DARK_NAVY, size_px := 54) -> Button:
	var btn := make_button(label_txt, bg, text_col, 22, size_px / 2, 5)
	btn.custom_minimum_size = Vector2(size_px, size_px)
	return btn


static func make_label(text: String, size := 22, col := DARK_NAVY, extra := true, outline := 0, outline_col := WHITE) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_override("font", font_extra() if extra else font_bold())
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", col)
	if outline > 0:
		lbl.add_theme_constant_override("outline_size", outline)
		lbl.add_theme_color_override("font_outline_color", outline_col)
	return lbl


class AwningStrip extends Control:
	var stripe_color := Color("#FBA616")
	var stripes := 10

	func _init(col := Color("#FBA616"), count := 10) -> void:
		stripe_color = col
		stripes = count
		custom_minimum_size = Vector2(0, 20)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var sw := size.x / float(stripes)
		var h := size.y
		for i in stripes:
			var col := stripe_color if (i % 2 == 0) else Color.WHITE
			var rx := i * sw
			draw_rect(Rect2(rx, 0, sw + 0.5, h * 0.62), col)
			draw_circle(Vector2(rx + sw * 0.5, h * 0.62), sw * 0.5, col)
