extends CanvasLayer
## Giao diện trong lúc chơi: câu hỏi, điểm, tạm dừng.

signal skip_pressed
signal quit_pressed

const STAGE_NAMES := {
	Balance.Stage.INTRO: "Sẵn sàng!", Balance.Stage.LEARN: "Làm quen từ mới",
	Balance.Stage.LISTEN: "Vườn hoa đào", Balance.Stage.READ: "Phố đèn lồng",
	Balance.Stage.SPELL: "Đêm pháo hoa", Balance.Stage.MIX: "Khỉ tráo lì xì", Balance.Stage.OUTRO: "Về đích!",
}

var _root := Control.new()
var _score := Kit.label("0", 48, Kit.YELLOW)
var _streak := Kit.label("", 32)
var _fire := Kit.icon("fire", 42)
var _stage := Kit.label("", 30)
var _monkey := Kit.avatar("monkey", 62)
var _prompt := HBoxContainer.new()
var _panel := PanelContainer.new()
var _skip: Button
var _pause: Control
var _question: Question


func _ready() -> void:
	var safe := Kit.safe_top(self)
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var left := VBoxContainer.new()
	left.position = Vector2(24, 12 + safe)
	left.add_theme_constant_override("separation", -8)
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(left)
	for part: Array in [[Kit.icon("star", 58), _score], [_fire, _streak]]:
		var line := Kit.row(left, 8)
		line.alignment = BoxContainer.ALIGNMENT_BEGIN
		line.add_child(part[0])
		line.add_child(part[1])
	_fire.visible = false

	var top := VBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	top.grow_horizontal = Control.GROW_DIRECTION_BOTH
	top.offset_top = 142 + safe
	var panel := _panel
	panel.add_theme_stylebox_override("panel", Kit.paper())
	panel.custom_minimum_size = Vector2(664, 148)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt.alignment = BoxContainer.ALIGNMENT_CENTER
	_prompt.add_theme_constant_override("separation", 18)
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_prompt)
	top.add_child(panel)

	var right := Kit.row(_root)
	right.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	right.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	right.offset_right = -24
	right.offset_top = 16 + safe
	_skip = Kit.button("Bỏ qua", Kit.BLUE, skip_pressed.emit, 26)
	right.add_child(_skip)
	var stop := Kit.button("", Kit.BLUE, pause, 40, "pause")
	stop.custom_minimum_size = Vector2(96, 96)
	right.add_child(stop)

	var title := Kit.row(_root, 8)
	title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	title.grow_horizontal = Control.GROW_DIRECTION_BOTH
	title.offset_top = 74 + safe
	title.add_child(_monkey)
	title.add_child(_stage)

	Events.score_changed.connect(_on_score)
	Events.stage_started.connect(_on_stage)
	Events.question_shown.connect(_on_question)


func _on_score(score: int, _streak_count: int, multiplier: int) -> void:
	if score > int(_score.text):
		Fx.bounce(_score, 1.3)
	_score.text = str(score)
	_fire.visible = multiplier > 1
	_streak.text = "x%d" % multiplier if multiplier > 1 else ""


func _on_stage(stage: int) -> void:
	_stage.text = STAGE_NAMES[stage]
	_skip.visible = stage <= Balance.Stage.LEARN
	_stage.visible = stage > Balance.Stage.LEARN
	_monkey.visible = stage == Balance.Stage.MIX
	if stage == Balance.Stage.INTRO:
		_say([Mascot.create("owl", 108), Kit.label(
			"Vuốt hoặc chạm để lái thuyền\nvào bao lì xì đúng nhé!", 29, Kit.INK), Kit.icon("hand", 92)])


func _on_question(question: Question) -> void:
	_question = question
	_say(_prompt_for(question, -1, ""))


