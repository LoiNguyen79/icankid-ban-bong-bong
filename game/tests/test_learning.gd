extends RefCounted
## Kiểm tra phần learning bằng gói từ tạo trong bộ nhớ.

const STAGES := [Balance.Stage.LISTEN, Balance.Stage.READ, Balance.Stage.SPELL, Balance.Stage.MIX]
const SEEDS := 40

var _ids: Array[String] = []


func run(t) -> void:
	_test_validate(t)
	for with_star in [true, false]:
		var pack := _pack(with_star)
		_ids.clear()
		for item: Dictionary in pack["items"]:
			_ids.append(item["id"])
		for level in [1, 2]:
			for s in SEEDS:
				_test_run(t, pack, level, s, with_star)
		_test_determinism(t, pack)
		_test_repeat_priority(t, pack)


func _item(id: String, text: String, spell: Variant) -> Dictionary:
	return {"id": id, "text": text, "vi": id, "image": id, "audio": id, "spell": spell}


func _pack(with_star: bool) -> Dictionary:
	return {"id": "test", "items": [
		_item("gift", "gift", "gift"),
		_item("fireworks", "fireworks", null),
		_item("lion-dance", "lion dance", "lion"),
		_item("happy-new-year", "Happy New Year", "*" if with_star else "year"),
		_item("red-envelope", "red envelope", "red"),
		_item("lantern", "lantern", null),
		_item("cake", "cake", "cake"),
		_item("dragon", "dragon", null),
		_item("spring", "Spring Festival", null),
		_item("tree", "tree", null),
	]}


func _test_validate(t) -> void:
	var good := _pack(true)
	t.check(PackLoader.validate(good).is_empty(), "gói tốt hợp lệ")
	var bad: Dictionary = good.duplicate(true)
	bad["items"].pop_back()
	t.check(not PackLoader.validate(bad).is_empty(), "9 mục bị từ chối")
	bad = good.duplicate(true)
	bad["items"][1]["id"] = "gift"
	t.check(not PackLoader.validate(bad).is_empty(), "id trùng bị từ chối")
	bad = good.duplicate(true)
	bad["items"][0].erase("spell")
	t.check(not PackLoader.validate(bad).is_empty(), "thiếu khóa spell bị từ chối")
	bad = good.duplicate(true)
	bad["items"][0].erase("audio")
	t.check(not PackLoader.validate(bad).is_empty(), "thiếu audio bị từ chối")
	bad = good.duplicate(true)
	bad["items"][0]["vi"] = ""
	t.check(not PackLoader.validate(bad).is_empty(), "vi rỗng bị từ chối")
	for spell in ["ab", "abcdefg", "GIFT", "ice", "g1ft"]:
		bad = good.duplicate(true)
		bad["items"][0]["spell"] = spell
		t.check(not PackLoader.validate(bad).is_empty(), "spell '%s' bị từ chối" % spell)
	bad = good.duplicate(true)
	bad["items"][2]["spell"] = "*"
	t.check(not PackLoader.validate(bad).is_empty(), "\"*\" cho cụm 2 từ bị từ chối")
	bad = good.duplicate(true)
	for i in [0, 2, 3]:
		bad["items"][i]["spell"] = null
	t.check(not PackLoader.validate(bad).is_empty(), "chỉ 2 mục có spell bị từ chối")
	t.check(PackLoader.load_pack("../x").is_empty(), "load_pack từ chối mã lạ")
	t.check(PackLoader.load_pack("khong-co-goi-nay").is_empty(), "load_pack gói không có trả {}")


func _test_run(t, pack: Dictionary, level: int, s: int, with_star: bool) -> void:
	var tag := "[mức %d seed %d sao %s]" % [level, s, with_star]
	var d := QuestionDirector.new().setup(pack, level, {}, s)
	var picker := RandomNumberGenerator.new()
	picker.seed = s + 1000
	var lanes := Balance.lanes(level)
	var total := 0
	var last_id := ""
	var lane_last := -1
	var lane_run := 0
	var ok := true
	for stage: int in STAGES:
		var counts := {}
		var kinds := {}
		var spell_ids := {}
		var stars := 0
		var want: int = Balance.STAGE_QUESTIONS[stage]
		for n in want:
			var q := d.next(stage)
			if q == null:
				t.check(false, tag + " next trả null")
				return
			total += 1
			var id: String = q.item["id"]
			counts[id] = int(counts.get(id, 0)) + 1
			kinds[q.kind] = int(kinds.get(q.kind, 0)) + 1
			if id == last_id:
				ok = false
			last_id = id
			if stage == Balance.Stage.SPELL:
				spell_ids[id] = true
				if q.kind == Question.Kind.ORDER_WORDS:
					stars += 1
			ok = _check_question(t, q, lanes, level, tag) and ok
			for step in q.steps:
				var idx: int = step["answer_index"]
				if idx == lane_last:
					lane_run += 1
				else:
					lane_last = idx
					lane_run = 1
				if lane_run > 3:
					ok = false
			d.report(q, picker.randf() < 0.6)
		match stage:
			Balance.Stage.LISTEN, Balance.Stage.READ:
				t.check(counts.size() == 10, tag + " chặng %d đủ 10 mục" % stage)
			Balance.Stage.MIX:
				t.check(counts.size() == 10, tag + " MIX đủ 10 mục")
				t.check(kinds.get(Question.Kind.LISTEN_PICTURE, 0) == 6 and kinds.get(Question.Kind.PICTURE_TEXT, 0) == 6, tag + " MIX 6/6")
			Balance.Stage.SPELL:
				t.check(spell_ids.size() == 4, tag + " ghép 4 mục khác nhau")
				t.check(stars == (1 if with_star else 0), tag + " số câu \"*\" đúng")
	t.check(total == Balance.TOTAL_QUESTIONS, tag + " tổng 40 câu")
	t.check(ok, tag + " không lặp liền nhau, không quá 3 lần cùng làn, câu hợp lệ")


