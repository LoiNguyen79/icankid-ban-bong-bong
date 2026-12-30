extends CanvasLayer
## Thanh điều khiển trên cùng chuẩn Vườn Trên Mây (thẻ mái hiên sọc, viên thuốc trắng, nút tròn vàng cam, thanh độ cao).

signal replay_audio_requested
signal skip_learn_requested

const ROUND_AWNING_COLORS := [
	Color("#0058A4"),  # Vòng 1: Xanh dương
	Color("#F7A325"),  # Vòng 2: Vàng cam
	Color("#FF2F7D"),  # Vòng 3: Hồng
	Color("#8CC63F"),  # Vòng 4: Xanh lá
]

var _score_lbl: Label
var _combo_lbl: Label
var _round_pill: PanelContainer
var _round_lbl: Label
var _current_round_num := 1
var _round_count := Balance.TOTAL_ROUNDS
var _top_left: HBoxContainer
var _top_right: HBoxContainer
var _alt_panel: PanelContainer
var _alt_box: Control
var _alt_track: ColorRect
var _alt_track_h := 300.0
var _alt_last := 0.5
var _q_card: PanelContainer
var _accent_bar: ColorRect
var _prompt_row: HBoxContainer
var _hint_card: PanelContainer
var _hint_box: VBoxContainer
var _replay_wrap: VBoxContainer
var _skip_btn: Button
var _mute_btn: Button
var _alt_fill: ColorRect
var _alt_marker: TextureRect
var _banner_center: CenterContainer
var _banner: PanelContainer
var _banner_title: Label
var _banner_sub: Label
var _pause_overlay: ColorRect
var _pause_card: PanelContainer


func _ready() -> void:
	_build_ui()
	_apply_responsive_layout()
	Session.layout_changed.connect(func(_p: bool, _s: Vector2) -> void: _apply_responsive_layout())
	Events.score_changed.connect(_on_score_changed)
	Events.run_started.connect(_on_run_started)
	Events.round_started.connect(_on_round_started)
	Events.mascot_altitude_changed.connect(_on_altitude_changed)


