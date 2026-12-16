extends CanvasLayer
## Giao diện trong lúc chơi: câu hỏi, điểm, tạm dừng.

signal skip_pressed
signal quit_pressed

const STAGE_NAMES := {
	Balance.Stage.INTRO: "Sẵn sàng!", Balance.Stage.LEARN: "Làm quen từ mới",
	Balance.Stage.LISTEN: "Vườn hoa đào: nghe và chọn hình",
	Balance.Stage.READ: "Phố đèn lồng: nhìn hình, chọn chữ",
	Balance.Stage.SPELL: "Đêm pháo hoa: ghép từ",
	Balance.Stage.MIX: "Khỉ tráo lì xì: nhanh lên!", Balance.Stage.OUTRO: "Về đích!",
}

var _root := Control.new()
var _score := Kit.label("0", 40, Kit.YELLOW)
var _streak := Kit.label("", 26)
var _stage := Kit.label("", 24)
var _prompt := HBoxContainer.new()
var _skip: Button
var _pause: Control
var _question: Question


func _ready() -> void:
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var left := VBoxContainer.new()
	left.position = Vector2(28, 16)
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_streak.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	left.add_child(_score)
	left.add_child(_streak)
	_root.add_child(left)

	var top := VBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	top.grow_horizontal = Control.GROW_DIRECTION_BOTH
	top.offset_top = 124
	top.add_child(_stage)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Kit.box(Kit.CREAM))
	panel.custom_minimum_size = Vector2(660, 132)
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
	right.offset_top = 16
	_skip = Kit.button("Bỏ qua", Kit.BLUE, skip_pressed.emit, 24)
	right.add_child(_skip)
	right.add_child(Kit.button("II", Kit.BLUE, pause, 30))

	Events.score_changed.connect(_on_score)
	Events.stage_started.connect(_on_stage)
	Events.question_shown.connect(_on_question)


func _on_score(score: int, streak: int, multiplier: int) -> void:
	_score.text = "%d điểm" % score
	_streak.text = "🔥 %d liên tiếp  x%d" % [streak, multiplier] if streak >= 2 else ""


func _on_stage(stage: int) -> void:
	_stage.text = STAGE_NAMES[stage]
	_skip.visible = stage <= Balance.Stage.LEARN
	if stage == Balance.Stage.INTRO:
		_say([Kit.label("🦉", 60), Kit.label(
			"Vuốt trái, phải hoặc chạm vào làn\nđể lái thuyền vào bao lì xì đúng!", 26, Kit.INK)])


func _on_question(question: Question) -> void:
	_question = question
	_say(_prompt_for(question, -1, ""))


func show_word(item: Dictionary) -> Control:
	_say([Kit.label("🔊", 40), Kit.label(item["text"], 46, Kit.BLUE)])
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", Kit.box(Kit.CREAM, 36))
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column := VBoxContainer.new()
	card.add_child(column)
	column.add_child(Placeholder.picture(item, 300))
	column.add_child(Kit.label(item["text"], 48, Kit.BLUE))
	column.add_child(Kit.label(item["vi"], 28, Kit.INK))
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
	var mark := "✅" if correct else "👉"
	_say(_prompt_for(question, step + 1, mark) if question.is_building()
		else [Kit.label(mark, 44), Placeholder.picture(question.item, 84), Kit.label(question.item["text"], 42, Kit.BLUE)])


func show_finish() -> void:
	_say([Kit.label("🦛👏", 56), Kit.label("Về đích rồi!\nChúc mừng năm mới!", 30, Kit.INK)])


func pause() -> void:
	if is_instance_valid(_pause):
		return
	get_tree().paused = true
	_pause = Control.new()
	_pause.process_mode = Node.PROCESS_MODE_ALWAYS
	_root.add_child(_pause)
	var column := Kit.backdrop(_pause)
	column.add_child(Kit.label("Tạm dừng", 56, Kit.YELLOW))
	column.add_child(Kit.button("▶  Chơi tiếp", Kit.GREEN, func() -> void:
		get_tree().paused = false
		_pause.queue_free(), 36))
	column.add_child(Kit.button("Về màn chính", Kit.BLUE, quit_pressed.emit, 28))


func _say(parts: Array) -> void:
	for child in _prompt.get_children():
		child.queue_free()
	for part: Control in parts:
		_prompt.add_child(part)


## filled_steps: số ô bé đã đi qua, -1 là chưa bắt đầu.
func _prompt_for(question: Question, filled_steps: int, mark: String) -> Array:
	var speaker := Kit.button("🔊", Kit.YELLOW, Assets.speak.bind(question.item), 36)
	match question.kind:
		Question.Kind.LISTEN_PICTURE:
			# Máy không có giọng đọc thì hiện chữ, để câu hỏi vẫn trả lời được.
			var hint: String = "Nghe và chọn hình" if Assets.has_voice(question.item) else question.item["text"]
			return [speaker, Kit.label(hint, 36, Kit.BLUE)]
		Question.Kind.PICTURE_TEXT:
			return [Placeholder.picture(question.item, 90), Kit.label("Chọn chữ đúng", 30, Kit.INK)]
	var shown: Array[String] = []
	for i in question.tokens.size():
		var blank := question.blanks.find(i)
		shown.append(question.tokens[i] if blank < 0 or blank < filled_steps else "_")
	var parts: Array = [speaker, Placeholder.picture(question.item, 84), Kit.label(" ".join(shown), 46, Kit.BLUE)]
	if mark:
		parts.push_front(Kit.label(mark, 40))
	return parts
