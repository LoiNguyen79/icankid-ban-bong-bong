class_name QuestionDirector
extends RefCounted
## Chọn câu hỏi cho từng chặng, nhận kết quả đúng/sai để lặp lại từ sai.

const LETTERS := "abcdefghijklmnopqrstuvwxyz"
const MAX_SAME_LANE := 3

var _items: Array[Dictionary] = []
var _level := 1
var _weak: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _wrong: Dictionary = {}  # id -> số lần sai trong lượt này
var _last_id := ""
var _lane_last := -1
var _lane_run := 0
var _plans: Dictionary = {}  # stage -> kế hoạch của chặng


func setup(pack: Dictionary, level: int, weak: Dictionary = {}, random_seed: int = -1) -> QuestionDirector:
	_items.clear()
	for raw: Variant in pack.get("items", []):
		if raw is Dictionary:
			var item: Dictionary = raw
			_items.append(item)
	_level = level
	_weak = weak
	_wrong.clear()
	_plans.clear()
	_last_id = ""
	_lane_last = -1
	_lane_run = 0
	if random_seed >= 0:
		_rng.seed = random_seed
	else:
		_rng.randomize()
	return self


## Câu tiếp theo của chặng; null nếu chặng không có câu hỏi.
func next(stage: int) -> Question:
	var total: int = Balance.STAGE_QUESTIONS.get(stage, 0)
	if total == 0 or _items.is_empty():
		return null
	var plan: Dictionary = _plans.get(stage, {})
	if plan.is_empty() or int(plan["n"]) >= total:
		plan = _new_plan(stage, total)
		_plans[stage] = plan
	var n: int = plan["n"]
	var item: Dictionary
	if plan.has("queue"):
		var queue: Array = plan["queue"]
		item = queue[n % queue.size()]
	else:
		item = _pick_item(plan)
	var kinds: Array = plan["kinds"]
	var kind: Question.Kind = kinds[n % kinds.size()]
	if plan.has("queue"):
		kind = Question.Kind.ORDER_WORDS if item["spell"] == "*" else Question.Kind.SPELL_LETTERS
	var asked: Dictionary = plan["asked"]
	var id: String = item["id"]
	asked[id] = int(asked.get(id, 0)) + 1
	plan["n"] = n + 1
	_last_id = id
	return _build(kind, item)


func report(question: Question, correct: bool) -> void:
	if correct or question == null:
		return
	var id: String = question.item.get("id", "")
	_wrong[id] = int(_wrong.get(id, 0)) + 1


func _new_plan(stage: int, total: int) -> Dictionary:
	var kinds: Array = []
	match stage:
		Balance.Stage.LISTEN:
			kinds = [Question.Kind.LISTEN_PICTURE]
		Balance.Stage.READ:
			kinds = [Question.Kind.PICTURE_TEXT]
		Balance.Stage.MIX:
			for i in total:
				kinds.append(Question.Kind.LISTEN_PICTURE if i < total / 2 else Question.Kind.PICTURE_TEXT)
			_shuffle(kinds)
		_:
			kinds = [Question.Kind.SPELL_LETTERS]
	var plan := {"n": 0, "asked": {}, "kinds": kinds}
	if stage == Balance.Stage.SPELL:
		plan["queue"] = _spell_queue(total)
		return plan
	var need: Array = []
	for item in _items:
		need.append(item["id"])
	plan["need"] = need
	plan["extras"] = maxi(total - need.size(), 0)
	return plan


## Mỗi mục ra ít nhất một lần; lượt thừa ưu tiên: vừa sai, có trong weak, ngẫu nhiên.
func _pick_item(plan: Dictionary) -> Dictionary:
	var asked: Dictionary = plan["asked"]
	var need: Array = plan["need"]
	var id := ""
	if int(plan["extras"]) > 0:
		id = _best_repeat(asked, _wrong, false, 1)
		if not id.is_empty():
			plan["extras"] = int(plan["extras"]) - 1
	if id.is_empty() and not need.is_empty():
		var pool: Array = need.filter(func(x: String) -> bool: return x != _last_id)
		if pool.is_empty():
			pool = need
		id = pool[_rng.randi() % pool.size()]
		need.erase(id)
	if id.is_empty() and int(plan["extras"]) > 0:
		id = _best_repeat(asked, _weak, false)
		if id.is_empty():
			id = _best_repeat(asked, {}, true)
		plan["extras"] = int(plan["extras"]) - 1
	if id.is_empty():
		id = _items[_rng.randi() % _items.size()]["id"]
	return _item_by_id(id)


## Mục đã hỏi trong chặng (khác mục vừa hỏi, chưa hỏi quá max_asked lần), ưu tiên mục ít lần hỏi và điểm cao trong source.
func _best_repeat(asked: Dictionary, source: Dictionary, any_item: bool, max_asked: int = 99) -> String:
	var best := ""
	var best_score := -INF
	for id: String in asked:
		if id == _last_id or int(asked[id]) > max_asked or (not any_item and not source.has(id)):
			continue
		var score := -100.0 * int(asked[id]) + 10.0 * float(source.get(id, 0)) + _rng.randf()
		if score > best_score:
			best_score = score
			best = id
	return best


