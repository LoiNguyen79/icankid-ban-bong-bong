extends Node
## Công cụ xem thử: tự chơi và chụp màn hình. Chạy: godot --path game res://tests/shots.tscn -- <thư mục ảnh> <mức>

var _dir := ""
var _n := 0
var _answer := 0
var _runner: StageRunner


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	_dir = args[0]
	Session.level = int(args[1])
	get_parent().remove_child.call_deferred(self)
	await tree_exited
	Engine.get_main_loop().root.add_child(self)
	_play.call_deferred()


func _play() -> void:
	Router.go("home")
	await _shot("home-new")
	Session.profile_id = SaveStore.add_profile("Bin", "fox", Session.level)
	Router.go("home")
	await _shot("home")
	Router.go("run")
	await _wait(0.5)
	_runner = get_tree().current_scene.get_node("Runner")
	_runner.step_started.connect(func(q: Question, s: int, _t: float) -> void:
		_answer = q.steps[s]["answer_index"])
	await _shot("intro")
	get_tree().current_scene.get_node("Hud").pause()
	await _shot("pause")
	_resume()
	var last := -1
	while _runner.stage < Balance.Stage.OUTRO:
		if _runner.stage != last:
			last = _runner.stage
			if last > Balance.Stage.INTRO:
				for i in 3:
					await _wait(1.6)
					get_tree().current_scene._set_lane(_answer if i < 2 else 0)
					await _shot("stage%d-%d" % [last, i])
		_resume()
		Engine.time_scale = 12.0
		get_tree().current_scene._set_lane(_answer)
		await get_tree().process_frame
		Engine.time_scale = 1.0
	await _shot("outro")
	await _wait(5.5)
	await _shot("result")
	Router.go("ranking")
	await _shot("ranking")
	get_tree().quit()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true).timeout


func _shot(title: String) -> void:
	await _wait(0.5)
	if title != "pause":
		_resume()
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_n += 1
	get_viewport().get_texture().get_image().save_png("%s/%02d-%s.png" % [_dir, _n, title])


## Cửa sổ mất tiêu điểm thì game tự tạm dừng; máy tự chơi phải mở lại.
func _resume() -> void:
	if not get_tree().paused:
		return
	get_tree().paused = false
	var hud := get_tree().current_scene.get_node_or_null("Hud")
	if hud and is_instance_valid(hud._pause):
		hud._pause.queue_free()
