extends Control
## Màn hình chính Bắn Bong Bóng — bố cục cân đối 1280x720, nền mây nhiều lớp chuyển động,
## 5 mascot treo bóng lơ lửng thật, 4 nút Soft-3D sạch mượt chuẩn UI Kit.

var _mute_btn: Button
var _logo_tab: PanelContainer
var _title_img: TextureRect
var _tet_greeting: PanelContainer
var _stack: VBoxContainer
var _lesson_btn: Button
var _c_nhim: FloatingMascotCluster
var _c_owl: FloatingMascotCluster
var _c_fox: FloatingMascotCluster
var _c_hippo: FloatingMascotCluster
var _c_monkey: FloatingMascotCluster
var _avatar_tex: TextureRect
var _nick_lbl: Label
var _star_rects: Array[TextureRect] = []
var _lesson_lbl: Label
var _packs: Array = []

var _lesson_modal: ColorRect
var _lesson_card: PanelContainer
var _lesson_list: VBoxContainer
var _profile_modal: ColorRect
var _profile_card: PanelContainer
var _nick_input: LineEdit
var _lvl1_btn: Button
var _lvl2_btn: Button
var _mascot_btns: Dictionary = {}
var _mascot_choice := "fox"


func _ready() -> void:
	Session.select_default_profile()
	Session.external_packs_loaded.connect(_refresh_all)
	Session.layout_changed.connect(func(_p: bool, _s: Vector2) -> void: _apply_responsive_layout())
	Assets.play_music()
	_build_ui()
	_apply_responsive_layout()
	_refresh_all()


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# 1. Nền Vườn Trên Mây nhiều lớp chuyển động parallax sống động
	var sky := SkyBg.new()
	add_child(sky)

	# 2. Cả 5 mascot iCanKid treo bóng lơ lửng thật + animation cử động (Cáo cũng có chùm bong bóng!)
	_c_nhim = FloatingMascotCluster.new()
	_c_nhim.setup("hedgehog", "float", Vector2(150, 275), 132.0, [3, 1, 2], 0.0)
	add_child(_c_nhim)

	_c_owl = FloatingMascotCluster.new()
	_c_owl.setup("owl", "float", Vector2(315, 168), 92.0, [], 1.2)
	add_child(_c_owl)

	_c_fox = FloatingMascotCluster.new()
	_c_fox.setup("fox", "happy", Vector2(265, 515), 126.0, [1, 0], 2.1)
	add_child(_c_fox)

	_c_hippo = FloatingMascotCluster.new()
	_c_hippo.setup("hippo", "float", Vector2(1125, 275), 140.0, [1, 3, 0], 0.9)
	add_child(_c_hippo)

	_c_monkey = FloatingMascotCluster.new()
	_c_monkey.setup("monkey", "float", Vector2(1015, 505), 120.0, [0, 2], 2.5)
	add_child(_c_monkey)

	# 3. Tab mây trắng logo iCanKid dính giữa đỉnh trên
	_logo_tab = PanelContainer.new()
	var tab_sb := StyleBoxFlat.new()
	tab_sb.bg_color = Color.WHITE
	tab_sb.corner_radius_bottom_left = 26
	tab_sb.corner_radius_bottom_right = 26
	tab_sb.shadow_color = Color(0, 0.25, 0.5, 0.14)
	tab_sb.shadow_size = 8
	tab_sb.content_margin_left = 24
	tab_sb.content_margin_right = 24
	tab_sb.content_margin_top = 6
	tab_sb.content_margin_bottom = 8
	_logo_tab.add_theme_stylebox_override("panel", tab_sb)
	_logo_tab.anchor_left = 0.5
	_logo_tab.anchor_right = 0.5
	_logo_tab.offset_left = -95.0
	_logo_tab.offset_right = 95.0
	_logo_tab.offset_top = 0.0
	_logo_tab.offset_bottom = 56.0
	var logo_img := TextureRect.new()
	logo_img.texture = Assets.icon("logo")
	logo_img.custom_minimum_size = Vector2(142, 40)
	logo_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo_tab.add_child(logo_img)
	add_child(_logo_tab)

	# Nút âm thanh tròn Soft-3D vàng góc trên phải
	_mute_btn = UiKit.make_icon_circle_button("speaker", UiKit.AMBER, 54, 26)
	_mute_btn.anchor_left = 1.0
	_mute_btn.anchor_right = 1.0
	_mute_btn.offset_left = -74.0
	_mute_btn.offset_right = -20.0
	_mute_btn.offset_top = 16.0
	_mute_btn.offset_bottom = 74.0
	_mute_btn.pressed.connect(func() -> void:
		Assets.set_muted(not Session.muted)
		_mute_btn.modulate = Color(1, 1, 1, 0.55) if Session.muted else Color.WHITE)
	add_child(_mute_btn)

	var switch_theme := UiKit.make_button(
		"Giao diện thường" if Session.is_tet else "Giao diện Tết",
		UiKit.CREAM, UiKit.DARK_NAVY, 22, 24, 4)
	switch_theme.position = Vector2(16, 16)
	switch_theme.custom_minimum_size = Vector2(188, 56)
	switch_theme.pressed.connect(_switch_theme)
	add_child(switch_theme)

	# 4. Logo mới "Bắn Bong Bóng" căn CHÍNH GIỮA TUYỆT ĐỐI theo trục tâm màn hình (anchor 0.5)
	_title_img = TextureRect.new()
	_title_img.texture = Assets.theme_texture("title-ban-bong-bong")
	_title_img.anchor_left = 0.5
	_title_img.anchor_right = 0.5
	_title_img.offset_left = -280.0
	_title_img.offset_right = 280.0
	_title_img.offset_top = 56.0
	_title_img.offset_bottom = 266.0
	_title_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_title_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_title_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_title_img)

	if Session.is_tet:
		_tet_greeting = PanelContainer.new()
		_tet_greeting.anchor_left = 0.5
		_tet_greeting.anchor_right = 0.5
		_tet_greeting.offset_left = -112.0
		_tet_greeting.offset_right = 112.0
		_tet_greeting.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var seal := UiKit.pill_box(UiKit.TET_RED_DARK, 18, UiKit.TET_GOLD, 2, 0)
		seal.content_margin_top = 0
		seal.content_margin_bottom = 0
		_tet_greeting.add_theme_stylebox_override("panel", seal)
		var greeting := UiKit.make_label("Chúc Mừng Năm Mới", 20, UiKit.TET_PAPER)
		greeting.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		greeting.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_tet_greeting.add_child(greeting)
		add_child(_tet_greeting)
		UiKit.add_tet_ornament(_tet_greeting, UiKit.TET_MAI, Vector2(0, 0.5), Vector2(-18, 0), 66)
		UiKit.add_tet_ornament(_tet_greeting, UiKit.TET_DAO, Vector2(1, 0.5), Vector2(18, 0), 66, true)

	# 5. Đúng 4 nút Soft-3D xếp dọc căn CHÍNH GIỮA TUYỆT ĐỐI theo trục tâm màn hình (anchor 0.5)
	_stack = VBoxContainer.new()
	_stack.anchor_left = 0.5
	_stack.anchor_right = 0.5
	_stack.offset_left = -250.0
	_stack.offset_right = 250.0
	_stack.offset_top = 282.0
	_stack.offset_bottom = 682.0
	_stack.alignment = BoxContainer.ALIGNMENT_CENTER
	_stack.add_theme_constant_override("separation", 14)
	add_child(_stack)

	# --- Nút 1: Thẻ hồ sơ bé (Soft-3D Cream pill) ---
	var prof_wrap := CenterContainer.new()
	var prof_btn := UiKit.GlossyPillButton.new(UiKit.TET_PAPER if Session.is_tet else UiKit.CREAM, UiKit.CREAM_DARK)
	prof_btn.lip_height = 6.0
	prof_btn.custom_minimum_size = Vector2(280, 62)
	prof_btn.pressed.connect(_open_profile_modal)
	var prof_row := HBoxContainer.new()
	prof_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	prof_row.offset_bottom = -6
	prof_row.alignment = BoxContainer.ALIGNMENT_CENTER
	prof_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prof_row.add_theme_constant_override("separation", 10)
	_avatar_tex = TextureRect.new()
	_avatar_tex.custom_minimum_size = Vector2(40, 40)
	_avatar_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_avatar_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_avatar_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prof_row.add_child(_avatar_tex)
	_nick_lbl = UiKit.make_label("Bin", 24, UiKit.DARK_NAVY, true)
	prof_row.add_child(_nick_lbl)
	_star_rects.clear()
	for i in 3:
		var sr := TextureRect.new()
		sr.custom_minimum_size = Vector2(26, 26)
		sr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		prof_row.add_child(sr)
		_star_rects.append(sr)
	prof_btn.add_child(prof_row)
	prof_wrap.add_child(prof_btn)
	_stack.add_child(prof_wrap)

	# --- Nút 2: Thẻ chọn bài học (Soft-3D Cream pill + nút mũi tên tròn xanh dương) ---
	_lesson_btn = UiKit.GlossyPillButton.new(UiKit.TET_PAPER if Session.is_tet else UiKit.CREAM, UiKit.CREAM_DARK)
	_lesson_btn.lip_height = 6.0
	_lesson_btn.custom_minimum_size = Vector2(500, 66)
	_lesson_btn.pressed.connect(_open_lesson_modal)
	var l_pad := MarginContainer.new()
	l_pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	l_pad.offset_bottom = -6
	l_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l_pad.add_theme_constant_override("margin_left", 18)
	l_pad.add_theme_constant_override("margin_right", 14)
	var l_row := HBoxContainer.new()
	l_row.alignment = BoxContainer.ALIGNMENT_CENTER
	l_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l_row.add_theme_constant_override("separation", 12)
	l_row.add_child(UiKit.make_icon_tex("book", 36))
	_lesson_lbl = UiKit.make_label("Lớp 1 · Unit 1 · Năm mới", 23, UiKit.DARK_NAVY, true)
	_lesson_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lesson_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l_row.add_child(_lesson_lbl)
	var arrow_bg := PanelContainer.new()
	arrow_bg.custom_minimum_size = Vector2(40, 40)
	arrow_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arrow_bg.add_theme_stylebox_override("panel", UiKit.pill_box(UiKit.TET_RED if Session.is_tet else UiKit.BLUE, 20, Color.TRANSPARENT, 0, 3))
	var arrow_lbl := UiKit.make_label("›", 26, Color.WHITE, true)
	arrow_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	arrow_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	arrow_bg.add_child(arrow_lbl)
	l_row.add_child(arrow_bg)
	l_pad.add_child(l_row)
	_lesson_btn.add_child(l_pad)
	UiKit.add_tet_ornament(_lesson_btn, UiKit.TET_DAO, Vector2.ZERO, Vector2(43, 7), 54)
	UiKit.add_tet_ornament(_lesson_btn, UiKit.TET_MAI, Vector2.RIGHT, Vector2(-43, 7), 54, true)
	_stack.add_child(_lesson_btn)

	# --- Nút 3: Nút Chơi lớn màu xanh lá Soft-3D chuẩn UI Kit ---
	var play_wrap := CenterContainer.new()
	var play_btn := UiKit.GlossyPillButton.new(
		UiKit.TET_RED if Session.is_tet else UiKit.GREEN,
		UiKit.TET_RED_DARK if Session.is_tet else UiKit.GREEN_DARK)
	play_btn.lip_height = 8.0
	play_btn.custom_minimum_size = Vector2(360, 82)
	play_btn.pressed.connect(func() -> void: Router.go("run"))
	var p_row := HBoxContainer.new()
	p_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	p_row.offset_bottom = -8
	p_row.alignment = BoxContainer.ALIGNMENT_CENTER
	p_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_row.add_theme_constant_override("separation", 14)
	p_row.add_child(UiKit.make_icon_tex("play", 32))
	p_row.add_child(UiKit.make_label("Chơi", 38, Color.WHITE, true))
	play_btn.add_child(p_row)
	UiKit.add_tet_ornament(play_btn, UiKit.TET_MAI, Vector2(0, 0.5), Vector2(56, -5), 92)
	UiKit.add_tet_ornament(play_btn, UiKit.TET_LIXI, Vector2(1, 0.5), Vector2(-51, -6), 67)
	play_wrap.add_child(play_btn)
	_stack.add_child(play_wrap)

	# --- Nút 4: Nút Xếp hạng màu xanh dương Soft-3D chuẩn UI Kit ---
	var rank_wrap := CenterContainer.new()
	var rank_btn := UiKit.GlossyPillButton.new(
		UiKit.TET_GOLD if Session.is_tet else UiKit.BLUE,
		Color("#D89947") if Session.is_tet else UiKit.BLUE_DARK)
	rank_btn.lip_height = 7.0
	rank_btn.custom_minimum_size = Vector2(260, 64)
	rank_btn.pressed.connect(func() -> void: Router.go("ranking"))
	var r_row := HBoxContainer.new()
	r_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	r_row.offset_bottom = -7
	r_row.alignment = BoxContainer.ALIGNMENT_CENTER
	r_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r_row.add_theme_constant_override("separation", 10)
	r_row.add_child(UiKit.make_icon_tex("trophy", 28))
	r_row.add_child(UiKit.make_label("Xếp hạng", 25, UiKit.TET_RED_DARK if Session.is_tet else Color.WHITE, true))
	rank_btn.add_child(r_row)
	UiKit.add_tet_ornament(rank_btn, UiKit.TET_BANH_CHUNG, Vector2(0, 0.5), Vector2(31, -5), 50)
	UiKit.add_tet_ornament(rank_btn, UiKit.TET_DAO, Vector2(1, 0.5), Vector2(-32, -4), 50, true)
	rank_wrap.add_child(rank_btn)
	_stack.add_child(rank_wrap)

	_build_lesson_modal()
	_build_profile_modal()