func _build_ui() -> void:
	var card_color := UiKit.TET_PAPER if Session.is_tet else Color.WHITE
	var card_edge := UiKit.TET_GOLD if Session.is_tet else Color("#E3F2FD")
	# 1. Cụm góc trên trái: Nút về sảnh + 2 Counter chuẩn UI Kit (icon tròn nổi bên trái)
	_top_left = HBoxContainer.new()
	_top_left.position = Vector2(18, 16)
	_top_left.add_theme_constant_override("separation", 10)
	add_child(_top_left)

	var home_btn := UiKit.make_icon_circle_button("home", UiKit.BLUE, 48, 24)
	home_btn.pressed.connect(func() -> void:
		get_tree().paused = false
		Router.go("home"))
	_top_left.add_child(home_btn)

	var score_counter := UiKit.make_counter_pill("star", UiKit.GOLD, "0", 122.0)
	_score_lbl = score_counter["label"]
	_top_left.add_child(score_counter["root"])

	var combo_counter := UiKit.make_counter_pill("fire", UiKit.RED, "x1", 92.0)
	_combo_lbl = combo_counter["label"]
	_top_left.add_child(combo_counter["root"])

	# 2. Thẻ câu hỏi chính giữa trên cùng: thiết kế Soft-3D sạch gọn, bo tròn mềm, không mái hiên lem viền
	_q_card = PanelContainer.new()
	_q_card.position = Vector2(326, 10)
	_q_card.custom_minimum_size = Vector2(628, 92)
	var q_sb := UiKit.pill_box(card_color, 26, card_edge, 3, 6)
	q_sb.content_margin_left = 20
	q_sb.content_margin_right = 20
	q_sb.content_margin_top = 8
	q_sb.content_margin_bottom = 12
	_q_card.add_theme_stylebox_override("panel", q_sb)
	add_child(_q_card)

	var q_v := VBoxContainer.new()
	q_v.alignment = BoxContainer.ALIGNMENT_CENTER
	q_v.add_theme_constant_override("separation", 4)
	_q_card.add_child(q_v)

	# Thanh nhấn màu mỏng gọn theo từng vòng (căn giữa trong thẻ)
	var bar_wrap := CenterContainer.new()
	bar_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_accent_bar = ColorRect.new()
	_accent_bar.color = UiKit.BLUE
	_accent_bar.custom_minimum_size = Vector2(120, 5)
	bar_wrap.add_child(_accent_bar)
	q_v.add_child(bar_wrap)

	_prompt_row = HBoxContainer.new()
	_prompt_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_prompt_row.add_theme_constant_override("separation", 14)
	q_v.add_child(_prompt_row)
	UiKit.add_tet_ornament(_q_card, UiKit.TET_MAI, Vector2.ZERO, Vector2(36, 10), 64)
	UiKit.add_tet_ornament(_q_card, UiKit.TET_DAO, Vector2.RIGHT, Vector2(-36, 10), 64, true)

	# 3. Cụm góc trên phải: Nhãn Vòng + Nút Loa + Nút Tạm dừng Soft-3D chuẩn UI Kit (căn sát mép phải tuyệt đối)
	_top_right = HBoxContainer.new()
	_top_right.anchor_left = 1.0
	_top_right.anchor_right = 1.0
	_top_right.offset_left = -310.0
	_top_right.offset_right = -16.0
	_top_right.offset_top = 14.0
	_top_right.offset_bottom = 66.0
	_top_right.alignment = BoxContainer.ALIGNMENT_END
	_top_right.add_theme_constant_override("separation", 8)
	add_child(_top_right)

	_round_pill = PanelContainer.new()
	_round_pill.custom_minimum_size = Vector2(150, 44)
	_round_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var r_sb := UiKit.pill_box(UiKit.CREAM, 22, Color.TRANSPARENT, 0, 4)
	r_sb.content_margin_left = 14
	r_sb.content_margin_right = 14
	r_sb.content_margin_top = 4
	r_sb.content_margin_bottom = 6
	_round_pill.add_theme_stylebox_override("panel", r_sb)
	_round_lbl = UiKit.make_label("Làm quen", 17, UiKit.DARK_NAVY, true)
	_round_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_round_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_round_pill.add_child(_round_lbl)
	_top_right.add_child(_round_pill)

	_mute_btn = UiKit.make_icon_circle_button("speaker", UiKit.AMBER, 46, 22)
	_mute_btn.modulate = Color(1, 1, 1, 0.55) if Session.muted else Color.WHITE
	_mute_btn.pressed.connect(func() -> void:
		Assets.set_muted(not Session.muted)
		_mute_btn.modulate = Color(1, 1, 1, 0.55) if Session.muted else Color.WHITE)
	_top_right.add_child(_mute_btn)

	var pause_btn := UiKit.make_icon_circle_button("pause", UiKit.BLUE, 46, 20)
	pause_btn.pressed.connect(_toggle_pause)
	_top_right.add_child(pause_btn)

	# 4. Cột đo độ cao giải cứu bên mép phải (gọn thanh thoát, không chạm bóng)
	_alt_panel = PanelContainer.new()
	_alt_panel.position = Vector2(1218, 175)
	_alt_panel.custom_minimum_size = Vector2(44, 344)
	var a_sb := UiKit.pill_box(Color(1, 1, 1, 0.86), 20, Color("#E3F2FD"), 2, 3)
	a_sb.content_margin_left = 14
	a_sb.content_margin_right = 14
	a_sb.content_margin_top = 12
	a_sb.content_margin_bottom = 12
	_alt_panel.add_theme_stylebox_override("panel", a_sb)
	add_child(_alt_panel)

	_alt_box = Control.new()
	_alt_box.custom_minimum_size = Vector2(10, 316)
	_alt_panel.add_child(_alt_box)

	_alt_track = ColorRect.new()
	_alt_track.color = Color("#DCEEFB")
	_alt_track.position = Vector2(0, 8)
	_alt_track.size = Vector2(10, 300)
	_alt_box.add_child(_alt_track)

	_alt_fill = ColorRect.new()
	_alt_fill.color = UiKit.GREEN
	_alt_fill.position = Vector2(0, 158)
	_alt_fill.size = Vector2(10, 150)
	_alt_box.add_child(_alt_fill)

	_alt_marker = TextureRect.new()
	_alt_marker.texture = Assets.icon("avatar-hedgehog")
	_alt_marker.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_alt_marker.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_alt_marker.size = Vector2(32, 32)
	_alt_marker.position = Vector2(-11, 142)
	_alt_box.add_child(_alt_marker)

	# 4b. Góc dưới trái: Thẻ mô tả từ & tranh minh họa (gọn đẹp cạnh súng FPS giữa)
	_hint_card = PanelContainer.new()
	_hint_card.custom_minimum_size = Vector2(188, 156)
	var hsb := UiKit.pill_box(card_color, 24, card_edge, 3, 6)
	hsb.content_margin_left = 12
	hsb.content_margin_right = 12
	hsb.content_margin_top = 10
	hsb.content_margin_bottom = 12
	_hint_card.add_theme_stylebox_override("panel", hsb)
	_hint_card.visible = false
	add_child(_hint_card)
	# Chữ xuống dòng làm thẻ cao thêm sau khi bày: neo lại để không tràn mép dưới
	_hint_card.minimum_size_changed.connect(func() -> void: _place_hint_card.call_deferred())

	_hint_box = VBoxContainer.new()
	_hint_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_hint_box.add_theme_constant_override("separation", 6)
	_hint_card.add_child(_hint_box)
	UiKit.add_tet_ornament(_hint_card, UiKit.TET_BANH_CHUNG, Vector2.RIGHT, Vector2(-15, 6), 36)

	# 4c. Góc dưới phải: Nút loa nghe lại to rõ Soft-3D (thuận tay ngón cái & chuột)
	_replay_wrap = VBoxContainer.new()
	_replay_wrap.custom_minimum_size = Vector2(96, 114)
	_replay_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	_replay_wrap.add_theme_constant_override("separation", 4)
	_replay_wrap.visible = false
	var replay_btn := UiKit.make_icon_circle_button("speaker", UiKit.AMBER, 72, 36)
	replay_btn.pressed.connect(func() -> void: replay_audio_requested.emit())
	_replay_wrap.add_child(replay_btn)
	var replay_lbl := UiKit.make_label("Nghe lại", 18, Color.WHITE, true, 5, UiKit.NAVY)
	replay_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_replay_wrap.add_child(replay_lbl)
	add_child(_replay_wrap)

	# 5. Banner thông báo chuyển vòng / cứu thành công (căn CHÍNH GIỮA TUYỆT ĐỐI mọi màn hình)
	_banner_center = CenterContainer.new()
	_banner_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_banner_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_center.visible = false
	add_child(_banner_center)

	_banner = PanelContainer.new()
	_banner.custom_minimum_size = Vector2(560, 140)
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.add_theme_stylebox_override("panel", UiKit.pill_box(card_color, 28, UiKit.GOLD, 5, 5))
	_banner_center.add_child(_banner)

	var bv := VBoxContainer.new()
	bv.alignment = BoxContainer.ALIGNMENT_CENTER
	bv.add_theme_constant_override("separation", 6)
	_banner_title = UiKit.make_label("Vòng 1", 34, UiKit.NAVY, true)
	_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_sub = UiKit.make_label("", 20, UiKit.DARK_NAVY, false)
	_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bv.add_child(_banner_title)
	bv.add_child(_banner_sub)
	_banner.add_child(bv)
	UiKit.add_tet_frame_flowers(_banner)

	# 6. Màn tạm dừng (căn CHÍNH GIỮA TUYỆT ĐỐI cho cả Desktop lẫn Mobile)
	_pause_overlay = ColorRect.new()
	_pause_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_overlay.color = Color(0, 0.16, 0.34, 0.62)
	_pause_overlay.visible = false
	_pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_pause_overlay)

	var p_center := CenterContainer.new()
	p_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_overlay.add_child(p_center)

	_pause_card = PanelContainer.new()
	_pause_card.custom_minimum_size = Vector2(400, 316)
	var p_sb := UiKit.pill_box(card_color, 28, card_edge, 3, 6)
	p_sb.content_margin_left = 28
	p_sb.content_margin_right = 28
	p_sb.content_margin_top = 18
	p_sb.content_margin_bottom = 26
	_pause_card.add_theme_stylebox_override("panel", p_sb)
	p_center.add_child(_pause_card)

	var pv := VBoxContainer.new()
	pv.alignment = BoxContainer.ALIGNMENT_CENTER
	pv.add_theme_constant_override("separation", 14)
	_pause_card.add_child(pv)
	pv.add_child(UiKit.make_accent_bar(UiKit.TET_RED if Session.is_tet else UiKit.BLUE, 100.0, 6.0))
	var p_title := UiKit.make_label("Tạm dừng", 34, UiKit.NAVY, true)
	p_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pv.add_child(p_title)
	var cont_btn := UiKit.make_button("Tiếp tục", UiKit.GREEN, Color.WHITE, 22, 24, 5)
	cont_btn.custom_minimum_size = Vector2(0, 52)
	cont_btn.pressed.connect(_toggle_pause)
	var restart_btn := UiKit.make_button("Chơi lại", UiKit.AMBER, UiKit.DARK_NAVY, 22, 24, 5)
	restart_btn.custom_minimum_size = Vector2(0, 52)
	restart_btn.pressed.connect(func() -> void:
		get_tree().paused = false
		Router.go("run"))
	var exit_btn := UiKit.make_button("Về màn chính", UiKit.SOFT_BLUE, UiKit.NAVY, 20, 24, 4)
	exit_btn.custom_minimum_size = Vector2(0, 50)
	exit_btn.pressed.connect(func() -> void:
		get_tree().paused = false
		Router.go("home"))
	pv.add_child(cont_btn)
	pv.add_child(restart_btn)
	pv.add_child(exit_btn)
	UiKit.add_tet_frame_flowers(_pause_card)


