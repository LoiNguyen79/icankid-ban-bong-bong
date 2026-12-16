extends Node2D
## Màn chơi: nối nhịp của StageRunner với hình ảnh và thao tác của bé.

## Lì xì hiện ra ngay dưới khung câu hỏi rồi bay xuống thuyền.
const GATE_START_Y := 420.0
const BOAT_FROM_BOTTOM := 170.0
const SWIPE := 45.0
const TAP_MS := 700

var _gates: Array[Gate] = []
var _candies := {}
var _movers: Array[Dictionary] = []
var _lane_xs: Array[float] = []
var _items := {}
var _card: Control
## Lớp hiệu ứng, nằm trên thuyền và lì xì, dưới khung câu hỏi.
var _effects := Node2D.new()
## Ngón đang chạm: chỉ số -> vị trí đầu, lúc chạm, đã vuốt chưa.
var _fingers := {}
var _gate_start_y := GATE_START_Y

@onready var _runner: StageRunner = $Runner
@onready var _sky: NightSky = $Sky
@onready var _boat: Boat = $Boat
@onready var _world: Node2D = $World
@onready var _hud: CanvasLayer = $Hud


func _ready() -> void:
	_gate_start_y += Kit.safe_top(self)
	add_child(_effects)
	var pack := PackLoader.load_pack(Session.pack_id)
	if pack.is_empty():
		Router.go("home")
		return
	for item: Dictionary in pack["items"]:
		_items[item["id"]] = item
	Events.stage_started.connect(_on_stage_started)
	Events.question_shown.connect(_on_question_shown)
	Events.question_answered.connect(_on_answered)
	_runner.learn_shown.connect(_on_learn_shown)
	_runner.step_started.connect(_on_step_started)
	_runner.step_resolved.connect(_on_step_resolved)
	_runner.candy_spawned.connect(_on_candy_spawned)
	_runner.candy_passed.connect(_on_candy_passed)
	_runner.outro_started.connect(_on_outro)
	_hud.skip_pressed.connect(_skip)
	_hud.quit_pressed.connect(Router.go.bind("home"))
	var weak: Dictionary = SaveStore.profile(Session.profile_id).get("weak", {})
	_runner.start(pack, Session.level, weak)
	get_viewport().size_changed.connect(_layout)
	_layout()


func _process(delta: float) -> void:
	_runner.advance(delta)
	for mover in _movers.duplicate():
		if not is_instance_valid(mover["node"]):
			_movers.erase(mover)
			continue
		mover["node"].position.y += mover["speed"] * delta


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if is_node_ready() and _runner.running and _runner.stage < Balance.Stage.OUTRO:
			_hud.pause()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left"):
		_set_lane(_runner.lane - 1)
	elif event.is_action_pressed("ui_right"):
		_set_lane(_runner.lane + 1)
	elif event is InputEventScreenTouch:
		if event.pressed:
			_fingers[event.index] = {"x": event.position.x, "at": Time.get_ticks_msec(), "done": false}
		else:
			var finger: Dictionary = _fingers.get(event.index, {"done": true})
			_fingers.erase(event.index)
			# Ngón tựa lâu trên màn (tay cầm máy) nhấc ra thì không tính là chạm.
			if not finger["done"] and Time.get_ticks_msec() - finger["at"] < TAP_MS:
				_set_lane(_nearest_lane(event.position.x))
	elif event is InputEventScreenDrag and _fingers.has(event.index):
		var finger: Dictionary = _fingers[event.index]
		var moved: float = event.position.x - finger["x"]
		# Mỗi lần vuốt chỉ đổi một làn, dù bé vuốt dài.
		if not finger["done"] and absf(moved) >= SWIPE:
			finger["done"] = true
			_set_lane(_runner.lane + (1 if moved > 0 else -1))


func _set_lane(lane: int) -> void:
	_runner.lane = clampi(lane, 0, _runner.lanes - 1)
	_boat.move_to_x(_lane_xs[_runner.lane])


func _nearest_lane(x: float) -> int:
	var best := 0
	for i in _lane_xs.size():
		if absf(_lane_xs[i] - x) < absf(_lane_xs[best] - x):
			best = i
	return best


func _layout() -> void:
	var view := get_viewport_rect().size
	# Máy tính bảng rộng hơn thì các cột vẫn gom ở giữa, vừa tầm ngón tay.
	var road := minf(view.x, 820.0)
	_lane_xs.clear()
	for i in _runner.lanes:
		_lane_xs.append(view.x / 2 + road * ((i + 0.5) / _runner.lanes - 0.5))
	_sky.lane_xs = _lane_xs
	_boat.position = Vector2(_lane_xs[_runner.lane], _boat_y())


func _spawn(node: Node2D, lane: int, travel: float) -> void:
	node.position = Vector2(_lane_xs[lane], _gate_start_y)
	_world.add_child(node)
	_movers.append({"node": node, "speed": _speed(travel)})


func _boat_y() -> float:
	return get_viewport_rect().size.y - BOAT_FROM_BOTTOM


func _speed(travel: float) -> float:
	return (_boat_y() - _gate_start_y) / travel


func _on_stage_started(stage: int) -> void:
	_clear_card()
	_sky.show_stage(stage)


func _on_learn_shown(item: Dictionary, _seconds: float) -> void:
	_clear_card()
	_card = _hud.show_word(item)
	Assets.speak(item)


func _on_question_shown(question: Question) -> void:
	if question.kind == Question.Kind.LISTEN_PICTURE or question.is_building():
		Assets.speak(question.item, true)


func _on_step_started(question: Question, step: int, travel: float) -> void:
	_gates.clear()
	var choices: Array = question.steps[step]["choices"]
	for lane in choices.size():
		var gate := Gate.new()
		gate.setup(_gate_content(question, choices[lane]), choices.size())
		_spawn(gate, lane, travel)
		_gates.append(gate)
	_hud.show_step(question, step)


func _gate_content(question: Question, choice: String) -> Control:
	match question.kind:
		Question.Kind.LISTEN_PICTURE:
			return Placeholder.picture(_items[choice], 110)
		Question.Kind.PICTURE_TEXT:
			return _word(_items[choice]["text"])
		Question.Kind.SPELL_LETTERS:
			return Placeholder.text(choice, 84)
	return _word(choice)


## Chữ trong bao lì xì: nhiều nhất hai dòng, thu nhỏ vừa ô kem.
func _word(text: String) -> Label:
	var words := text.split(" ")
	if words.size() > 2:
		var half := ceili(words.size() / 2.0)
		words = PackedStringArray([" ".join(words.slice(0, half)), " ".join(words.slice(half))])
	var longest := 0
	for word in words:
		longest = maxi(longest, word.length())
	var room := Gate.size_for(_runner.lanes) * Gate.PAPER.size
	var size := minf(52.0, minf(room.x / (longest * 0.56), room.y / (words.size() * 1.15)))
	var label := Placeholder.text("\n".join(words), int(size))
	label.add_theme_constant_override("line_spacing", -int(size * 0.65))
	return label


func _on_step_resolved(question: Question, step: int, lane: int, correct: bool) -> void:
	var answer: int = question.steps[step]["answer_index"]
	for i in _gates.size():
		_movers = _movers.filter(func(m: Dictionary) -> bool: return m["node"] != _gates[i])
		_gates[i].mark(i == answer)
	_gates.clear()
	_boat.react(correct)
	if correct:
		_celebrate(Vector2(_lane_xs[answer], _boat_y() - 30))
	else:
		Assets.sfx("wrong")
	_hud.show_answer(question, step, correct)
	if step == question.steps.size() - 1 and (question.kind != Question.Kind.LISTEN_PICTURE or not correct):
		Assets.speak(question.item)


## Ánh sáng, sao và cánh hoa bung ra ở bao lì xì đúng. Chuỗi càng dài tiếng càng cao, sao càng nhiều.
func _celebrate(at: Vector2) -> void:
	var heat := Balance.multiplier(ScoreKeeper.streak + 1) - 1
	Assets.sfx("correct", 1.0 + heat * 0.06)
	Fx.flash(_effects, at, 620.0)
	Fx.burst(_effects, "big-star", at, 9 + heat * 4, 62.0, 620.0)
	Fx.burst(_effects, "sparkle", at, 12, 46.0, 460.0, 0.65)
	Fx.burst(_effects, "petal", at, 8, 40.0, 380.0, 0.9)


func _on_answered(_question: Question, correct: bool) -> void:
	if correct:
		var gained := Balance.POINTS_CORRECT * Balance.multiplier(ScoreKeeper.streak)
		Fx.points(_effects, "+%d" % gained, Vector2(_boat.position.x, _boat_y() - 190))


func _on_candy_spawned(id: int, lane: int, travel: float) -> void:
	var candy := Candy.new()
	var speed: float = _movers.back()["speed"]
	candy.position = Vector2(_lane_xs[lane], _boat_y() - speed * travel)
	_world.add_child(candy)
	_movers.append({"node": candy, "speed": speed})
	_candies[id] = candy


func _on_candy_passed(id: int, collected: bool) -> void:
	var candy: Candy = _candies[id]
	_candies.erase(id)
	_movers = _movers.filter(func(m: Dictionary) -> bool: return m["node"] != candy)
	candy.pass_by(collected)
	if collected:
		Assets.sfx("candy")


func _skip() -> void:
	_runner.skip()
	_clear_card()


func _on_outro() -> void:
	_hud.show_finish()
	Assets.sfx("finish")
	await get_tree().create_timer(5.0, false).timeout
	Router.go("result")


func _clear_card() -> void:
	if is_instance_valid(_card):
		_card.queue_free()