func _switch_theme() -> void:
	Session.is_tet = not Session.is_tet
	if OS.has_feature("web"):
		var window := JavaScriptBridge.get_interface("window")
		var message := "icankid-theme-tet" if Session.is_tet else "icankid-theme-normal"
		window.parent.postMessage(message, window.location.origin)
	get_tree().reload_current_scene()


func _apply_responsive_layout() -> void:
	var vp := get_viewport_rect().size
	var portrait := vp.y > vp.x
	if portrait:
		_title_img.offset_left = -280.0
		_title_img.offset_right = 280.0
		_title_img.offset_top = 68.0
		_title_img.offset_bottom = 326.0

		_c_nhim._base_pos = Vector2(130.0, 500.0)
		_c_hippo._base_pos = Vector2(360.0, 480.0)
		_c_monkey._base_pos = Vector2(590.0, 505.0)
		_c_owl._base_pos = Vector2(145.0, 650.0)
		_c_fox._base_pos = Vector2(565.0, 675.0)

		var bw := minf(vp.x - 64.0, 560.0)
		_stack.offset_left = -bw * 0.5
		_stack.offset_right = bw * 0.5
		_stack.offset_top = 770.0
		_stack.offset_bottom = 1210.0
		_stack.add_theme_constant_override("separation", 20)
		_lesson_btn.custom_minimum_size = Vector2(bw, 72)
	else:
		_title_img.offset_left = -280.0
		_title_img.offset_right = 280.0
		_title_img.offset_top = 56.0
		_title_img.offset_bottom = 266.0

		_c_nhim._base_pos = Vector2(150.0, 275.0)
		_c_owl._base_pos = Vector2(315.0, 168.0)
		_c_fox._base_pos = Vector2(265.0, 515.0)
		_c_hippo._base_pos = Vector2(1125.0, 275.0)
		_c_monkey._base_pos = Vector2(1015.0, 505.0)

		_stack.offset_left = -250.0
		_stack.offset_right = 250.0
		_stack.offset_top = 282.0
		_stack.offset_bottom = 682.0
		_stack.add_theme_constant_override("separation", 14)
		_lesson_btn.custom_minimum_size = Vector2(500, 66)

	if _tet_greeting:
		_tet_greeting.offset_top = _title_img.offset_bottom
		_tet_greeting.offset_bottom = _tet_greeting.offset_top + 34.0
		if not portrait:
			_stack.offset_top = _tet_greeting.offset_bottom + 4.0

	var modal_w := minf(vp.x - 48.0, 540.0)
	if _lesson_card:
		_lesson_card.custom_minimum_size = Vector2(modal_w, 460.0)
	if _profile_card:
		_profile_card.custom_minimum_size = Vector2(modal_w, 460.0)


