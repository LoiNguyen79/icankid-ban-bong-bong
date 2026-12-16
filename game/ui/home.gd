extends Control
## Màn mở đầu tạm: chọn bé, mức độ, bài rồi chơi.

var _column: VBoxContainer
var _mascot := "fox"


func _ready() -> void:
	_column = Kit.backdrop(self)
	if Session.profile_id.is_empty() and not SaveStore.profiles().is_empty():
		_choose(SaveStore.profiles()[0])
	_build()


func _choose(profile: Dictionary) -> void:
	Session.profile_id = profile["id"]
	Session.level = profile["level"]


func _clear() -> void:
	for child in _column.get_children():
		_column.remove_child(child)
		child.queue_free()


func _build() -> void:
	if SaveStore.profiles().is_empty():
		_build_new_profile()
		return
	_clear()
	_column.add_child(Kit.label("Chuyến Xe Năm Mới", 64, Kit.YELLOW))
	_column.add_child(Kit.label("Bản chơi thử", 26))
	var people := HFlowContainer.new()
	people.alignment = FlowContainer.ALIGNMENT_CENTER
	people.add_theme_constant_override("h_separation", 12)
	people.add_theme_constant_override("v_separation", 12)
	people.custom_minimum_size.x = 640
	_column.add_child(people)
	for profile: Dictionary in SaveStore.profiles():
		var active: bool = profile["id"] == Session.profile_id
		people.add_child(Kit.button("%s %s" % [Kit.MASCOTS.get(profile["mascot"], "🙂"), profile["nick"]],
			Kit.YELLOW if active else Kit.BLUE, func() -> void:
				_choose(profile)
				_build()))
	if SaveStore.profiles().size() < 4:
		people.add_child(Kit.button("+ Thêm bé", Kit.BLUE, _build_new_profile))
	var levels := Kit.row(_column)
	for level: int in [1, 2]:
		levels.add_child(Kit.button(["Lớp 1–2", "Lớp 3–5"][level - 1],
			Kit.YELLOW if Session.level == level else Kit.BLUE, func() -> void:
				Session.level = level
				_build()))
	var packs := Kit.row(_column)
	for pack: Dictionary in PackLoader.list_packs():
		packs.add_child(Kit.button("%s · %s" % [pack["title"], pack["title_vi"]],
			Kit.YELLOW if Session.pack_id == pack["id"] else Kit.BLUE, func() -> void:
				Session.pack_id = pack["id"]
				_build()))
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 16)
	_column.add_child(actions)
	actions.add_child(Kit.button("▶  Chơi", Kit.GREEN, Router.go.bind("run"), 44))
	actions.add_child(Kit.button("🏆  Xếp hạng", Kit.PINK, Router.go.bind("ranking"), 34))


func _build_new_profile() -> void:
	_clear()
	_column.add_child(Kit.label("Tên của bé là gì?", 48, Kit.YELLOW))
	_column.add_child(Kit.label("Dùng biệt danh, không cần tên thật", 24))
	var nick := LineEdit.new()
	nick.max_length = 12
	nick.placeholder_text = "Biệt danh"
	nick.alignment = HORIZONTAL_ALIGNMENT_CENTER
	nick.custom_minimum_size = Vector2(420, 76)
	nick.add_theme_font_size_override("font_size", 34)
	_column.add_child(nick)
	var mascots := Kit.row(_column)
	var group := ButtonGroup.new()
	for id: String in Kit.MASCOTS:
		var choice := Kit.button(Kit.MASCOTS[id], Kit.BLUE, func() -> void: _mascot = id, 48)
		choice.toggle_mode = true
		choice.button_group = group
		choice.button_pressed = id == _mascot
		choice.add_theme_stylebox_override("pressed", Kit.box(Kit.YELLOW))
		choice.add_theme_stylebox_override("hover_pressed", Kit.box(Kit.YELLOW))
		mascots.add_child(choice)
	_column.add_child(Kit.button("Xong", Kit.GREEN, func() -> void:
		_choose(SaveStore.profile(SaveStore.add_profile(nick.text, _mascot, Session.level)))
		_build(), 36))
