class_name RoundRunner
extends Node2D
## Điều phối toàn bộ màn chơi Bong Bóng Giải Cứu:
## Làm quen (tùy chọn) -> 4 Vòng giải cứu mascot -> Bắn FPS -> Màn kết quả.

enum Phase { LEARN, ROUND_INTRO, PLAYING, RESCUE_BANNER, FINISHED }

var _sky: SkyBg
var _mascot: TetheredMascot
var _gun: FpsGun
var _bubbles_root: Node2D
var _hud: Node

var _pack: Dictionary = {}
var _director: RoundDirector
var _phase: Phase = Phase.LEARN
var _round_index := 0
var _question_in_round := 0
var _round_total_questions := 8
var _round_perfect := true
var _current_q: Question = null
var _current_step := 0
var _question_had_miss := false
var _misses_on_step := 0
var _busy := false
var _bubbles: Array[BubbleItem] = []
var _learn_bubbles: Array[BubbleItem] = []
var _learn_page := 0
var _float_texts: Array[Dictionary] = []
var _t := 0.0
var _font_extra: Font


func _ready() -> void:
	get_viewport().snap_2d_transforms_to_pixel = false  # tắt để bóng và mascot trôi mượt
	_font_extra = load("res://ui/fonts/Baloo2-ExtraBold.ttf") as Font
	if _font_extra == null:
		_font_extra = ThemeDB.fallback_font

	_sky = SkyBg.new()
	_sky.gameplay = true
	add_child(_sky)

	_mascot = TetheredMascot.new()
	add_child(_mascot)

	_bubbles_root = Node2D.new()
	add_child(_bubbles_root)

	_gun = FpsGun.new()
	add_child(_gun)

	var hud_scene := load("res://ui/hud.tscn") as PackedScene
	if hud_scene:
		_hud = hud_scene.instantiate()
		add_child(_hud)
		if _hud.has_signal("replay_audio_requested"):
			_hud.connect("replay_audio_requested", _on_replay_audio)
		if _hud.has_signal("skip_learn_requested"):
			_hud.connect("skip_learn_requested", _start_round.bind(0))

	Session.select_default_profile()
	_pack = PackLoader.load_pack(Session.pack_id)
	if _pack.is_empty():
		var packs := PackLoader.list_packs()
		if not packs.is_empty():
			Session.pack_id = str(packs[0]["id"])
			_pack = PackLoader.load_pack(Session.pack_id)

	var weak: Dictionary = SaveStore.profile(Session.profile_id).get("weak", {})
	_director = RoundDirector.new().setup(_pack, Session.level, weak)
	Assets.preload_pack_images(_pack)
	Assets.word_texture_ready.connect(_on_word_texture_ready)

	Assets.play_music()
	Events.run_started.emit(Session.pack_id, Session.level, _director.question_count(), _director.round_count())

	if Session.skip_learn:
		_start_round(0)
	else:
		_start_learn_phase()


func _start_learn_phase() -> void:
	_phase = Phase.LEARN
	_clear_bubbles()
	_mascot.visible = false
	_sky.set_round(0)
	_sky.set_warning(0.0)
	if _hud and _hud.has_method("show_learn_bar"):
		_hud.show_learn_bar(str(_pack.get("title_vi", _pack.get("title", "Làm quen từ mới"))))
	var items := _director.all_items()
	# Nhiều từ thì chia đều thành các trang, mỗi trang tối đa 8 bóng
	var pages := maxi(1, ceili(items.size() / 8.0))
	var per_page := ceili(float(items.size()) / pages)
	var first := _learn_page * per_page
	var count := mini(items.size() - first, per_page)
	if pages > 1 and _hud and _hud.has_method("show_learn_bar"):
		_hud.show_learn_bar("%d/%d" % [_learn_page + 1, pages])
	var vp := get_viewport_rect().size
	var portrait := vp.y > vp.x
	var cols := 2 if portrait else (3 if count == 6 else 4)
	var rows := ceili(float(count) / float(cols))
	for i in count:
		var it := items[first + i]
		var b := BubbleItem.new()
		var col_i := i % cols
		var row_i := i / cols
		if portrait:
			var x_start := vp.x * 0.30
			var x_step := vp.x * 0.40
			var y_start := 300.0
			var y_step := 196.0
			b.position = Vector2(x_start + col_i * x_step, y_start + row_i * y_step)
		else:
			b.position = Vector2(640.0 + (col_i - (cols - 1) * 0.5) * 272.0, 278.0 + row_i * 208.0)
		b.configure(i, BubbleItem.ContentMode.LEARN, str(it["id"]), str(it["text"]), Assets.word_texture(it), true, i, str(it.get("vi", "")))
		if portrait:
			b.radius = 74.0
		_bubbles_root.add_child(b)
		_learn_bubbles.append(b)
	# Không tự đọc: chỉ đọc từ khi bé bắn trúng bóng (_on_learn_bubble_hit)


