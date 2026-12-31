extends Node
## Bộ kiểm tra tự động chạy Godot headless cho Bong Bóng Giải Cứu.

var _fails: Array[String] = []


func _ready() -> void:
	_test_balance()
	_test_packs()
	_test_director()
	_test_progress()
	_test_school_progress()
	_test_v5()
	if _fails.is_empty():
		print("PASS: Tat ca kiem tra Bong Bong Giai Cuu deu dat!")
		get_tree().quit(0)
	else:
		for f in _fails:
			printerr("FAIL: ", f)
		get_tree().quit(1)


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fails.append(msg)


func _test_balance() -> void:
	var total_pts := 0
	for i in range(1, Balance.TOTAL_QUESTIONS + 1):
		total_pts += Balance.question_points(i)
	total_pts += Balance.TOTAL_ROUNDS * Balance.POINTS_RESCUE_BONUS
	_check(total_pts == Balance.MAX_SCORE, "MAX_SCORE lech: tinh %d != %d" % [total_pts, Balance.MAX_SCORE])
	_check(Balance.stars(0.59) == 0, "59% phai 0 sao")
	_check(Balance.stars(0.60) == 1, "60% phai 1 sao")
	_check(Balance.stars(0.80) == 2, "80% phai 2 sao")
	_check(Balance.stars(0.95) == 3, "95% phai 3 sao")


func _test_packs() -> void:
	var list := PackLoader.list_packs()
	_check(list.size() >= 4, "Danh sach phai co it nhat 4 bai Hello 2027, dang co %d" % list.size())
	for info: Dictionary in list:
		_check(not str(info["id"]).begins_with("demo-"), "Bai an van hien: %s" % info["id"])
		_check(not PackLoader.load_pack(str(info["id"])).is_empty(), "Bai khong nap duoc: %s" % info["id"])
	var p := PackLoader.load_pack("demo-new-year")
	_check(not p.is_empty(), "Khong nap duoc demo-new-year")
	_check(PackLoader.validate(p).is_empty(), "demo-new-year phai hop le")
	# Test nạp gói JSON tự cập nhật động cho từng vòng
	var custom_json := JSON.stringify({
		"id": "test-dynamic-pack", "grade": 1, "unit": 9, "lesson": 1,
		"title": "Colors", "title_vi": "Màu sắc",
		"items": [
			{"id": "red", "text": "red", "vi": "đỏ", "spell": "red", "rounds": [1, 2, 3, 4]},
			{"id": "blue", "text": "blue", "vi": "xanh dương", "spell": "blue", "rounds": [1, 2, 3, 4]},
			{"id": "green", "text": "green", "vi": "xanh lá", "spell": "green", "rounds": [1, 2, 3, 4]},
			{"id": "pink", "text": "pink", "vi": "hồng", "spell": "pink", "rounds": [1, 2, 3, 4]},
			{"id": "gold", "text": "gold", "vi": "vàng", "spell": "gold", "rounds": [1, 2, 3, 4]},
			{"id": "white", "text": "white", "vi": "trắng", "spell": "white", "rounds": [1, 2, 3, 4]},
		]
	})
	var res := PackLoader.import_pack_json(custom_json, false)
	_check(bool(res["ok"]), "Nap JSON tu dong phai thanh cong")
	Session.custom_packs.erase("test-dynamic-pack")


func _test_director() -> void:
	var p := PackLoader.load_pack("demo-new-year")
	for lvl in [1, 2]:
		var dir := RoundDirector.new().setup(p, lvl, {}, 42)
		_check(dir.round_count() == 4, "Phai co du 4 vong choi")
		var total_q := 0
		for r in dir.round_count():
			var cfg := dir.round_config(r)
			var cnt := int(cfg["count"])
			for _i in cnt:
				var q := dir.next_question(r)
				_check(q != null, "Cau hoi bi null o vong %d" % r)
				_check(not q.steps.is_empty(), "Cau hoi khong co buoc ban")
				for step: Dictionary in q.steps:
					var choices: Array = step["choices"]
					var ai: int = int(step["answer_index"])
					_check(choices.size() == Balance.bubble_count(lvl), "So bong bong sai o muc %d" % lvl)
					_check(ai >= 0 and ai < choices.size(), "answer_index ngoai pham vi")
					var uniq := {}
					for c in choices:
						uniq[str(c).to_lower()] = true
					_check(uniq.size() == choices.size(), "Co dap an trung nhau trong cung chum bong")
				total_q += 1
		_check(total_q == Balance.TOTAL_QUESTIONS, "Tong so cau phai la %d, dang la %d" % [Balance.TOTAL_QUESTIONS, total_q])


func _test_progress() -> void:
	Session.profile_id = ""
	var got_result := {}
	var cb := func(r: Dictionary) -> void: got_result.merge(r, true)
	Events.result_ready.connect(cb, CONNECT_ONE_SHOT)
	var director := RoundDirector.new().setup(PackLoader.load_pack("demo-new-year"), 1)
	Events.run_started.emit("demo-new-year", 1, director.question_count(), director.round_count())
	var dummy_q := Question.new()
	dummy_q.item = {"id": "gift"}
	for _i in Balance.TOTAL_QUESTIONS:
		Events.question_answered.emit(dummy_q, true)
	for r in Balance.TOTAL_ROUNDS:
		Events.mascot_rescued.emit(r, "fox", true)
	Events.run_finished.emit()
	_check(int(got_result.get("score", 0)) == Balance.MAX_SCORE, "Diem tuyet doi phai la %d, dang la %d" % [Balance.MAX_SCORE, int(got_result.get("score", 0))])
	_check(int(got_result.get("stars", 0)) == 3, "Diem tuyet doi phai duoc 3 sao")


func _test_school_progress() -> void:
	var pack_id := "demo-school-fun"
	var director := RoundDirector.new().setup(PackLoader.load_pack(pack_id), 1, {}, 42)
	var got_result := {}
	var capture_result := func(result: Dictionary) -> void: got_result.merge(result, true)
	_check(director.question_count() == 22, "Happy Classroom phai co 22 cau")
	Events.result_ready.connect(capture_result)
	Events.run_started.emit(pack_id, 1, director.question_count(), director.round_count())
	for r in director.round_count():
		var cfg := director.round_config(r)
		for _i in int(cfg["count"]):
			Events.question_answered.emit(director.next_question(r), true)
		Events.mascot_rescued.emit(r, str(cfg["mascot"]), true)
	Events.run_finished.emit()
	_check(int(got_result.get("correct", 0)) == 22 and int(got_result.get("total", 0)) == 22, "Happy Classroom phai hien 22/22")
	_check(is_equal_approx(float(got_result.get("accuracy", 0.0)), 1.0), "22/22 phai dat 100%")
	_check(int(got_result.get("stars", 0)) == 3, "22/22 phai duoc 3 sao")
	_check(int(got_result.get("score", 0)) == 6550, "22 cau dung va 4 giai cuu hoan hao phai duoc 6550 diem")
	var badges: Array = got_result.get("new_badges", [])
	_check(badges.has("perfect"), "22/22 phai co huy hieu hoan hao")

	got_result.clear()
	Events.run_started.emit(pack_id, 1, director.question_count(), director.round_count())
	Events.question_answered.emit(director.next_question(0), true)
	Events.run_finished.emit()
	_check(int(got_result.get("correct", 0)) == 1 and int(got_result.get("total", 0)) == 22, "Luot chua hoan thanh phai hien 1/22")
	badges = got_result.get("new_badges", [])
	_check(not badges.has("perfect"), "Luot chua hoan thanh khong duoc huy hieu hoan hao")
	Events.result_ready.disconnect(capture_result)


## Bốn lượt Hello 2027 soạn sẵn: đủ câu, đủ hình, đủ tiếng, xáo bóng vẫn đúng đáp án gốc.
func _test_v5() -> void:
	var total := 0
	var spell_steps := 0
	for lvl in [1, 2]:
		for turn in [1, 2]:
			var pid := "hello-2027-l%d-%d" % [lvl, turn]
			var pack := PackLoader.load_pack(pid)
			_check(not pack.is_empty(), "Khong nap duoc %s" % pid)
			if pack.is_empty():
				continue
			_check((pack["items"] as Array).size() == (12 if lvl == 1 else 16), "%s sai so tu lam quen" % pid)
			for it: Dictionary in pack["items"]:
				_check_media(pid, str(it["image"]), str(it["audio"]))
			var raw := {}
			for q: Dictionary in pack["questions"]:
				raw["%s|%s|%s" % [q["round"], q["image"], q["steps"]]] = q
			for random_seed in [1, 2, 3]:
				var dir := RoundDirector.new().setup(pack, lvl, {}, random_seed)
				_check(dir.question_count() == 28, "%s phai co 28 cau" % pid)
				var used := {}
				for r in dir.round_count():
					for _i in int(dir.round_config(r)["count"]):
						var q := dir.next_question(r)
						var src := {}
						for s: Dictionary in pack["questions"]:
							if s["prompt"] == q.prompt and s["image"] == q.picture and s["round"] == r + 1 \
									and Question.Kind[s["kind"]] == q.kind and not used.has(s["id"]):
								src = s
								break
						_check(not src.is_empty(), "%s vong %d co cau khong thuoc bo V5" % [pid, r + 1])
						if src.is_empty():
							continue
						used[src["id"]] = true
						for i in q.steps.size():
							var want: Dictionary = src["steps"][i]
							_check(q.answer(i) == str(want["choices"][int(want["answer"])]), "%s sai dap an sau khi xao" % src["id"])
							var a: Array = (q.steps[i]["choices"] as Array).duplicate()
							var b: Array = (want["choices"] as Array).duplicate()
							a.sort()
							b.sort()
							_check(a == b and a.size() == Balance.bubble_count(lvl), "%s sai bo lua chon" % src["id"])
							if q.is_building():
								_check(q.tokens[q.blanks[i]] == q.answer(i), "%s chu khong khop o trong" % src["id"])
							elif q.kind == Question.Kind.LISTEN_IMAGE:
								_check(q.answer(i) == q.picture, "%s hinh dich lech" % src["id"])
								for img: String in a:
									_check_media(pid, img, str(q.prompt["audio"]))
						_check_media(pid, q.picture, str(q.model["audio"]))
						_check(str(q.item.get("id", "")) != "", "%s thieu muc tu" % src["id"])
						if random_seed == 1:
							total += 1
							spell_steps += q.steps.size() if q.is_building() else 0
				_check(used.size() == 28, "%s phai dung moi cau dung mot lan" % pid)
	_check(total == 112, "V5 phai co 112 cau, dang la %d" % total)
	_check(spell_steps == 72, "V5 phai co 72 buoc ghep, dang la %d" % spell_steps)
	_check(PackLoader.id_for_level("hello-2027-l1-2", 2) == "hello-2027-l2-2", "Doi level phai giu luot")
	_check(PackLoader.id_for_level("demo-new-year", 2) == "demo-new-year", "Bai cu khong doi khi doi level")


func _check_media(pid: String, image: String, audio: String) -> void:
	_check(Assets.word_texture({"image": image}) != null, "%s thieu hinh %s" % [pid, image])
	_check(ResourceLoader.exists("res://audio/words/%s.mp3" % audio), "%s thieu tieng %s" % [pid, audio])
