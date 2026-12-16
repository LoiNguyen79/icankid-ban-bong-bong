extends Control
## Màn chính, chọn bé, thêm bé, chọn bài.

const LEVELS := ["Lớp 1–2", "Lớp 3–5"]

var _page: Control
var _mascot := "fox"
var _on_main := false
var _new_level := 1


func _ready() -> void:
	Assets.play_music()
	if Session.profile_id.is_empty() and not SaveStore.profiles().is_empty():
		var last := SaveStore.profile(SaveStore.last_profile)
		_choose(last if not last.is_empty() else SaveStore.profiles()[0])
	_show_main()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _on_main or SaveStore.profiles().is_empty():
			get_tree().quit()
		else:
			_show_main()


func _choose(profile: Dictionary) -> void:
	Session.profile_id = profile["id"]
	Session.level = profile["level"]
	SaveStore.choose(profile["id"])


func _new_page(dim: float) -> VBoxContainer:
	if _page:
		_page.queue_free()
	_on_main = false
	_page = Control.new()
	add_child(_page)
	return Kit.backdrop(_page, "bg-home", dim)


func _pack() -> Dictionary:
	for pack: Dictionary in PackLoader.list_packs():
		if pack["id"] == Session.pack_id:
			return pack
	return {}


func _pack_place(pack: Dictionary) -> String:
	return "Bài mẫu" if int(pack["grade"]) == 0 else "Lớp %d · Unit %d" % [pack["grade"], pack["unit"]]


func _show_main() -> void:
	if SaveStore.profiles().is_empty():
		_show_new_profile()
		return
	var column := _new_page(0.0)
	_on_main = true
	column.add_theme_constant_override("separation", 14)
	column.add_child(Kit.picture(Assets.icon("logo"), Vector2(190, 66)))
	column.add_child(Kit.picture(Assets.theme_texture("title"), Vector2(600, 250)))
	var dock := Control.new()
	dock.custom_minimum_size = Vector2(640, 420)
	dock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(dock)
	var boat := Kit.picture(Assets.theme_texture("boat-all"), Vector2(640, 420))
	dock.add_child(boat)
	boat.size = Vector2(640, 420)
	var bob := boat.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	bob.tween_property(boat, "position:y", -10.0, 1.4)
	bob.tween_property(boat, "position:y", 8.0, 1.4)

	var profile := SaveStore.profile(Session.profile_id)
	var who := HBoxContainer.new()
	who.alignment = BoxContainer.ALIGNMENT_CENTER
	who.add_theme_constant_override("separation", 14)
	who.add_child(Kit.avatar(profile["mascot"], 68))
	who.add_child(Kit.nick(profile["nick"], 34, 170))
	var best: Dictionary = profile["best"].get("%s|%d" % [Session.pack_id, Session.level], {})
	who.add_child(Kit.stars(best.get("stars", 0), 40))
	column.add_child(Kit.centered(Kit.card(who, _show_profiles, Vector2(430, 98))))

	var pack := _pack()
	var lesson := HBoxContainer.new()
	lesson.alignment = BoxContainer.ALIGNMENT_CENTER
	lesson.add_theme_constant_override("separation", 16)
	lesson.add_child(Kit.icon("book", 60))
	lesson.add_child(Kit.label("%s · %s" % [pack.get("title_vi", ""), LEVELS[Session.level - 1]], 34, Kit.INK))
	column.add_child(Kit.centered(Kit.card(lesson, _show_lessons, Vector2(560, 98))))

	var play := Kit.button("Chơi", Kit.GREEN, Router.go.bind("run"), 60, "play")
	play.custom_minimum_size = Vector2(430, 128)
	column.add_child(Kit.centered(play))
	var rank := Kit.button("Xếp hạng", Kit.PINK, Router.go.bind("ranking"), 34, "trophy")
	rank.custom_minimum_size = Vector2(310, 88)
	column.add_child(Kit.centered(rank))