func _start_round(idx: int) -> void:
	if idx >= _director.round_count():
		_finish_run()
		return
	_clear_bubbles()
	_round_index = idx
	_question_in_round = 0
	_round_perfect = true
	var cfg := _director.round_config(idx)
	_round_total_questions = int(cfg.get("count", 8))
	var who := str(cfg.get("mascot", "hedgehog"))
	var mode := int(cfg.get("mode", Balance.RoundMode.LISTEN_IMAGE))

	_sky.set_round(idx)
	_sky.set_warning(0.0)
	_mascot.visible = true
	_mascot.set_mascot(who)
	_mascot.set_altitude_immediate(Balance.START_ALTITUDE)

	Events.round_started.emit(idx, who, mode, _round_total_questions)
	Events.mascot_altitude_changed.emit(_mascot.altitude)

	_phase = Phase.ROUND_INTRO
	if _hud and _hud.has_method("show_banner"):
		_hud.show_banner(str(cfg.get("title", "Vòng %d" % (idx + 1))), str(cfg.get("hint", "")), 1.35)
	_mascot_chirp(who)
	get_tree().create_timer(1.35).timeout.connect(func() -> void:
		if _phase == Phase.ROUND_INTRO:
			_phase = Phase.PLAYING
			_next_question())


func _next_question() -> void:
	if _question_in_round >= _round_total_questions:
		_complete_round()
		return
	_current_q = _director.next_question(_round_index)
	if _current_q == null:
		_complete_round()
		return
	_current_step = 0
	_question_had_miss = false
	_misses_on_step = 0
	_busy = false
	Events.question_shown.emit(_current_q)
	if _hud and _hud.has_method("set_question"):
		_hud.set_question(_current_q, _current_step, _question_in_round + 1, _round_total_questions)
	_speak_prompt()
	_spawn_step_bubbles()


func _speak_prompt() -> void:
	Assets.speak(_current_q.spoken_prompt())


func _spawn_step_bubbles() -> void:
	_clear_bubbles()
	var step: Dictionary = _current_q.steps[_current_step]
	var choices: Array = step["choices"]
	var answer_idx: int = int(step["answer_index"])
	var count := choices.size()
	var mode := _bubble_content_mode(_current_q.kind)
	var positions := _arc_positions(count)

	for i in count:
		var val := str(choices[i])
		var label := val
		var tex: Texture2D = null
		if _current_q.fixed:
			if mode == BubbleItem.ContentMode.IMAGE:
				tex = Assets.word_texture({"image": val})
		elif mode == BubbleItem.ContentMode.IMAGE or mode == BubbleItem.ContentMode.WORD:
			var it := _director.item_by_id(val)
			label = str(it.get("text", val))
			if mode == BubbleItem.ContentMode.IMAGE:
				tex = Assets.word_texture(it)
				if tex == null:
					# Nếu bộ từ tự cập nhật chưa kèm ảnh PNG, hiển thị nghĩa tiếng Việt rõ ràng
					label = str(it.get("vi", label))
		var b := BubbleItem.new()
		b.position = positions[i]
		b.configure(i, mode, val, label, tex, i == answer_idx, i + _round_index)
		if _current_q.fixed:
			b.radius = 90.0
			b.big_picture = true
		elif Session.is_portrait() and count >= 4:
			b.radius = 68.0
		_bubbles_root.add_child(b)
		_bubbles.append(b)
	_sync_tethers()


func _arc_positions(count: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var vp := get_viewport_rect().size
	var portrait := vp.y > vp.x
	var cx := vp.x * 0.5
	# Luôn neo chùm bong bóng CAO HẲN phía trên đầu mascot (cách tâm mascot >= 195-235px) để KHÔNG BAO GIỜ che mặt mascot!
	var mascot_y := _mascot.position.y
	var big := _current_q != null and _current_q.fixed
	if portrait and big and count >= 4:
		# Bốn bóng to xếp hai hàng, hàng dưới dang rộng hai bên đầu mascot
		var low_y := maxf(474.0, mascot_y - 178.0)
		var high_y := maxf(270.0, low_y - 206.0)
		out.append(Vector2(cx - 106.0, high_y))
		out.append(Vector2(cx + 106.0, high_y))
		out.append(Vector2(cx - 206.0, low_y))
		out.append(Vector2(cx + 206.0, low_y))
		return out
	if portrait:
		var top_limit := 270.0 if big else 252.0
		var center_y := maxf(top_limit, mascot_y - 255.0)
		var side_y := maxf(top_limit + 44.0, mascot_y - 198.0)
		if count == 2:
			out.append(Vector2(cx - 148.0, center_y + 18.0))
			out.append(Vector2(cx + 148.0, center_y + 18.0))
		elif count == 3:
			var spread := 206.0 if big else 196.0
			out.append(Vector2(cx - spread, side_y))
			out.append(Vector2(cx, center_y))
			out.append(Vector2(cx + spread, side_y))
		else:
			out.append(Vector2(cx - 216.0, side_y + 20.0))
			out.append(Vector2(cx - 82.0, center_y))
			out.append(Vector2(cx + 82.0, center_y))
			out.append(Vector2(cx + 216.0, side_y + 20.0))
		return out
	# Desktop 1280x720: bong bóng luôn nằm trong vùng thoáng giữa thẻ câu hỏi (y=105) và đỉnh đầu mascot!
	var d_top := 200.0 if big else 178.0
	var d_center_y := maxf(d_top, mascot_y - 218.0)
	var d_side_y := maxf(d_top + 28.0, mascot_y - 182.0)
	if count == 2:
		out.append(Vector2(cx - 205.0, d_side_y))
		out.append(Vector2(cx + 205.0, d_side_y))
	elif count == 3:
		out.append(Vector2(cx - 295.0, d_side_y))
		out.append(Vector2(cx, d_center_y))
		out.append(Vector2(cx + 295.0, d_side_y))
	else:
		out.append(Vector2(cx - 385.0, d_side_y + 12.0))
		out.append(Vector2(cx - 135.0, d_center_y))
		out.append(Vector2(cx + 135.0, d_center_y))
		out.append(Vector2(cx + 385.0, d_side_y + 12.0))
	return out


func _bubble_content_mode(kind: Question.Kind) -> BubbleItem.ContentMode:
	match kind:
		Question.Kind.LISTEN_IMAGE:
			return BubbleItem.ContentMode.IMAGE
		Question.Kind.SPELL_LETTERS:
			return BubbleItem.ContentMode.LETTER
		_:
			return BubbleItem.ContentMode.WORD


func _sync_tethers() -> void:
	var anchors: Array[Vector2] = []
	for b in _bubbles:
		if not b.popped:
			anchors.append(b.knot_global_pos())
	_mascot.bubble_anchors = anchors


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if event is InputEventMouseMotion:
		_update_aim((event as InputEventMouseMotion).position)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_update_aim(mb.position)
			_fire_at_cursor(mb.position)
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_update_aim(st.position)
			_fire_at_cursor(st.position)
	elif event is InputEventKey and (event as InputEventKey).pressed:
		var kc := (event as InputEventKey).keycode
		if kc == KEY_SPACE or kc == KEY_R:
			_on_replay_audio()
		elif kc >= KEY_1 and kc <= KEY_4 and _phase == Phase.PLAYING and not _busy:
			var idx := kc - KEY_1
			if idx < _bubbles.size() and not _bubbles[idx].popped:
				_update_aim(_bubbles[idx].global_position)
				_fire_at_cursor(_bubbles[idx].global_position)


func _update_aim(screen_pos: Vector2) -> void:
	var active_list := _learn_bubbles if _phase == Phase.LEARN else _bubbles
	var locked_b: BubbleItem = null
	for b in active_list:
		var hit := b.contains_point(screen_pos)
		b.hovered = hit
		if hit:
			locked_b = b
	if locked_b != null:
		# Aim-assist nhẹ giúp trẻ tiểu học khóa tâm ngắm cực mượt
		_gun.set_aim(locked_b.global_position, true)
	else:
		_gun.set_aim(screen_pos, false)


func _fire_at_cursor(screen_pos: Vector2) -> void:
	if _phase == Phase.LEARN:
		for b in _learn_bubbles:
			if b.contains_point(screen_pos):
				var target_b := b
				_gun.fire_at(target_b.global_position, func() -> void:
					_on_learn_bubble_hit(target_b))
				return
		_gun.fire_at(screen_pos, Callable())
		return

	if _phase != Phase.PLAYING or _busy:
		return
	var target: BubbleItem = null
	for b in _bubbles:
		if b.contains_point(screen_pos):
			target = b
			break
	if target != null:
		_busy = true
		var chosen := target
		_gun.fire_at(chosen.global_position, func() -> void:
			_resolve_shot(chosen))
	else:
		_gun.fire_at(screen_pos, Callable())


func _on_learn_bubble_hit(b: BubbleItem) -> void:
	if b.popped:
		return
	b.trigger_pop()
	Assets.sfx("pop", randf_range(0.95, 1.15))
	var it := _director.item_by_id(b.choice_value)
	Assets.speak(it)
	_spawn_float_text(b.global_position, "%s · %s" % [str(it.get("text", "")), str(it.get("vi", ""))], Color("#0058A4"))
	var remaining := 0
	for lb in _learn_bubbles:
		if not lb.popped:
			remaining += 1
	if remaining == 0:
		var total := _director.all_items().size()
		var per_page := ceili(float(total) / maxi(1, ceili(total / 8.0)))
		get_tree().create_timer(0.85).timeout.connect(func() -> void:
			if _phase != Phase.LEARN:
				return
			_learn_page += 1
			if _learn_page * per_page < total:
				_start_learn_phase()
			else:
				_start_round(0))


func _resolve_shot(b: BubbleItem) -> void:
	if _phase != Phase.PLAYING or b == null or b.popped:
		_busy = false
		return
	if b.is_correct:
		b.trigger_pop()
		Assets.sfx("pop", randf_range(1.0, 1.18))
		_sky.burst_confetti(b.global_position, 14)
		_sync_tethers()
		_current_step += 1
		if _current_step < _current_q.steps.size():
			# Bước ghép chữ tiếp theo trong cùng câu
			_spawn_float_text(b.global_position, "Đúng rồi!", Color("#4B9C1A"))
			if _hud and _hud.has_method("set_question"):
				_hud.set_question(_current_q, _current_step, _question_in_round + 1, _round_total_questions)
			# Hạ mascot xuống một chút sau mỗi chữ ghép đúng
			_mascot.set_target_altitude(maxf(0.12, _mascot.altitude - 0.06))
			Events.mascot_altitude_changed.emit(_mascot.altitude)
			get_tree().create_timer(0.32).timeout.connect(func() -> void:
				if _phase == Phase.PLAYING:
					_misses_on_step = 0
					_busy = false
					_spawn_step_bubbles())
		else:
			# Hoàn thành trọn câu hỏi!
			var was_clean := not _question_had_miss
			_director.report(_current_q, was_clean)
			Events.question_answered.emit(_current_q, was_clean)
			var pts := Balance.question_points(ScoreKeeper.streak) if was_clean else 0
			_spawn_float_text(b.global_position, "+%d" % pts if pts > 0 else "Hoàn thành!", Color("#FF9800") if pts > 0 else Color("#4B9C1A"))
			_question_in_round += 1
			var remain_ratio := float(_round_total_questions - _question_in_round) / float(maxi(_round_total_questions, 1))
			_mascot.set_target_altitude(remain_ratio * Balance.START_ALTITUDE)
			Events.mascot_altitude_changed.emit(_mascot.target_altitude)
			var pause := 0.45
			if _current_q.fixed:
				# Đọc trọn lời mẫu rồi mới sang câu sau
				Assets.speak(_current_q.model)
				pause = maxf(pause, Assets.voice_length(_current_q.model) + 0.35)
			elif ScoreKeeper.streak > 0 and ScoreKeeper.streak % 4 == 0:
				Assets.speak_clip("great-job")
			get_tree().create_timer(pause, false).timeout.connect(func() -> void:
				if _phase == Phase.PLAYING:
					_next_question())
	else:
		# Bắn nhầm bong bóng sai: nảy đàn hồi + mascot bay nhích lên (không Game Over!)
		b.trigger_boing()
		Assets.sfx("boing", randf_range(0.92, 1.05))
		_question_had_miss = true
		_misses_on_step += 1
		_spawn_float_text(b.global_position, "Thử lại nhé!", Color("#FF2F7D"))
		_mascot.set_target_altitude(minf(1.0, _mascot.target_altitude + Balance.WRONG_PENALTY_ALTITUDE))
		Events.mascot_altitude_changed.emit(_mascot.target_altitude)
		if _misses_on_step >= (2 if Session.level == 1 else 3):
			_highlight_correct_bubble()
			_speak_prompt()
		_busy = false


func _highlight_correct_bubble() -> void:
	for b in _bubbles:
		if b.is_correct and not b.popped:
			b.hinted = true


func _trigger_owl_assist() -> void:
	_round_perfect = false
	_mascot.set_target_altitude(Balance.SAFE_ASSIST_ALTITUDE)
	_mascot.trigger_owl_assist()
	Assets.sfx("owl_help")
	_highlight_correct_bubble()
	if _current_q:
		_speak_prompt()
	var vp := get_viewport_rect().size
	_spawn_float_text(Vector2(vp.x * 0.5, vp.y * 0.30), "Cô Cú hỗ trợ hạ thấp rồi!", Color("#0058A4"))
	Events.owl_assisted.emit(_round_index)


func _complete_round() -> void:
	_phase = Phase.RESCUE_BANNER
	_clear_bubbles()
	_mascot.bubble_anchors = []
	_mascot.trigger_celebrate()
	_sky.set_warning(0.0)
	var vp := get_viewport_rect().size
	_sky.burst_confetti(Vector2(vp.x * 0.5, vp.y * 0.56), 55)
	Assets.sfx("rescue")
	var cfg := _director.round_config(_round_index)
	var who := str(cfg.get("mascot", "hedgehog"))
	_mascot_chirp(who)
	Events.mascot_rescued.emit(_round_index, who, _round_perfect)
	var bonus_txt := "Giải cứu hoàn hảo! +%d điểm" % Balance.POINTS_RESCUE_BONUS if _round_perfect else "Đã đưa bạn đáp đất an toàn!"
	if _hud and _hud.has_method("show_banner"):
		_hud.show_banner("Cứu thành công!", bonus_txt, 1.9)
	get_tree().create_timer(2.0).timeout.connect(func() -> void:
		if _phase == Phase.RESCUE_BANNER:
			_start_round(_round_index + 1))


func _finish_run() -> void:
	_phase = Phase.FINISHED
	_clear_bubbles()
	Assets.sfx("finish")
	Events.result_ready.connect(_on_result_ready, CONNECT_ONE_SHOT)
	Events.run_finished.emit()


func _on_result_ready(result: Dictionary) -> void:
	Router.go_result(result)


func _on_replay_audio() -> void:
	if _phase == Phase.PLAYING and _current_q:
		_speak_prompt()


func _on_word_texture_ready(_img_key: String) -> void:
	# Nếu ảnh ngoài tải xong sau khi bong bóng/thẻ gợi ý đã vẽ, cập nhật trực tiếp ngay lập tức
	if _phase == Phase.PLAYING and _current_q:
		if _hud and _hud.has_method("set_question"):
			_hud.set_question(_current_q, _current_step, _question_in_round + 1, _round_total_questions)
		for b in _bubbles:
			if not b.popped and b.content_mode == BubbleItem.ContentMode.IMAGE:
				var it := {"image": b.choice_value} if _current_q.fixed else _director.item_by_id(b.choice_value)
				var tex := Assets.word_texture(it)
				if tex:
					b.texture = tex
					b.queue_redraw()
	elif _phase == Phase.LEARN:
		for lb in _learn_bubbles:
			if not lb.popped:
				var it := _director.item_by_id(lb.choice_value)
				var tex := Assets.word_texture(it)
				if tex:
					lb.picture = tex
					lb.queue_redraw()


func _mascot_chirp(who: String) -> void:
	var map := {"fox": "mascot_cao", "owl": "mascot_cu", "hippo": "mascot_hama", "monkey": "mascot_khi", "hedgehog": "mascot_nhim"}
	if map.has(who):
		Assets.sfx(map[who])


func _clear_bubbles() -> void:
	for b in _bubbles:
		if is_instance_valid(b):
			b.queue_free()
	_bubbles.clear()
	for b in _learn_bubbles:
		if is_instance_valid(b):
			b.queue_free()
	_learn_bubbles.clear()


func _spawn_float_text(pos: Vector2, text: String, col: Color) -> void:
	_float_texts.append({"pos": pos, "text": text, "col": col, "age": 0.0, "life": 0.95})


func _process(delta: float) -> void:
	_t += delta
	if _phase == Phase.PLAYING:
		# Trôi nhẹ lên trời theo thời gian + đung đưa bong bóng theo gió (Vòng 4 lắc nhiều hơn)
		var drift := Balance.DRIFT_UP_LEVEL_1 if Session.level == 1 else Balance.DRIFT_UP_LEVEL_2
		if _round_index == 3:
			drift *= 1.25
		if _current_q and _current_q.fixed and (_busy or Assets.is_speaking()):
			drift = 0.0  # chờ nghe hết đề hoặc lời mẫu, mascot không bay lên
		_mascot.target_altitude = minf(1.0, _mascot.target_altitude + drift * delta)
		_sky.set_warning(_mascot.altitude)
		Events.mascot_altitude_changed.emit(_mascot.altitude)
		if _mascot.altitude >= 0.98:
			_trigger_owl_assist()
		var targets := _arc_positions(_bubbles.size())
		var wind_amp := 26.0 if _round_index == 3 else (18.0 if Session.level == 2 else 14.0)
		var bob_amp := 15.0 if _round_index == 3 else 12.0
		for i in _bubbles.size():
			var b := _bubbles[i]
			if not b.popped and i < targets.size():
				var ph := _t * (1.85 + i * 0.18) + i * 1.45
				var wave := Vector2(sin(ph) * wind_amp, cos(ph * 1.25) * bob_amp)
				b.position = b.position.lerp(targets[i] + wave, minf(1.0, delta * 5.5))
				b.rotation = sin(ph * 0.95) * 0.10
		_sync_tethers()
	elif _phase == Phase.LEARN:
		for i in _learn_bubbles.size():
			var lb := _learn_bubbles[i]
			if not lb.popped:
				var ph := _t * (1.9 + i * 0.15) + i * 1.1
				lb.position.y += sin(ph) * 22.0 * delta
				lb.position.x += cos(ph * 0.8) * 10.0 * delta
				lb.rotation = sin(ph * 0.9) * 0.09

	var keep: Array[Dictionary] = []
	for ft in _float_texts:
		ft["age"] = float(ft["age"]) + delta
		ft["pos"] = (ft["pos"] as Vector2) + Vector2(0, -56.0 * delta)
		if float(ft["age"]) < float(ft["life"]):
			keep.append(ft)
	_float_texts = keep
	queue_redraw()


func _draw() -> void:
	for ft in _float_texts:
		var a := 1.0 - float(ft["age"]) / float(ft["life"])
		var txt := str(ft["text"])
		var pos: Vector2 = ft["pos"]
		var col: Color = ft["col"]
		col.a = a
		var m := _font_extra.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 30)
		var draw_p := Vector2(pos.x - m.x * 0.5, pos.y)
		var out_c := Color(1, 1, 1, a)
		for off in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2)]:
			draw_string(_font_extra, draw_p + off, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, out_c)
		draw_string(_font_extra, draw_p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, col)