func _build_lesson_modal() -> void:
	_lesson_modal = ColorRect.new()
	_lesson_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lesson_modal.color = Color(0, 0.18, 0.38, 0.56)
	_lesson_modal.visible = false
	add_child(_lesson_modal)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lesson_modal.add_child(center)

	_lesson_card = PanelContainer.new()
	_lesson_card.custom_minimum_size = Vector2(540, 460)
	var sb := UiKit.pill_box(UiKit.TET_PAPER if Session.is_tet else Color.WHITE,
		28, UiKit.TET_GOLD if Session.is_tet else Color("#E3F2FD"), 3, 6)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 18
	sb.content_margin_bottom = 22
	_lesson_card.add_theme_stylebox_override("panel", sb)
	center.add_child(_lesson_card)

	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	_lesson_card.add_child(body)
	body.add_child(UiKit.make_accent_bar(UiKit.AMBER, 110.0, 6.0))

	var title := UiKit.make_label("Chọn bài học", 30, UiKit.NAVY, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lesson_list = VBoxContainer.new()
	_lesson_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lesson_list.add_theme_constant_override("separation", 10)
	scroll.add_child(_lesson_list)
	body.add_child(scroll)

	var close_btn := UiKit.make_button("Đóng", UiKit.RED, Color.WHITE, 20, 22, 5)
	close_btn.custom_minimum_size = Vector2(0, 48)
	close_btn.pressed.connect(func() -> void: _lesson_modal.visible = false)
	body.add_child(close_btn)
	UiKit.add_tet_frame_flowers(_lesson_card)


func _build_profile_modal() -> void:
	_profile_modal = ColorRect.new()
	_profile_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	_profile_modal.color = Color(0, 0.18, 0.38, 0.56)
	_profile_modal.visible = false
	add_child(_profile_modal)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_profile_modal.add_child(center)

	_profile_card = PanelContainer.new()
	_profile_card.custom_minimum_size = Vector2(520, 460)
	var sb := UiKit.pill_box(UiKit.TET_PAPER if Session.is_tet else Color.WHITE,
		28, UiKit.TET_GOLD if Session.is_tet else Color("#E3F2FD"), 3, 6)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 18
	sb.content_margin_bottom = 22
	_profile_card.add_theme_stylebox_override("panel", sb)
	center.add_child(_profile_card)

	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	_profile_card.add_child(body)
	body.add_child(UiKit.make_accent_bar(UiKit.TET_RED if Session.is_tet else UiKit.BLUE, 110.0, 6.0))

	var title := UiKit.make_label("Hồ sơ & Mức độ", 28, UiKit.NAVY, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(title)

	var lvl_row := HBoxContainer.new()
	lvl_row.add_theme_constant_override("separation", 10)
	_lvl1_btn = UiKit.make_button("Mức 1 · Lớp 1–2", UiKit.CREAM, UiKit.DARK_NAVY, 18, 20, 5)
	_lvl1_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lvl1_btn.pressed.connect(func() -> void:
		Session.set_level(1)
		_refresh_all())
	_lvl2_btn = UiKit.make_button("Mức 2 · Lớp 3–5", UiKit.CREAM, UiKit.DARK_NAVY, 18, 20, 5)
	_lvl2_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lvl2_btn.pressed.connect(func() -> void:
		Session.set_level(2)
		_refresh_all())
	lvl_row.add_child(_lvl1_btn)
	lvl_row.add_child(_lvl2_btn)
	body.add_child(lvl_row)

	body.add_child(UiKit.make_label("Đổi / Tạo bé mới:", 19, UiKit.NAVY, true))
	_nick_input = LineEdit.new()
	_nick_input.placeholder_text = "Nhập biệt danh của bé..."
	_nick_input.custom_minimum_size = Vector2(0, 44)
	_nick_input.add_theme_font_override("font", UiKit.font_bold())
	_nick_input.add_theme_font_size_override("font_size", 19)
	body.add_child(_nick_input)

	var m_row := HBoxContainer.new()
	m_row.add_theme_constant_override("separation", 6)
	_mascot_btns.clear()
	for pair in [["fox", "Cáo"], ["hedgehog", "Nhím"], ["hippo", "Hà Mã"], ["monkey", "Khỉ"], ["owl", "Cú"]]:
		var b := UiKit.make_button(pair[1], UiKit.CREAM, UiKit.DARK_NAVY, 15, 18, 4)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var mid: String = pair[0]
		b.pressed.connect(func() -> void:
			_mascot_choice = mid
			_refresh_mascot_buttons())
		m_row.add_child(b)
		_mascot_btns[mid] = b
	body.add_child(m_row)
	_refresh_mascot_buttons()

	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 12)
	var save_b := UiKit.make_button("Lưu bé mới", UiKit.GREEN, Color.WHITE, 20, 22, 5)
	save_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save_b.pressed.connect(func() -> void:
		if not _nick_input.text.strip_edges().is_empty():
			Session.profile_id = SaveStore.add_profile(_nick_input.text, _mascot_choice, Session.level)
			_nick_input.text = ""
		_profile_modal.visible = false
		_refresh_all())
	var close_b := UiKit.make_button("Xong", UiKit.BLUE, Color.WHITE, 20, 22, 5)
	close_b.pressed.connect(func() -> void: _profile_modal.visible = false)
	act_row.add_child(save_b)
	act_row.add_child(close_b)
	body.add_child(act_row)
	UiKit.add_tet_frame_flowers(_profile_card)


func _open_lesson_modal() -> void:
	for c in _lesson_list.get_children():
		c.queue_free()
	_packs = PackLoader.list_packs()
	for pk: Variant in _packs:
		if not (pk is Dictionary):
			continue
		var d := pk as Dictionary
		var pid := str(d.get("id", ""))
		var txt := "Lớp %d · Unit %d · %s" % [int(d.get("grade", 1)), int(d.get("unit", 1)), str(d.get("title_vi", d.get("title", pid)))]
		var is_cur := pid == Session.pack_id
		var btn := UiKit.make_button(txt, UiKit.GREEN if is_cur else UiKit.CREAM, Color.WHITE if is_cur else UiKit.DARK_NAVY, 20, 22, 5)
		btn.pressed.connect(func() -> void:
			Session.pack_id = pid
			_lesson_modal.visible = false
			_refresh_all())
		_lesson_list.add_child(btn)
	_lesson_modal.visible = true


func _open_profile_modal() -> void:
	_refresh_level_buttons()
	_profile_modal.visible = true


func _refresh_all() -> void:
	_packs = PackLoader.list_packs()
	var current_pack: Dictionary = {}
	for pk: Variant in _packs:
		if pk is Dictionary and str((pk as Dictionary).get("id", "")) == Session.pack_id:
			current_pack = pk as Dictionary
			break
	if current_pack.is_empty() and not _packs.is_empty() and _packs[0] is Dictionary:
		current_pack = _packs[0] as Dictionary
		Session.pack_id = str(current_pack.get("id", "demo-new-year"))

	if not current_pack.is_empty():
		_lesson_lbl.text = "Lớp %d · Unit %d · %s" % [
			int(current_pack.get("grade", 1)),
			int(current_pack.get("unit", 1)),
			str(current_pack.get("title_vi", current_pack.get("title", "Năm mới"))),
		]

	var p := SaveStore.profile(Session.profile_id)
	_nick_lbl.text = str(p.get("nick", "Bin"))
	_avatar_tex.texture = Assets.icon("avatar-%s" % str(p.get("mascot", "fox")))
	var best: Dictionary = p.get("best", {})
	var key := "%s|%d" % [Session.pack_id, Session.level]
	var stars := int(best.get(key, {}).get("stars", 0))
	for i in _star_rects.size():
		_star_rects[i].texture = Assets.icon("star" if i < stars else "star-empty")
	_mute_btn.modulate = Color(1, 1, 1, 0.55) if Session.muted else Color.WHITE
	_refresh_level_buttons()


func _refresh_level_buttons() -> void:
	if _lvl1_btn == null or _lvl2_btn == null:
		return
	var s1 := UiKit.pill_box(UiKit.BLUE if Session.level == 1 else UiKit.CREAM, 20, Color.TRANSPARENT, 0, 5)
	var s2 := UiKit.pill_box(UiKit.BLUE if Session.level == 2 else UiKit.CREAM, 20, Color.TRANSPARENT, 0, 5)
	_lvl1_btn.add_theme_stylebox_override("normal", s1)
	_lvl1_btn.add_theme_stylebox_override("hover", s1)
	_lvl1_btn.add_theme_color_override("font_color", Color.WHITE if Session.level == 1 else UiKit.DARK_NAVY)
	_lvl2_btn.add_theme_stylebox_override("normal", s2)
	_lvl2_btn.add_theme_stylebox_override("hover", s2)
	_lvl2_btn.add_theme_color_override("font_color", Color.WHITE if Session.level == 2 else UiKit.DARK_NAVY)


func _refresh_mascot_buttons() -> void:
	for mid in _mascot_btns:
		var b: Button = _mascot_btns[mid]
		var sel: bool = (mid == _mascot_choice)
		var st := UiKit.pill_box(UiKit.AMBER if sel else UiKit.CREAM, 18, Color.TRANSPARENT, 0, 4)
		b.add_theme_stylebox_override("normal", st)
		b.add_theme_stylebox_override("hover", st)
		b.add_theme_color_override("font_color", Color.WHITE if sel else UiKit.DARK_NAVY)