func show_word(item: Dictionary) -> Control:
	_say([Kit.icon("speaker", 84), Kit.label("Nghe và nhớ nhé!", 38, Kit.INK)])
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", Kit.paper(44))
	card.custom_minimum_size.x = 520
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column := VBoxContainer.new()
	card.add_child(column)
	column.add_theme_constant_override("separation", -4)
	column.add_child(Placeholder.picture(item, 370))
	column.add_child(Kit.label(item["text"], 60, Kit.BLUE))
	column.add_child(Kit.label(item["vi"], 34, Kit.INK))
	_root.add_child(card)
	card.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	card.grow_vertical = Control.GROW_DIRECTION_BOTH
	card.offset_top += 40
	card.offset_bottom += 40
	return card


func show_step(question: Question, step: int) -> void:
	if question.is_building():
		_say(_prompt_for(question, step, ""))


func show_answer(question: Question, step: int, correct: bool) -> void:
	var mark := "check" if correct else "next"
	if correct:
		Fx.bounce(_panel, 1.06)
	_say(_prompt_for(question, step + 1, mark) if question.is_building()
		else [_mark(mark), Placeholder.picture(question.item, 106), Kit.label(question.item["text"], 46, Kit.BLUE)])


func show_finish() -> void:
	_say([Mascot.create("hippo", 112), Kit.label("Về đích rồi!\nChúc mừng năm mới!", 34, Kit.INK)])


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_instance_valid(_pause):
			_resume()
		else:
			pause()


func _resume() -> void:
	get_tree().paused = false
	_pause.queue_free()
	_pause = null


func pause() -> void:
	if is_instance_valid(_pause):
		return
	get_tree().paused = true
	_pause = Control.new()
	_pause.process_mode = Node.PROCESS_MODE_ALWAYS
	_root.add_child(_pause)
	var column := Kit.backdrop(_pause, "", 0.78)
	column.add_child(Kit.centered(Mascot.create("fox", 260)))
	column.add_child(Kit.label("Tạm dừng", 56, Kit.YELLOW))
	column.add_child(Kit.button("Chơi tiếp", Kit.GREEN, _resume, 44, "play"))
	column.add_child(Kit.button("Về màn chính", Kit.BLUE, quit_pressed.emit, 32, "home"))


func _say(parts: Array) -> void:
	for child in _prompt.get_children():
		child.queue_free()
	for part: Control in parts:
		_prompt.add_child(part)


## filled_steps: số ô bé đã đi qua, -1 là chưa bắt đầu.
func _prompt_for(question: Question, filled_steps: int, mark: String) -> Array:
	var speaker := Button.new()
	speaker.flat = true
	speaker.focus_mode = Control.FOCUS_NONE
	speaker.icon = Assets.icon("speaker")
	speaker.add_theme_constant_override("icon_max_width", 92)
	speaker.custom_minimum_size = Vector2(108, 100)
	speaker.pressed.connect(Assets.speak.bind(question.item))
	match question.kind:
		Question.Kind.LISTEN_PICTURE:
			# Máy không có giọng đọc thì hiện chữ, để câu hỏi vẫn trả lời được.
			var hint: String = "Nghe và chọn hình" if Assets.has_voice(question.item) else question.item["text"]
			return [speaker, Kit.label(hint, 42, Kit.INK)]
		Question.Kind.PICTURE_TEXT:
			return [Placeholder.picture(question.item, 112), Kit.label("Chọn chữ đúng", 42, Kit.INK)]
	var shown: Array[String] = []
	for i in question.tokens.size():
		var blank := question.blanks.find(i)
		shown.append(question.tokens[i] if blank < 0 or blank < filled_steps else "_")
	var parts: Array = [speaker, Placeholder.picture(question.item, 100), Kit.label(" ".join(shown), 44, Kit.BLUE)]
	if mark:
		parts[0] = _mark(mark)
	return parts


## Dấu đúng, hoặc mũi tên chỉ đáp án khi bé chọn sai.
func _mark(icon_name: String) -> Control:
	var node := Kit.icon(icon_name, 76)
	if icon_name == "next":
		node.modulate = Kit.YELLOW
	return node