func _check_question(t, q: Question, lanes: int, level: int, tag: String) -> bool:
	var ok := q.steps.size() >= 1
	for step in q.steps:
		var choices: Array = step["choices"]
		var idx: int = step["answer_index"]
		var seen := {}
		for c: String in choices:
			seen[c.to_lower()] = true
		ok = ok and choices.size() == lanes and seen.size() == lanes and idx >= 0 and idx < lanes
	if not ok:
		t.check(false, tag + " bước sai kích thước/trùng lựa chọn (%s)" % q.item["id"])
		return false
	if not q.is_building():
		ok = q.steps.size() == 1 and q.answer(0) == q.item["id"] and q.tokens.is_empty() and q.blanks.is_empty()
		for c: String in q.steps[0]["choices"]:
			ok = ok and _ids.has(c)
		return ok
	var expected: Array = []
	if q.kind == Question.Kind.SPELL_LETTERS:
		for i in String(q.item["spell"]).length():
			expected.append(String(q.item["spell"])[i])
	else:
		expected = Array(PackLoader.words(q.item["text"]))
	ok = Array(q.tokens) == expected and q.steps.size() == q.blanks.size()
	var want_blanks := mini(Balance.LEVEL_1_BLANKS, q.tokens.size()) if level == 1 else q.tokens.size()
	ok = ok and q.blanks.size() == want_blanks
	for i in q.blanks.size():
		ok = ok and q.blanks[i] >= 0 and q.blanks[i] < q.tokens.size()
		ok = ok and (i == 0 or q.blanks[i] > q.blanks[i - 1])
		if i < q.steps.size():
			ok = ok and q.answer(i) == q.tokens[q.blanks[i]]
	for tok in q.tokens:
		if q.kind == Question.Kind.SPELL_LETTERS:
			ok = ok and tok == tok.to_lower() and tok.length() == 1
	if not ok:
		t.check(false, tag + " câu ghép sai (%s)" % q.item["id"])
	return ok


func _signature(pack: Dictionary, level: int, s: int) -> Array:
	var d := QuestionDirector.new().setup(pack, level, {"gift": 2}, s)
	var out: Array = []
	for stage: int in STAGES:
		for n in Balance.STAGE_QUESTIONS[stage]:
			var q := d.next(stage)
			out.append([q.kind, q.item["id"], q.steps, q.blanks])
			d.report(q, n % 3 != 0)
	return out


func _test_determinism(t, pack: Dictionary) -> void:
	for level in [1, 2]:
		seed(1)
		var a := _signature(pack, level, 77)
		seed(999)
		var b := _signature(pack, level, 77)
		var c := _signature(pack, level, 78)
		t.check(a == b, "cùng seed cho kết quả y hệt (mức %d)" % level)
		t.check(a != c, "khác seed cho kết quả khác (mức %d)" % level)


func _test_repeat_priority(t, pack: Dictionary) -> void:
	for s in SEEDS:
		# Câu đầu bị sai: mục đó phải ra lại trong chặng.
		var d := QuestionDirector.new().setup(pack, 2, {}, s)
		var first := d.next(Balance.Stage.LISTEN)
		d.report(first, false)
		var again := 0
		for n in 11:
			var q := d.next(Balance.Stage.LISTEN)
			if q.item["id"] == first.item["id"]:
				again += 1
		t.check(again == 1, "seed %d: mục sai ra lại một lần trong chặng" % s)
		# Bé đúng hết: hai lượt thừa là mục trong weak.
		var weak := {"cake": 3, "gift": 2, "lantern": 1}
		d = QuestionDirector.new().setup(pack, 1, weak, s)
		var counts := {}
		for n in 12:
			var q := d.next(Balance.Stage.READ)
			counts[q.item["id"]] = int(counts.get(q.item["id"], 0)) + 1
		var extras := 0
		for id: String in counts:
			if counts[id] > 1:
				extras += counts[id] - 1
				t.check(weak.has(id), "seed %d: lượt thừa '%s' phải thuộc weak" % [s, id])
		t.check(extras == 2, "seed %d: đúng 2 lượt thừa" % s)
