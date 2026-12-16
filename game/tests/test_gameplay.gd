extends RefCounted

var _shown := 0
var _answered := 0
var _right := 0
var _candies := 0
var _finished := 0
var _result := {}


func run(t) -> void:
	for path: String in Router.SCENES.values():
		var scene: Node = (load(path) as PackedScene).instantiate()
		var script: Script = scene.get_script()
		t.check(script != null and script.can_instantiate(), path + " nạp được")
		scene.free()
	await _check_input(t)
	var pack := PackLoader.load_pack("demo-new-year")
	t.check(not pack.is_empty(), "nạp được gói mẫu")
	if pack.is_empty():
		return
	Events.question_shown.connect(_on_shown)
	Events.question_answered.connect(_on_answered)
	Events.candy_collected.connect(_on_candy)
	Events.run_finished.connect(_on_finished)
	Events.result_ready.connect(_on_result)
	var old_profile := Session.profile_id
	Session.profile_id = ""
	for level: int in [1, 2]:
		for frame: float in [1.0 / 60.0, 0.1]:
			_play(t, pack, level, frame, true)
			t.check(_right == 40 and _candies == 100, "mức %d chơi hoàn hảo: %d câu, %d kẹo" % [level, _right, _candies])
			t.check(_result.get("score") == Balance.MAX_SCORE and _result.get("stars") == 3, "mức %d ra điểm tối đa" % level)
		_play(t, pack, level, 1.0 / 30.0, false)
		t.check(_right < 40, "mức %d đứng yên không thể đúng hết" % level)
	Session.profile_id = old_profile
	Events.question_shown.disconnect(_on_shown)
	Events.question_answered.disconnect(_on_answered)
	Events.candy_collected.disconnect(_on_candy)
	Events.run_finished.disconnect(_on_finished)
	Events.result_ready.disconnect(_on_result)


func _play(t, pack: Dictionary, level: int, frame: float, perfect: bool) -> void:
	_shown = 0
	_answered = 0
	_right = 0
	_candies = 0
	_finished = 0
	_result = {}
	var runner := StageRunner.new()
	if perfect:
		# Nhặt hết kẹo trước, rồi mới vào làn đúng: chứng minh hai việc không cản nhau.
		var answer := [0]
		var waiting := [0]
		runner.step_started.connect(func(q: Question, s: int, _travel: float) -> void:
			answer[0] = q.steps[s]["answer_index"]
			runner.lane = answer[0])
		runner.candy_spawned.connect(func(_id: int, lane: int, _travel: float) -> void:
			waiting[0] += 1
			runner.lane = lane)
		runner.candy_passed.connect(func(_id: int, _collected: bool) -> void:
			waiting[0] -= 1
			if waiting[0] == 0:
				runner.lane = answer[0])
	runner.start(pack, level, {}, 7 + level)
	var guard := 0
	while runner.running and guard < 100000:
		runner.advance(frame)
		guard += 1
	t.check(absf(runner.elapsed - 300.0) < 0.05, "mức %d dài 300 giây, đo được %.2f" % [level, runner.elapsed])
	t.check(_shown == 40 and _answered == 40, "mức %d đủ 40 câu, đo được %d/%d" % [level, _shown, _answered])
	t.check(_finished == 1, "kết thúc đúng một lần")
	runner.free()


func _on_shown(_q: Question) -> void: _shown += 1
func _on_candy() -> void: _candies += 1
func _on_finished() -> void: _finished += 1
func _on_result(result: Dictionary) -> void: _result = result
func _on_answered(_q: Question, correct: bool) -> void:
	_answered += 1
	_right += int(correct)


func _check_input(t) -> void:
	var old_level := Session.level
	Session.level = 2
	var scene: Node = load("res://gameplay/run.tscn").instantiate()
	t.add_child(scene)
	await t.get_tree().process_frame
	var runner: StageRunner = scene.get_node("Runner")
	var xs: Array[float] = scene._lane_xs
	var view: Transform2D = t.get_viewport().get_screen_transform()
	for lane: int in [2, 0, 1]:
		_mouse(view * Vector2(xs[lane], 800), true)
		_mouse(view * Vector2(xs[lane], 800), false)
		await t.get_tree().process_frame
		t.check(runner.lane == lane, "chạm vào làn %d, thuyền ở làn %d" % [lane, runner.lane])
	for swipe: Array in [[-250.0, 0], [250.0, 1], [120.0, 2]]:
		var from := Vector2(360, 800)
		_mouse(view * from, true)
		# Máy thật gửi cú vuốt thành nhiều nhịp nhỏ, và bé hay vuốt dài.
		for i in 10:
			var drag := InputEventMouseMotion.new()
			drag.button_mask = MOUSE_BUTTON_MASK_LEFT
			drag.position = view * (from + Vector2(swipe[0] * (i + 1) / 10.0, 0))
			drag.global_position = drag.position
			Input.parse_input_event(drag)
		_mouse(view * (from + Vector2(swipe[0], 0)), false)
		await t.get_tree().process_frame
		t.check(runner.lane == swipe[1], "vuốt %d phải tới làn %d, thuyền ở làn %d" % [swipe[0], swipe[1], runner.lane])
	# Ngón 0 tựa trên màn, ngón 1 vẫn lái được.
	_touch(view * Vector2(xs[2], 900), 0, true)
	_touch(view * Vector2(xs[0], 800), 1, true)
	_touch(view * Vector2(xs[0], 800), 1, false)
	await t.get_tree().process_frame
	t.check(runner.lane == 0, "ngón thứ hai lái được, thuyền ở làn %d" % runner.lane)
	_touch(view * Vector2(xs[2], 900), 0, false)
	scene.queue_free()
	await t.get_tree().process_frame
	Session.level = old_level


func _touch(at: Vector2, index: int, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = at
	event.pressed = pressed
	Input.parse_input_event(event)


func _mouse(at: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = at
	event.pressed = pressed
	Input.parse_input_event(event)
