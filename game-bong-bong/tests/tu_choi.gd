extends Node
## Tự chơi thật một lượt qua màn chơi: godot --path game-bong-bong res://tests/tu_choi.tscn -- <mã gói> <thư mục ảnh|-> [dọc]
## Bắn sai trước một lần ở câu đầu mỗi vòng, chụp ảnh từng câu, báo số câu và kết quả.

var _run: RoundRunner
var _dir := "-"
var _seen := {}
var _shots := 0
var _missed := {}
var _result := {}
var _spoken: Array[String] = []
var _learn_ok := false  # màn Làm quen im lặng cho tới phát bắn đầu, bắn xong mới đọc


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	Session.profile_id = ""
	_dir = a[1]
	if a.size() > 2:
		DisplayServer.window_set_size(Vector2i(540, 960))
	await get_tree().process_frame
	Session.select_default_profile()
	for info: Dictionary in PackLoader.list_packs():
		if info["id"] == a[0]:
			Session.choose_pack(info)
	Session.skip_learn = false
	Events.result_ready.connect(func(r: Dictionary) -> void:
		_result = r
		_finish())
	_run = load("res://gameplay/run.tscn").instantiate()
	add_child(_run)
	Engine.time_scale = 1.0 if _dir != "-" else 12.0
	_loop()


func _shot(label: String) -> void:
	if _dir == "-":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%02d-%s.png" % [_dir, _shots, label])
	_shots += 1


func _loop() -> void:
	while _result.is_empty():
		await get_tree().create_timer(0.1).timeout
		if _run._phase == RoundRunner.Phase.LEARN:
			var left := _run._learn_bubbles.filter(func(b: BubbleItem) -> bool: return not b.popped)
			if left.size() == _run._learn_bubbles.size() and not left.is_empty():
				await get_tree().create_timer(0.4).timeout
				await _shot("lamquen%d" % _run._learn_page)
			if not left.is_empty():
				var first_shot := _run._learn_page == 0 and left.size() == _run._learn_bubbles.size()
				var silent := not Assets.is_speaking()
				_run._on_learn_bubble_hit(left[0])
				if first_shot:
					_learn_ok = silent and Assets.is_speaking()
					print("LAM QUEN: im truoc khi ban=%s, doc sau khi ban=%s" % [silent, Assets.is_speaking()])
		elif _run._phase == RoundRunner.Phase.PLAYING and not _run._busy and _run._current_q:
			var q := _run._current_q
			if not _seen.has(q):
				_seen[q] = true
				await get_tree().create_timer(0.7).timeout
				await _shot("v%d-%s-%s" % [_run._round_index + 1, Question.Kind.keys()[q.kind].left(6), q.picture])
			var want_wrong := not _missed.has(_run._round_index)
			_missed[_run._round_index] = true
			for b in _run._bubbles:
				if b.is_correct != want_wrong and not b.popped:
					_run._busy = true
					_run._resolve_shot(b)
					break


func _finish() -> void:
	print("KET QUA %s: cau=%d dung=%d/%d sao=%d cuu=%d on=%s" % [Session.pack_id, _seen.size(), _result["correct"], _result["total"], _result["stars"], _result["rescued"], _result["weak"]])
	get_tree().quit(0 if _learn_ok and _seen.size() == 28 and _result["correct"] == 24 and _result["total"] == 28 else 1)