func _spell_queue(total: int) -> Array[Dictionary]:
	var stars: Array[Dictionary] = []
	var normals: Array[Dictionary] = []
	for item in _items:
		var spell: Variant = item.get("spell")
		if spell is String and spell != "":
			if spell == "*":
				stars.append(item)
			else:
				normals.append(item)
	var ranked_stars := _ranked(stars)
	var queue: Array[Dictionary] = []
	if not ranked_stars.is_empty():
		queue.append(ranked_stars.pop_front())
	for item in _ranked(normals) + ranked_stars:
		if queue.size() < total:
			queue.append(item)
	_shuffle(queue)
	if queue.size() > 1 and queue[0]["id"] == _last_id:
		queue.push_back(queue.pop_front())
	return queue


## Xếp mục theo mức cần ôn (sai trong lượt > weak > ngẫu nhiên).
func _ranked(pool: Array[Dictionary]) -> Array[Dictionary]:
	var scored: Array = []
	for item in pool:
		var id: String = item["id"]
		scored.append([100.0 * float(_wrong.get(id, 0)) + 10.0 * float(_weak.get(id, 0)) + _rng.randf(), item])
	scored.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var out: Array[Dictionary] = []
	for pair: Array in scored:
		out.append(pair[1])
	return out


func _build(kind: Question.Kind, item: Dictionary) -> Question:
	var q := Question.new()
	q.kind = kind
	q.item = item
	var id: String = item["id"]
	match kind:
		Question.Kind.LISTEN_PICTURE, Question.Kind.PICTURE_TEXT:
			var others: Array[String] = []
			for other in _items:
				if other["id"] != id:
					others.append(other["id"])
			_shuffle(others)
			q.steps.append(_step(id, others))
		Question.Kind.SPELL_LETTERS:
			var spell: String = String(item["spell"]).to_lower()
			for i in spell.length():
				q.tokens.append(spell[i])
		Question.Kind.ORDER_WORDS:
			for word in PackLoader.words(item["text"]):
				q.tokens.append(word)
	if q.is_building():
		q.blanks = _pick_blanks(q.tokens.size())
		for index in q.blanks:
			var answer := q.tokens[index]
			var options: Array[String] = _letter_options(answer) if kind == Question.Kind.SPELL_LETTERS \
					else _word_options(answer, q.tokens, id)
			q.steps.append(_step(answer, options))
	return q


func _pick_blanks(count: int) -> Array[int]:
	var all: Array[int] = []
	for i in count:
		all.append(i)
	if _level != 1:
		return all
	_shuffle(all)
	var picked: Array[int] = []
	for i in mini(Balance.LEVEL_1_BLANKS, count):
		picked.append(all[i])
	picked.sort()
	return picked


func _letter_options(answer: String) -> Array[String]:
	var pool: Array[String] = []
	for i in LETTERS.length():
		if LETTERS[i] != answer:
			pool.append(LETTERS[i])
	_shuffle(pool)
	return pool


## Nhiễu của ORDER_WORDS: từ khác trong cụm trước, thiếu thì lấy từ của mục khác; không phân biệt hoa thường.
func _word_options(answer: String, phrase: Array[String], item_id: String) -> Array[String]:
	var seen := {answer.to_lower(): true}
	var own: Array[String] = []
	var rest: Array[String] = []
	for word in phrase:
		if not seen.has(word.to_lower()):
			seen[word.to_lower()] = true
			own.append(word)
	for other in _items:
		if other["id"] == item_id:
			continue
		for word in PackLoader.words(other["text"]):
			if not seen.has(word.to_lower()):
				seen[word.to_lower()] = true
				rest.append(word)
	_shuffle(own)
	_shuffle(rest)
	return own + rest


## Xếp đáp án vào một làn ngẫu nhiên (không quá MAX_SAME_LANE lần liên tiếp cùng làn).
func _step(answer: String, distractors: Array[String]) -> Dictionary:
	var lanes := Balance.lanes(_level)
	var allowed: Array[int] = []
	for i in lanes:
		if not (_lane_run >= MAX_SAME_LANE and i == _lane_last):
			allowed.append(i)
	var index: int = allowed[_rng.randi() % allowed.size()]
	if index == _lane_last:
		_lane_run += 1
	else:
		_lane_last = index
		_lane_run = 1
	var choices: Array[String] = []
	var d := 0
	for i in lanes:
		if i == index:
			choices.append(answer)
		else:
			choices.append(distractors[d])
			d += 1
	return {"choices": choices, "answer_index": index}


func _item_by_id(id: String) -> Dictionary:
	for item in _items:
		if item["id"] == id:
			return item
	return _items[0]


func _shuffle(arr: Array) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var tmp: Variant = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp
