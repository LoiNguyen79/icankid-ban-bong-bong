class_name RoundDirector
extends RefCounted
## Điều phối ngân hàng từ cho từng vòng chơi, chọn đáp án nhiễu, lặp lại từ sai và từ yếu.

const LETTERS := "abcdefghijklmnopqrstuvwxyz"

var _items: Array[Dictionary] = []
var _rounds: Array[Dictionary] = []
var _level := 1
var _weak: Dictionary = {}
var _wrong: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _last_id := ""
var _plans: Dictionary = {}  # round_index -> plan
var _fixed: Array = []  # câu soạn sẵn của gói; rỗng thì tự ra câu từ ngân hàng từ


func setup(pack: Dictionary, level: int, weak: Dictionary = {}, random_seed: int = -1) -> RoundDirector:
	_items.clear()
	for raw: Variant in pack.get("items", []):
		if raw is Dictionary:
			_items.append(raw as Dictionary)
	_rounds = _resolve_rounds(pack)
	_fixed = pack.get("questions", [])
	_level = clampi(level, 1, 2)
	_weak = weak.duplicate()
	_wrong.clear()
	_plans.clear()
	_last_id = ""
	if random_seed >= 0:
		_rng.seed = random_seed
	else:
		_rng.randomize()
	return self


func round_count() -> int:
	return _rounds.size()


func question_count() -> int:
	var count := 0
	for round_cfg in _rounds:
		count += int(round_cfg["count"])
	return count


func round_config(round_index: int) -> Dictionary:
	if round_index < 0 or round_index >= _rounds.size():
		return {}
	return _rounds[round_index]


func all_items() -> Array[Dictionary]:
	return _items


func item_by_id(id: String) -> Dictionary:
	for it in _items:
		if str(it.get("id", "")) == id:
			return it
	return _items[0] if not _items.is_empty() else {}


func next_question(round_index: int) -> Question:
	if round_index < 0 or round_index >= _rounds.size() or _items.is_empty():
		return null
	var cfg := _rounds[round_index]
	var total := int(cfg.get("count", 0))
	if total <= 0:
		return null
	if not _fixed.is_empty():
		return _next_fixed(round_index, int(cfg.get("round_id", round_index + 1)))
	var plan: Dictionary = _plans.get(round_index, {})
	if plan.is_empty() or int(plan["n"]) >= total:
		plan = _new_plan(round_index, cfg)
		_plans[round_index] = plan
	var n: int = plan["n"]
	var item: Dictionary
	var mode: int = int(cfg["mode"])
	var kind: Question.Kind
	if plan.has("queue"):
		var queue: Array = plan["queue"]
		item = queue[n % queue.size()]
		kind = Question.Kind.ORDER_WORDS if str(item.get("spell", "")) == "*" else Question.Kind.SPELL_LETTERS
	else:
		item = _pick_item(plan)
		var kinds: Array = plan["kinds"]
		kind = kinds[n % kinds.size()]
		if kind == Question.Kind.ORDER_WORDS and str(item.get("spell", "")) != "*":
			# Nếu item không phải cụm 3 từ, chuyển sang chọn hình hoặc từ
			kind = Question.Kind.IMAGE_WORD if (n % 2 == 0) else Question.Kind.LISTEN_IMAGE
	var asked: Dictionary = plan["asked"]
	var id := str(item["id"])
	asked[id] = int(asked.get(id, 0)) + 1
	plan["n"] = n + 1
	_last_id = id
	return _build(kind, item)


## Câu soạn sẵn: chỉ đảo thứ tự câu trong vòng và vị trí bóng, nội dung giữ nguyên.
func _next_fixed(round_index: int, round_id: int) -> Question:
	if not _plans.has(round_index) or (_plans[round_index] as Array).is_empty():
		var queue := _fixed.filter(func(q: Dictionary) -> bool: return int(q["round"]) == round_id)
		for _try in 20:
			_shuffle(queue)
			var repeated := false
			for i in range(1, queue.size()):
				repeated = repeated or queue[i]["image"] == queue[i - 1]["image"]
			if not repeated:
				break
		_plans[round_index] = queue
	if (_plans[round_index] as Array).is_empty():
		return null
	var raw: Dictionary = (_plans[round_index] as Array).pop_front()
	var q := Question.new()
	q.fixed = true
	q.kind = Question.Kind[str(raw["kind"])]
	q.item = raw["item"]
	q.prompt = raw["prompt"]
	q.model = raw["model"]
	q.picture = str(raw["image"])
	for ch in str(raw.get("word", "")):
		q.tokens.append(ch)
	for b: Variant in raw.get("blanks", []):
		q.blanks.append(int(b))
	for s: Dictionary in raw["steps"]:
		var answer := str(s["choices"][int(s["answer"])])
		var choices: Array[String] = []
		for c: Variant in s["choices"]:
			choices.append(str(c))
		_shuffle(choices)
		q.steps.append({"choices": choices, "answer_index": choices.find(answer)})
	return q


