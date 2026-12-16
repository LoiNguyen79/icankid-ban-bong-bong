class_name StageRunner
extends Node
## Nhịp của một lượt chơi: chặng, câu hỏi, cổng, kẹo. Không vẽ gì; run.gd lo phần hình.

signal intro_started(seconds: float)
signal learn_shown(item: Dictionary, seconds: float)
signal step_started(question: Question, step: int, travel: float)
signal step_resolved(question: Question, step: int, lane: int, correct: bool)
signal candy_spawned(id: int, lane: int, travel: float)
signal candy_passed(id: int, collected: bool)
signal outro_started

const FEEDBACK := 0.6
const MAX_TRAVEL := 5.5
const CANDY_WINDOW := Vector2(0.3, 0.65)

var stage := -1
var lane := 0
var lanes := 2
var elapsed := 0.0
var running := false

var _pack := {}
var _director: QuestionDirector
var _rng := RandomNumberGenerator.new()
var _queue: Array = []
var _left := 0.0
var _asked := 0
var _question_ok := true
var _candies: Array[Dictionary] = []
var _candy_id := 0


func start(pack: Dictionary, level: int, weak: Dictionary = {}, random_seed: int = -1) -> void:
	_pack = pack
	lanes = Balance.lanes(level)
	_director = QuestionDirector.new()
	_director.setup(pack, level, weak, random_seed)
	if random_seed >= 0:
		_rng.seed = random_seed
	running = true
	Events.run_started.emit(pack["id"], level)


func advance(delta: float) -> void:
	while running and delta > 0.0:
		if _left <= 0.0:
			_next_cue()
			continue
		# Cắt nhỏ theo mốc gần nhất để kẹo và cổng luôn xét đúng thứ tự.
		var part := minf(delta, _left)
		for candy in _candies:
			part = minf(part, candy["left"])
		delta -= part
		_left -= part
		elapsed += part
		_move_candies(part)


func can_skip() -> bool:
	return stage == Balance.Stage.INTRO or stage == Balance.Stage.LEARN


func skip() -> void:
	if can_skip():
		_queue.clear()
		_left = 0.0


func _next_cue() -> void:
	if _queue.is_empty():
		_plan()
	if not _queue.is_empty():
		var cue: Array = _queue.pop_front()
		_left = cue[0]
		if cue[1] is Callable:
			cue[1].call()


func _plan() -> void:
	if stage < 0 or _asked >= Balance.STAGE_QUESTIONS[stage]:
		stage += 1
		_asked = 0
		if stage > Balance.Stage.OUTRO:
			running = false
			return
		Events.stage_started.emit(stage)
	var seconds: float = Balance.STAGE_SECONDS[stage]
	match stage:
		Balance.Stage.INTRO:
			_queue.append([seconds, intro_started.emit.bind(seconds)])
		Balance.Stage.LEARN:
			var each: float = seconds / _pack["items"].size()
			for item: Dictionary in _pack["items"]:
				_queue.append([each, learn_shown.emit.bind(item, each)])
		Balance.Stage.OUTRO:
			_queue.append([seconds, _finish])
		_:
			_plan_question(seconds / Balance.STAGE_QUESTIONS[stage])


func _plan_question(seconds: float) -> void:
	var question := _director.next(stage)
	_asked += 1
	_question_ok = true
	var count := question.steps.size()
	var travel := minf(seconds / count - FEEDBACK, MAX_TRAVEL)
	var rest := seconds / count - FEEDBACK - travel
	_queue.append([0.0, Events.question_shown.emit.bind(question)])
	for step in count:
		if rest > 0.0:
			_queue.append([rest, null])
		_queue.append([travel, _start_step.bind(question, step, travel)])
		_queue.append([FEEDBACK, _resolve_step.bind(question, step)])


func _start_step(question: Question, step: int, travel: float) -> void:
	step_started.emit(question, step, travel)
	var total: int = Balance.STAGE_CANDIES_PER_QUESTION[stage]
	var count := question.steps.size()
	@warning_ignore("integer_division")
	var here := total / count + (1 if step < total % count else 0)
	var candy_lane := _rng.randi_range(0, lanes - 1)
	for i in here:
		var weight := (i + 0.5) / here
		var left := travel * lerpf(CANDY_WINDOW.x, CANDY_WINDOW.y, weight)
		_candy_id += 1
		_candies.append({"id": _candy_id, "lane": candy_lane, "left": left})
		candy_spawned.emit(_candy_id, candy_lane, left)


func _resolve_step(question: Question, step: int) -> void:
	var correct: bool = lane == question.steps[step]["answer_index"]
	_question_ok = _question_ok and correct
	step_resolved.emit(question, step, lane, correct)
	if step == question.steps.size() - 1:
		_director.report(question, _question_ok)
		Events.question_answered.emit(question, _question_ok)


func _move_candies(delta: float) -> void:
	for candy: Dictionary in _candies.duplicate():
		candy["left"] -= delta
		if candy["left"] <= 0.00001:
			_candies.erase(candy)
			var collected: bool = candy["lane"] == lane
			candy_passed.emit(candy["id"], collected)
			if collected:
				Events.candy_collected.emit()


func _finish() -> void:
	outro_started.emit()
	Events.run_finished.emit()