func _apply_responsive_layout() -> void:
	var vp := get_viewport().get_visible_rect().size
	var portrait := vp.y > vp.x
	if portrait:
		_top_left.position = Vector2(14, 14)
		_top_right.offset_right = -14.0
		_top_right.offset_top = 14.0
		_round_pill.custom_minimum_size = Vector2(144, 44)
		_q_card.position = Vector2(18, 72)
		_q_card.size = Vector2(vp.x - 36.0, 94)
		_q_card.custom_minimum_size = Vector2(vp.x - 36.0, 94)
		_alt_track_h = 204.0
		_alt_panel.custom_minimum_size = Vector2(38, 244)
		_alt_panel.size = Vector2(38, 244)
		_alt_panel.position = Vector2(vp.x - 44.0, 212.0)
		_alt_box.custom_minimum_size = Vector2(10, 220)
		_alt_track.size = Vector2(10, _alt_track_h)
		_hint_card.custom_minimum_size = Vector2(158, 148)
		_hint_card.size = Vector2(158, 148)
		_hint_card.position = Vector2(14, vp.y - 174.0)
		_replay_wrap.position = Vector2(vp.x - 108.0, vp.y - 138.0)
		_banner.custom_minimum_size = Vector2(minf(vp.x - 72.0, 540.0), 140)
		_pause_card.custom_minimum_size = Vector2(minf(vp.x - 72.0, 400.0), 316)
	else:
		_top_left.position = Vector2(18, 16)
		_top_right.offset_right = -18.0
		_top_right.offset_top = 16.0
		_round_pill.custom_minimum_size = Vector2(156, 46)
		_q_card.position = Vector2((vp.x - 580.0) * 0.5, 10)
		_q_card.size = Vector2(580, 92)
		_q_card.custom_minimum_size = Vector2(580, 92)
		_alt_track_h = 300.0
		_alt_panel.custom_minimum_size = Vector2(44, 344)
		_alt_panel.size = Vector2(44, 344)
		_alt_panel.position = Vector2(vp.x - 62.0, 175.0)
		_alt_box.custom_minimum_size = Vector2(10, 316)
		_alt_track.size = Vector2(10, _alt_track_h)
		_hint_card.custom_minimum_size = Vector2(194, 160)
		_hint_card.size = Vector2(194, 160)
		_hint_card.position = Vector2(24, vp.y - 184.0)
		_replay_wrap.position = Vector2(vp.x - 120.0, vp.y - 142.0)
		_banner.custom_minimum_size = Vector2(580, 140)
		_pause_card.custom_minimum_size = Vector2(420, 320)
	_place_hint_card.call_deferred()
	_on_altitude_changed(_alt_last)