func report(question: Question, correct: bool) -> void:
	if correct or question == null:
		return
	var id := str(question.item.get("id", ""))
	if not id.is_empty():
		_wrong[id] = int(_wrong.get(id, 0)) + 1


func _resolve_rounds(pack: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var custom: Variant = pack.get("rounds", null)
	if custom is Array and not (custom as Array).is_empty():
		for i in (custom as Array).size():
			var r: Variant = (custom as Array)[i]
			if not (r is Dictionary):
				continue
			var d: Dictionary = r
			var fallback: Dictionary = Balance.DEFAULT_ROUNDS[mini(i, Balance.DEFAULT_ROUNDS.size() - 1)]
			var mode_val: int = Balance.mode_from_name(str(d.get("mode", ""))) if d.get("mode") is String else int(d.get("mode", fallback["mode"]))
			out.append({
				"round_id": int(d.get("round_id", i + 1)),
				"mascot": str(d.get("mascot", fallback["mascot"])),
				"mode": mode_val,
				"count": maxi(0, int(d.get("count", d.get("question_count", fallback["count"])))),
				"title": str(d.get("title", fallback["title"])),
				"hint": str(d.get("hint", fallback["hint"])),
			})
	if out.is_empty():
		for d: Dictionary in Balance.DEFAULT_ROUNDS:
			out.append(d.duplicate())
	return out


func _pool_for_round(round_id: int) -> Array[Dictionary]:
	var pool: Array[Dictionary] = []
	for item in _items:
		var allowed: Variant = item.get("rounds", null)
		if allowed is Array and not (allowed as Array).is_empty():
			var ok := false
			for v: Variant in allowed:
				if int(v) == round_id:
					ok = true
					break
			if ok:
				pool.append(item)
		else:
			pool.append(item)
	return pool if not pool.is_empty() else _items.duplicate()


func _new_plan(round_index: int, cfg: Dictionary) -> Dictionary:
	var round_id := int(cfg.get("round_id", round_index + 1))
	var total := int(cfg["count"])
	var mode := int(cfg["mode"])
	var pool := _pool_for_round(round_id)
	var kinds: Array = []
	match mode:
		Balance.RoundMode.LISTEN_IMAGE:
			kinds = [Question.Kind.LISTEN_IMAGE]
		Balance.RoundMode.IMAGE_WORD:
			kinds = [Question.Kind.IMAGE_WORD]
		Balance.RoundMode.MIXED_ORDER:
			var has_star := false
			for it in pool:
				if str(it.get("spell", "")) == "*":
					has_star = true
					break
			for i in total:
				if has_star and i == total - 1:
					kinds.append(Question.Kind.ORDER_WORDS)
				elif i % 2 == 0:
					kinds.append(Question.Kind.LISTEN_IMAGE)
				else:
					kinds.append(Question.Kind.IMAGE_WORD)
		_:
			kinds = [Question.Kind.SPELL_LETTERS]
	var plan := {"n": 0, "asked": {}, "kinds": kinds, "pool": pool}
	if mode == Balance.RoundMode.SPELL_LETTERS:
		plan["queue"] = _spell_queue(pool, total)
		return plan
	var need: Array = []
	for it in pool:
		need.append(str(it["id"]))
	_shuffle(need)
	plan["need"] = need
	plan["extras"] = maxi(total - need.size(), 0)
	return plan


func _pick_item(plan: Dictionary) -> Dictionary:
	var asked: Dictionary = plan["asked"]
	var need: Array = plan["need"]
	var pool: Array = plan["pool"]
	var id := ""
	# Ưu tiên lặp từ vừa bắn sai trong lượt chơi
	if not _wrong.is_empty() and int(plan["n"]) > 0 and (int(plan["extras"]) > 0 or need.is_empty()):
		id = _best_from_source(pool, asked, _wrong, 2)
		if not id.is_empty() and int(plan["extras"]) > 0:
			plan["extras"] = int(plan["extras"]) - 1
	if id.is_empty() and not need.is_empty():
		var candidates := need.filter(func(x: String) -> bool: return x != _last_id)
		if candidates.is_empty():
			candidates = need
		id = candidates[_rng.randi() % candidates.size()]
		need.erase(id)
	if id.is_empty():
		id = _best_from_source(pool, asked, _weak, 99)
	if id.is_empty():
		var any_pool: Array = []
		for it: Dictionary in pool:
			if str(it["id"]) != _last_id:
				any_pool.append(str(it["id"]))
		if any_pool.is_empty():
			any_pool.append(str(pool[0]["id"]))
		id = any_pool[_rng.randi() % any_pool.size()]
	return item_by_id(id)


func _best_from_source(pool: Array, asked: Dictionary, source: Dictionary, max_asked: int) -> String:
	var best := ""
	var best_score := -INF
	for it: Dictionary in pool:
		var id := str(it["id"])
		if id == _last_id or not source.has(id) or int(asked.get(id, 0)) >= max_asked:
			continue
		var score := -50.0 * float(asked.get(id, 0)) + 10.0 * float(source.get(id, 0)) + _rng.randf()
		if score > best_score:
			best_score = score
			best = id
	return best


func _spell_queue(pool: Array[Dictionary], total: int) -> Array[Dictionary]:
	var normals: Array[Dictionary] = []
	var stars: Array[Dictionary] = []
	for it in pool:
		var sp: Variant = it.get("spell", null)
		if sp is String and not String(sp).is_empty():
			if sp == "*":
				stars.append(it)
			else:
				normals.append(it)
	# Nếu pool vòng 3 ít từ spell, lấy thêm từ toàn bộ ngân hàng
	if normals.size() + stars.size() < total:
		for it in _items:
			if normals.has(it) or stars.has(it):
				continue
			var sp: Variant = it.get("spell", null)
			if sp is String and not String(sp).is_empty():
				if sp == "*":
					stars.append(it)
				else:
					normals.append(it)
	var queue: Array[Dictionary] = []
	for it in _ranked(normals) + _ranked(stars):
		if queue.size() < total:
			queue.append(it)
	if queue.is_empty() and not _items.is_empty():
		queue.append(_items[0])
	_shuffle(queue)
	return queue


func _ranked(pool: Array[Dictionary]) -> Array[Dictionary]:
	var scored: Array = []
	for it in pool:
		var id := str(it["id"])
		var s := 100.0 * float(_wrong.get(id, 0)) + 10.0 * float(_weak.get(id, 0)) + _rng.randf()
		scored.append([s, it])
	scored.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var out: Array[Dictionary] = []
	for pair: Array in scored:
		out.append(pair[1])
	return out


func _build(kind: Question.Kind, item: Dictionary) -> Question:
	var q := Question.new()
	q.kind = kind
	q.item = item
	var id := str(item["id"])
	match kind:
		Question.Kind.LISTEN_IMAGE, Question.Kind.IMAGE_WORD:
			var distractors := _item_distractors(item)
			q.steps.append(_make_step(id, distractors))
		Question.Kind.SPELL_LETTERS:
			var sp := str(item.get("spell", "")).to_lower()
			if sp.is_empty() or sp == "*":
				sp = PackLoader._letters_only(str(item["text"])).substr(0, 5)
			for i in sp.length():
				q.tokens.append(sp[i].to_upper())
		Question.Kind.ORDER_WORDS:
			for w in PackLoader.words(str(item["text"])):
				q.tokens.append(w)
	if q.is_building():
		q.blanks = _pick_blanks(q.tokens.size())
		for idx in q.blanks:
			var ans := q.tokens[idx]
			var opts: Array[String] = _letter_options(ans) if kind == Question.Kind.SPELL_LETTERS \
					else _word_options(ans, q.tokens, id)
			q.steps.append(_make_step(ans, opts))
	return q


func _item_distractors(item: Dictionary) -> Array[String]:
	var id := str(item["id"])
	var preferred: Array[String] = []
	var seen := {id: true}
	var custom_d: Variant = item.get("distractors", null)
	if custom_d is Array:
		for d_id: Variant in custom_d:
			var s := str(d_id)
			if not seen.has(s) and _has_item(s):
				seen[s] = true
				preferred.append(s)
	var rest: Array[String] = []
	for other in _items:
		var oid := str(other["id"])
		if not seen.has(oid):
			seen[oid] = true
			rest.append(oid)
	_shuffle(preferred)
	_shuffle(rest)
	return preferred + rest


func _has_item(id: String) -> bool:
	for it in _items:
		if str(it["id"]) == id:
			return true
	return false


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
	var upper_ans := answer.to_upper()
	var pool: Array[String] = []
	for i in LETTERS.length():
		var ch := LETTERS[i].to_upper()
		if ch != upper_ans:
			pool.append(ch)
	_shuffle(pool)
	return pool


func _word_options(answer: String, phrase: Array[String], item_id: String) -> Array[String]:
	var seen := {answer.to_lower(): true}
	var own: Array[String] = []
	var rest: Array[String] = []
	for w in phrase:
		if not seen.has(w.to_lower()):
			seen[w.to_lower()] = true
			own.append(w)
	for other in _items:
		if str(other["id"]) == item_id:
			continue
		for w in PackLoader.words(str(other["text"])):
			if not seen.has(w.to_lower()):
				seen[w.to_lower()] = true
				rest.append(w)
	_shuffle(own)
	_shuffle(rest)
	return own + rest


func _make_step(answer: String, distractors: Array[String]) -> Dictionary:
	var count := mini(Balance.bubble_count(_level), 1 + distractors.size())
	var idx := _rng.randi() % count
	var choices: Array[String] = []
	var d := 0
	for i in count:
		if i == idx:
			choices.append(answer)
		else:
			choices.append(distractors[d])
			d += 1
	return {"choices": choices, "answer_index": idx}


func _shuffle(arr: Array) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var tmp: Variant = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp
