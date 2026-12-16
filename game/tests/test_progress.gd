extends RefCounted

const PATH := "user://test_progress.json"


func run(t: Node) -> void:
	var old_path: String = SaveStore.path
	var old_profile: String = Session.profile_id
	var old_result: Dictionary = Session.last_result
	_clean()
	SaveStore.path = PATH
	SaveStore.reload()
	Session.profile_id = ""

	_test_scoring(t)
	_test_stars(t)
	_test_streak_reset(t)
	_test_save_and_best(t)
	_test_badges(t)
	_test_keep(t)
	_test_corrupt(t)
	_test_leaderboard(t)

	_clean()
	SaveStore.path = old_path
	SaveStore.reload()
	Session.profile_id = old_profile
	Session.last_result = old_result


func _clean() -> void:
	for suffix in ["", ".tmp", ".bak", ".corrupt"]:
		if FileAccess.file_exists(PATH + suffix):
			DirAccess.remove_absolute(PATH + suffix)


## Mô phỏng một lượt: `wrong` là số câu sai (ở cuối), candies là số kẹo nhặt.
func _play(correct: int, candies: int, wrong_ids: Array = []) -> Dictionary:
	var out := {}
	var grab := func(r: Dictionary) -> void: out.merge(r, true)
	Events.result_ready.connect(grab)
	Events.run_started.emit("pack", 1)
	for i in correct:
		_answer(["gift", "lantern"][i] if i < 2 else "w%d" % i, true)
	for id: String in wrong_ids:
		_answer(id, false)
	for i in candies:
		Events.candy_collected.emit()
	Events.run_finished.emit()
	Events.run_finished.emit()
	Events.result_ready.disconnect(grab)
	return out


func _answer(id: String, correct: bool) -> void:
	var q := Question.new()
	q.item = {"id": id}
	Events.question_answered.emit(q, correct)


func _test_scoring(t: Node) -> void:
	var r := _play(40, 100)
	t.check(r["score"] == Balance.MAX_SCORE and r["score"] == 11700, "đúng hết + đủ kẹo = 11.700, được %s" % r["score"])
	t.check(r["stars"] == 3 and r["total"] == 40 and r["candies"] == 100, "kết quả hoàn hảo: 3 sao, 40 câu, 100 kẹo")
	var capped := _play(0, 130)
	t.check(capped["candies"] == 100 and capped["score"] == 1000, "kẹo không vượt 100")


func _test_stars(t: Node) -> void:
	# 24/40 = 60%, 32/40 = 80%, 38/40 = 95%
	var cases := {23: 0, 24: 1, 31: 1, 32: 2, 37: 2, 38: 3}
	for correct: int in cases:
		var wrong: Array = []
		for i in 40 - correct:
			wrong.append("x%d" % i)
		var r := _play(correct, 0, wrong)
		t.check(r["stars"] == cases[correct], "%d/40 đúng được %d sao, có %s" % [correct, cases[correct], r["stars"]])


func _test_streak_reset(t: Node) -> void:
	Events.run_started.emit("pack", 1)
	for i in 5:
		_answer("a%d" % i, true)
	t.check(ScoreKeeper.streak == 5 and ScoreKeeper.score == 4 * 100 + 200, "chuỗi 5 nhân đôi từ câu thứ 5")
	_answer("bad", false)
	t.check(ScoreKeeper.streak == 0, "sai làm mất chuỗi")
	_answer("bad", false)
	Events.run_finished.emit()
	var r: Dictionary = Session.last_result
	t.check(r["weak"] == ["bad"], "từ sai ghi một lần, không trùng")


func _test_save_and_best(t: Node) -> void:
	var id: String = SaveStore.add_profile("  Một cái tên rất là dài dòng  ", "fox", 1)
	var p: Dictionary = SaveStore.profile(id)
	t.check(p["nick"].length() <= 12, "nick tối đa 12 ký tự")
	t.check(SaveStore.profile(SaveStore.add_profile("   ", "cat", 2))["nick"] == "Bé", "nick rỗng thành Bé")
	Session.profile_id = id
	var r1 := _play(30, 10, ["gift"])
	t.check(r1["is_best"] == true, "lượt đầu là kỷ lục")
	var r2 := _play(10, 0, ["gift", "lantern"])
	t.check(r2["is_best"] == false, "điểm thấp hơn không phải kỷ lục")
	var best: Dictionary = SaveStore.profile(id)["best"]["pack|1"]
	t.check(best["score"] == r1["score"], "kỷ lục không bị ghi đè bởi điểm thấp")
	var r3 := _play(40, 100)
	t.check(r3["is_best"] == true, "điểm cao hơn là kỷ lục mới")
	var weak: Dictionary = SaveStore.profile(id)["weak"]
	t.check(weak.get("gift", 0) == 1 and not weak.has("lantern"), "từ sai giảm khi trả lời đúng ở lượt sau")
	# Bài khác (không hỏi "lantern") không được làm giảm weak của lantern
	var other := {"pack_id": "other", "level": 1, "score": 1, "weak": [], "asked": ["zzz"], "new_badges": []}
	SaveStore.save_result(id, other)
	t.check(SaveStore.profile(id)["weak"].get("gift", 0) == 1, "từ không được hỏi thì weak không giảm")
	# Đọc lại từ file: kiểu số phải là int
	SaveStore.reload()
	var again: Dictionary = SaveStore.profile(id)
	t.check(again["best"]["pack|1"]["score"] is int and again["level"] is int, "đọc lại ép đúng kiểu int")
	t.check(again["best"]["pack|1"]["score"] == r3["score"], "lưu rồi đọc lại đúng điểm")
	# Bản sao: sửa bên ngoài không ảnh hưởng gốc
	again["nick"] = "Hack"
	t.check(SaveStore.profile(id)["nick"] != "Hack", "profile() trả bản sao")
	Session.profile_id = ""


func _test_badges(t: Node) -> void:
	var id: String = SaveStore.add_profile("Huy", "fox", 1)
	Session.profile_id = id
	var r1 := _play(40, 100)
	for b in ["first_run", "three_stars", "all_candies", "perfect", "streak_20"]:
		t.check(r1["new_badges"].has(b), "trao huy hiệu " + b)
	var r2 := _play(40, 100)
	t.check(r2["new_badges"].is_empty(), "huy hiệu không trao lại")
	t.check(SaveStore.profile(id)["badges"].size() == 5, "hồ sơ giữ đúng 5 huy hiệu")
	Session.profile_id = ""


func _test_keep(t: Node) -> void:
	var id := SaveStore.add_profile("Na", "owl", 2)
	SaveStore.save_result(id, {"pack_id": "k", "level": 1, "score": 7500, "stars": 3, "accuracy": 0.95})
	SaveStore.save_result(id, {"pack_id": "k", "level": 1, "score": 9800, "stars": 2, "accuracy": 0.92})
	var best: Dictionary = SaveStore.profile(id)["best"]["k|1"]
	t.check(best["score"] == 9800 and best["stars"] == 3, "kỷ lục điểm mới không làm mất sao cũ")
	SaveStore.choose(id)
	SaveStore.set_level(id, 1)
	SaveStore.reload()
	t.check(SaveStore.last_profile == id, "nhớ bé chơi gần nhất")
	t.check(SaveStore.profile(id)["level"] == 1, "nhớ mức của bé")


func _test_corrupt(t: Node) -> void:
	var id: String = SaveStore.add_profile("Tin", "fox", 1)
	SaveStore.add_profile("Tin2", "fox", 1)  # lần ghi thứ hai tạo .bak của lần đầu
	t.check(FileAccess.file_exists(PATH + ".bak"), "có bản .bak")
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	f.store_string("{ không phải json")
	f.close()
	SaveStore.reload()
	t.check(FileAccess.file_exists(PATH + ".corrupt"), "file hỏng được đổi tên sang .corrupt")
	t.check(not SaveStore.profile(id).is_empty(), "khôi phục từ .bak")
	# Sai kiểu dữ liệu, không có bản bak
	_clean()
	f = FileAccess.open(PATH, FileAccess.WRITE)
	f.store_string('{"version":1,"profiles":"oops"}')
	f.close()
	SaveStore.reload()
	t.check(SaveStore.profiles().is_empty(), "sai kiểu dữ liệu: bắt đầu trống, không sập")
	t.check(FileAccess.file_exists(PATH + ".corrupt"), "file sai kiểu vẫn được giữ lại")
	t.check(not SaveStore.add_profile("Mới", "fox", 1).is_empty(), "vẫn tạo hồ sơ mới được")


func _test_leaderboard(t: Node) -> void:
	_clean()
	SaveStore.reload()
	var a: String = SaveStore.add_profile("Bình", "fox", 1)
	var b: String = SaveStore.add_profile("An", "cat", 1)
	var c: String = SaveStore.add_profile("Chi", "dog", 1)
	var d: String = SaveStore.add_profile("Dũng", "dog", 2)
	var res := {"pack_id": "p", "level": 1, "stars": 1, "accuracy": 0.7, "weak": [], "new_badges": []}
	for entry: Array in [[a, "p", 1, 500], [b, "p", 1, 500], [c, "p", 1, 900], [d, "p", 2, 700], [d, "q", 1, 100]]:
		var r := res.duplicate()
		r["pack_id"] = entry[1]
		r["level"] = entry[2]
		r["score"] = entry[3]
		SaveStore.save_result(entry[0], r)
	var rows := Leaderboard.top("p", 1)
	t.check(rows.size() == 3, "xếp hạng tách theo bài và mức độ")
	t.check(rows[0]["nick"] == "Chi" and rows[1]["nick"] == "An" and rows[2]["nick"] == "Bình", "điểm giảm dần, bằng điểm theo nick")
	t.check(Leaderboard.top("p", 1, 2).size() == 2, "giới hạn số dòng")
	t.check(Leaderboard.top("p", 2)[0]["nick"] == "Dũng" and Leaderboard.top("zzz", 1).is_empty(), "mức 2 và bài khác tách riêng")