func show_learn_bar(pack_title: String) -> void:
	_clear_prompt()
	_hint_card.visible = false
	_replay_wrap.visible = false
	_accent_bar.color = UiKit.GREEN
	_round_lbl.text = "Làm quen"
	var lbl := UiKit.make_label("Làm quen (%s): Bắn bong bóng nghe từ!" % pack_title, 19, UiKit.DARK_NAVY, true)
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_prompt_row.add_child(lbl)
	_skip_btn = UiKit.make_button("Vào bắn ngay", UiKit.GREEN, Color.WHITE, 18, 20, 4)
	_skip_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_skip_btn.pressed.connect(func() -> void: skip_learn_requested.emit())
	_prompt_row.add_child(_skip_btn)


func set_question(q: Question, step_idx: int, q_num: int, q_total: int) -> void:
	_clear_prompt()
	_clear_hint()
	_hint_card.visible = true
	_replay_wrap.visible = true
	_round_lbl.text = "Vòng %d/%d · %d/%d" % [_current_round_num, _round_count, q_num, q_total]

	# === PHÍA TRÊN: Thẻ câu hỏi gọn đẹp ===
	var owl_av := TextureRect.new()
	owl_av.texture = Assets.icon("avatar-owl")
	owl_av.custom_minimum_size = Vector2(48, 48)
	owl_av.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	owl_av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	owl_av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_prompt_row.add_child(owl_av)

	match q.kind:
		Question.Kind.LISTEN_IMAGE, Question.Kind.IMAGE_WORD:
			_prompt_row.add_theme_constant_override("separation", 12)
			var ask := str(q.prompt.get("text", "")) if q.fixed and q.kind == Question.Kind.IMAGE_WORD else "Bắn đúng bong bóng nhé."
			var l_msg := UiKit.make_label(ask, 25 if ask.length() <= 32 else 22, UiKit.DARK_NAVY, true)
			l_msg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			if ask.length() > 32:
				l_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				l_msg.custom_minimum_size = Vector2(440, 0)
				l_msg.add_theme_constant_override("line_spacing", -8)
			_prompt_row.add_child(l_msg)
		Question.Kind.SPELL_LETTERS, Question.Kind.ORDER_WORDS:
			var is_spell := (q.kind == Question.Kind.SPELL_LETTERS)
			var n_tok := q.tokens.size()
			var tile_font := 36
			var tile_w := 44.0
			var tile_h := 46.0
			var pad_x := 11
			var sep := 10
			if is_spell:
				if n_tok >= 10:
					tile_font = 24
					tile_w = 28.0
					tile_h = 38.0
					pad_x = 6
					sep = 6
				elif n_tok >= 7:
					tile_font = 30
					tile_w = 36.0
					tile_h = 42.0
					pad_x = 8
					sep = 8
			else:
				tile_font = 24 if n_tok <= 3 else 20
				tile_w = 72.0 if n_tok <= 3 else 56.0
				tile_h = 44.0
				pad_x = 12 if n_tok <= 3 else 9
				sep = 10
			_prompt_row.add_theme_constant_override("separation", sep)
			var active_blank: int = q.blanks[step_idx] if step_idx < q.blanks.size() else -1
			var filled_blanks: Array[int] = []
			for i in step_idx:
				if i < q.blanks.size():
					filled_blanks.append(q.blanks[i])
			for ti in n_tok:
				var is_blank := q.blanks.has(ti)
				var is_filled := filled_blanks.has(ti)
				var is_active := (ti == active_blank)
				var tile := PanelContainer.new()
				tile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				var bg := UiKit.GOLD if is_active else (UiKit.GREEN.lightened(0.65) if is_filled else UiKit.SOFT_BLUE)
				var tsb := UiKit.pill_box(bg, 15, UiKit.AMBER_DARK if is_active else Color("#C8E2F8"), 3 if is_active else 2, 4)
				tsb.content_margin_left = pad_x
				tsb.content_margin_right = pad_x
				tsb.content_margin_top = 4
				tsb.content_margin_bottom = 6
				tile.add_theme_stylebox_override("panel", tsb)
				var show_txt := "_" if (is_blank and not is_filled) else q.tokens[ti]
				var lbl := UiKit.make_label(show_txt, tile_font, UiKit.DARK_NAVY, true)
				lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				lbl.custom_minimum_size = Vector2(tile_w, tile_h)
				tile.add_child(lbl)
				_prompt_row.add_child(tile)

	# === GÓC DƯỚI TRÁI: Tranh minh họa & mô tả từ ===
	var vi_text := str(q.item.get("vi", ""))
	if q.kind == Question.Kind.LISTEN_IMAGE:
		# Vòng 1 (Nghe -> Bắn hình): hiện biểu tượng nghe & gợi ý nghĩa tiếng Việt nhẹ
		var ic_wrap := CenterContainer.new()
		ic_wrap.add_child(UiKit.make_icon_tex("speaker", 54))
		_hint_box.add_child(ic_wrap)
		var sub := UiKit.make_label("Nghe & chọn hình", 18, UiKit.NAVY, true)
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_hint_box.add_child(sub)
	else:
		var tex := Assets.word_texture(q.picture_item())
		var pic_side := 88.0
		if q.fixed:
			pic_side = 176.0 if q.kind == Question.Kind.IMAGE_WORD else 124.0
		if tex:
			var pic_wrap := CenterContainer.new()
			var pic := TextureRect.new()
			pic.texture = tex
			pic.custom_minimum_size = Vector2(pic_side, pic_side)
			pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			pic_wrap.add_child(pic)
			_hint_box.add_child(pic_wrap)
		# Câu chọn chữ soạn sẵn không hiện nghĩa tiếng Việt để khỏi lộ đáp án
		if not vi_text.is_empty() and not (q.fixed and q.kind == Question.Kind.IMAGE_WORD):
			var desc := UiKit.make_label(vi_text, 21, UiKit.DARK_NAVY, true)
			desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc.custom_minimum_size = Vector2(190 if q.fixed else 140, 0)
			_hint_box.add_child(desc)
	_place_hint_card.call_deferred()


## Thẻ hình tự giãn theo nội dung và luôn neo ở góc dưới bên trái.
func _place_hint_card() -> void:
	var vp := get_viewport().get_visible_rect().size
	var portrait := vp.y > vp.x
	_hint_card.size = Vector2.ZERO
	_hint_card.size = _hint_card.get_combined_minimum_size()
	_hint_card.position = Vector2(14.0 if portrait else 24.0, vp.y - (26.0 if portrait else 24.0) - _hint_card.size.y)


func show_banner(title: String, sub: String, duration := 1.5) -> void:
	_banner_title.text = title
	_banner_sub.text = sub
	_banner_center.visible = true
	get_tree().create_timer(duration).timeout.connect(func() -> void:
		_banner_center.visible = false)


func _on_run_started(_pack_id: String, _level: int, _question_count: int, round_count: int) -> void:
	_round_count = round_count


func _on_round_started(round_index: int, mascot_id: String, _mode: int, total_q: int) -> void:
	_current_round_num = round_index + 1
	_accent_bar.color = ROUND_AWNING_COLORS[round_index % ROUND_AWNING_COLORS.size()]
	_round_lbl.text = "Vòng %d/%d · %d/%d" % [_current_round_num, _round_count, mini(1, total_q), total_q]
	_alt_marker.texture = Assets.icon("avatar-%s" % mascot_id)


