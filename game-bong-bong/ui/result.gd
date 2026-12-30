extends Control
## Màn hình kết quả sau khi hoàn thành 4 vòng giải cứu mascot + danh sách từ cần ôn có nút nghe lại.

var _card: PanelContainer
var _hippo: Control
var _fox: Control


func _ready() -> void:
	get_viewport().snap_2d_transforms_to_pixel = true  # chữ bám lưới điểm ảnh cho nét
	var res := Router.last_result
	_build_ui(res)
	_apply_responsive_layout()
	Session.layout_changed.connect(func(_p: bool, _s: Vector2) -> void: _apply_responsive_layout())


func _build_ui(res: Dictionary) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(SkyBg.new())

	_hippo = Mascot.create("hippo_happy", 170)
	add_child(_hippo)
	_fox = Mascot.create("fox_happy", 165)
	add_child(_fox)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(640, 560)
	var paper := UiKit.TET_PAPER if Session.is_tet else Color.WHITE
	var rim := UiKit.TET_GOLD if Session.is_tet else Color("#E3F2FD")
	var sb := UiKit.pill_box(paper, 28, rim, 3, 6)
	sb.content_margin_left = 28
	sb.content_margin_right = 28
	sb.content_margin_top = 18
	sb.content_margin_bottom = 24
	_card.add_theme_stylebox_override("panel", sb)
	center.add_child(_card)

	var body := VBoxContainer.new()
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", 14)
	_card.add_child(body)
	body.add_child(UiKit.make_accent_bar(UiKit.TET_RED if Session.is_tet else UiKit.PINK, 130.0, 6.0))

	var title := UiKit.make_label("HOÀN THÀNH GIẢI CỨU!", 34, UiKit.NAVY, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(title)

	# 3 Ngôi sao
	var star_row := HBoxContainer.new()
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	star_row.add_theme_constant_override("separation", 18)
	var stars := int(res.get("stars", 0))
	for i in 3:
		var st := TextureRect.new()
		st.texture = Assets.icon("star" if i < stars else "star-empty")
		st.custom_minimum_size = Vector2(72, 72)
		st.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star_row.add_child(st)
	body.add_child(star_row)

	var correct := int(res.get("correct", 0))
	var total := int(res.get("total", 0))
	var score_lbl := UiKit.make_label("Điểm số: %d  ·  Đúng: %d/%d  ·  Cứu: %d mascot" % [
		int(res.get("score", 0)), correct, total, int(res.get("rescued", 0))
	], 21, UiKit.DARK_NAVY, true)
	score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(score_lbl)

	if bool(res.get("is_best", false)):
		var rec := UiKit.make_label("KỶ LỤC MỚI CỦA BÉ!", 20, UiKit.PINK, true)
		rec.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		body.add_child(rec)

	# Danh sách từ cần ôn
	var weak: Array = res.get("weak", [])
	var pack := PackLoader.load_pack(str(res.get("pack_id", Session.pack_id)))
	var items_map := {}
	for raw: Variant in pack.get("items", []):
		if raw is Dictionary:
			items_map[str((raw as Dictionary).get("id", ""))] = raw

	for q: Variant in pack.get("questions", []):
		items_map[str(q["item"]["id"])] = q["item"]

	if not weak.is_empty() or (total > 0 and correct == total):
		var weak_lbl := UiKit.make_label("Từ bé cần ôn thêm (bấm loa để nghe lại):" if not weak.is_empty() else "Tuyệt vời! Bé bắn chính xác tất cả các từ!", 19, UiKit.NAVY, true)
		weak_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		weak_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(weak_lbl)

	if not weak.is_empty():
		var flow := HFlowContainer.new()
		flow.alignment = FlowContainer.ALIGNMENT_CENTER
		flow.add_theme_constant_override("h_separation", 10)
		flow.add_theme_constant_override("v_separation", 8)
		for wid: Variant in weak.slice(0, 6):
			var it: Dictionary = items_map.get(str(wid), {"text": str(wid), "vi": "", "audio": str(wid)})
			var vi := str(it.get("vi", ""))
			var chip := UiKit.make_button(str(it.get("text", "")) + ("" if vi.is_empty() else " (%s)" % vi), UiKit.SOFT_BLUE, UiKit.DARK_NAVY, 17, 18, 2)
			chip.icon = Assets.icon("speaker")
			chip.expand_icon = true
			chip.pressed.connect(func() -> void: Assets.speak(it))
			flow.add_child(chip)
		body.add_child(flow)

	# Nút hành động
	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 12)
	var replay := UiKit.make_button("Chơi lại", UiKit.TET_RED if Session.is_tet else UiKit.GREEN, Color.WHITE, 21, 24, 5)
	replay.pressed.connect(func() -> void: Router.go("run"))
	var rank := UiKit.make_button("Xếp hạng", UiKit.PINK, Color.WHITE, 21, 24, 5)
	rank.pressed.connect(func() -> void: Router.go("ranking"))
	var home := UiKit.make_button("Màn chính", UiKit.AMBER, UiKit.DARK_NAVY, 21, 24, 5)
	home.pressed.connect(func() -> void: Router.go("home"))
	btn_row.add_child(replay)
	btn_row.add_child(rank)
	btn_row.add_child(home)
	body.add_child(btn_row)
	UiKit.add_tet_frame_flowers(_card)


func _apply_responsive_layout() -> void:
	var vp := get_viewport_rect().size
	var portrait := vp.y > vp.x
	_hippo.visible = not portrait
	_fox.visible = not portrait
	if not portrait:
		_hippo.position = Vector2(90, 420)
		_fox.position = Vector2(vp.x - 270.0, 430)
	var cw := minf(vp.x - 48.0, 640.0)
	_card.custom_minimum_size = Vector2(cw, 540.0 if portrait else 560.0)