func _show_profiles() -> void:
	var column := _new_page(0.55)
	column.add_child(Kit.label("Ai đang chơi?", 54, Kit.YELLOW))
	for profile: Dictionary in SaveStore.profiles():
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 20)
		line.add_child(Kit.avatar(profile["mascot"], 84))
		line.add_child(Kit.nick(profile["nick"], 38, 340))
		column.add_child(Kit.card(line, func() -> void:
			_choose(profile)
			_show_main(), Vector2(500, 116), profile["id"] == Session.profile_id))
	if SaveStore.profiles().size() < 4:
		column.add_child(Kit.centered(Kit.button("Thêm bé", Kit.GREEN, _show_new_profile, 34, "plus")))
	column.add_child(Kit.centered(Kit.button("Về màn chính", Kit.BLUE, _show_main, 30, "home")))


func _show_new_profile() -> void:
	var column := _new_page(0.55)
	column.add_child(Kit.label("Tên của bé là gì?", 50, Kit.YELLOW))
	column.add_child(Kit.label("Dùng biệt danh, không cần tên thật", 26))
	var nick := LineEdit.new()
	nick.max_length = 12
	nick.placeholder_text = "Biệt danh"
	nick.alignment = HORIZONTAL_ALIGNMENT_CENTER
	nick.custom_minimum_size = Vector2(460, 92)
	nick.add_theme_font_size_override("font_size", 38)
	nick.add_theme_color_override("font_color", Kit.INK)
	nick.add_theme_color_override("caret_color", Kit.INK)
	nick.add_theme_color_override("font_placeholder_color", Color(Kit.INK, 0.45))
	nick.add_theme_stylebox_override("normal", Kit.paper())
	nick.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	column.add_child(Kit.centered(nick))
	column.add_child(Kit.label("Chọn bạn đồng hành", 34, Kit.YELLOW))
	var choices := HBoxContainer.new()
	choices.alignment = BoxContainer.ALIGNMENT_CENTER
	choices.add_theme_constant_override("separation", 10)
	column.add_child(choices)
	_fill_mascots(choices)
	column.add_child(Kit.label("Bé học lớp mấy?", 34, Kit.YELLOW))
	var levels := Kit.row(column)
	_new_level = Session.level
	_fill_levels(levels, _new_level, func(level: int) -> void: _new_level = level)
	var done := Kit.button("Xong", Kit.GREEN, func() -> void:
		_choose(SaveStore.profile(SaveStore.add_profile(nick.text, _mascot, _new_level)))
		_show_main(), 44, "play")
	done.custom_minimum_size = Vector2(300, 104)
	column.add_child(Kit.centered(done))
	if not SaveStore.profiles().is_empty():
		column.add_child(Kit.centered(Kit.button("Quay lại", Kit.BLUE, _show_profiles, 28)))


func _fill_mascots(parent: Control) -> void:
	for child in parent.get_children():
		child.queue_free()
	for id in Kit.MASCOTS:
		parent.add_child(Kit.card(Kit.avatar(id, 90), func() -> void:
			_mascot = id
			_fill_mascots(parent), Vector2(124, 130), id == _mascot))


func _fill_levels(parent: Control, current: int, picked: Callable) -> void:
	for child in parent.get_children():
		child.queue_free()
	for level: int in [1, 2]:
		parent.add_child(Kit.card(Kit.label(LEVELS[level - 1], 34, Kit.INK), func() -> void:
			picked.call(level)
			_fill_levels(parent, level, picked), Vector2(240, 100), level == current))


func _show_lessons() -> void:
	var column := _new_page(0.55)
	column.add_child(Kit.label("Chọn bài", 54, Kit.YELLOW))
	_fill_levels(Kit.row(column), Session.level, func(level: int) -> void:
		Session.level = level
		SaveStore.set_level(Session.profile_id, level))
	for pack: Dictionary in PackLoader.list_packs():
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 20)
		line.add_child(Kit.icon("book", 76))
		var words := VBoxContainer.new()
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		words.add_theme_constant_override("separation", -8)
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for part: Array in [[pack["title_vi"], 36], [_pack_place(pack) + " · 10 từ", 26]]:
			var text := Kit.label(part[0], part[1], Kit.INK)
			text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			words.add_child(text)
		line.add_child(words)
		column.add_child(Kit.card(line, func() -> void:
			Session.pack_id = pack["id"]
			_show_main(), Vector2(560, 126), pack["id"] == Session.pack_id))
	column.add_child(Kit.centered(Kit.button("Về màn chính", Kit.BLUE, _show_main, 30, "home")))