func _on_score_changed(score: int, streak: int, mult: float) -> void:
	_score_lbl.text = "%d" % score
	var m_str := ("x%.1f" % mult) if fmod(mult, 1.0) > 0.01 else ("x%d" % int(mult))
	_combo_lbl.text = "%s" % m_str


func _on_altitude_changed(alt: float) -> void:
	_alt_last = alt
	var clamped := clampf(alt, 0.0, 1.0)
	var top_y := 8.0
	var bot_y := top_y + _alt_track_h
	var marker_y := lerpf(bot_y - 32.0, top_y - 4.0, clamped)
	_alt_marker.position.y = marker_y
	_alt_fill.position.y = marker_y + 16.0
	_alt_fill.size.y = maxf(4.0, bot_y - (marker_y + 16.0))
	_alt_fill.color = UiKit.PINK if clamped > 0.8 else (UiKit.AMBER if clamped > 0.55 else UiKit.GREEN)


func _toggle_pause() -> void:
	var paused := not get_tree().paused
	get_tree().paused = paused
	_pause_overlay.visible = paused


func _clear_prompt() -> void:
	for c in _prompt_row.get_children():
		c.queue_free()


func _clear_hint() -> void:
	for c in _hint_box.get_children():
		_hint_box.remove_child(c)
		c.queue_free()
