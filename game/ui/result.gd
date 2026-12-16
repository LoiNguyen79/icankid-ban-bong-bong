extends Control

const BADGES := {
	"first_run": "Chuyến đi đầu tiên", "three_stars": "Đủ 3 sao", "all_candies": "Vua nhặt kẹo",
	"perfect": "Không sai câu nào", "streak_20": "Đúng 20 câu liên tiếp",
}

const STAR_SIZES: Array[float] = [150.0, 190.0, 150.0]
const GOLD := Color("#ffb84a")

var _stage := Node2D.new()
var _front := Node2D.new()
var _banner: Control
var _stars: Array[Control] = []


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Router.go("home")


func _ready() -> void:
	var result := Session.last_result
	if result.is_empty():
		Router.go("home")
		return
	var column := Kit.backdrop(self, "bg-spell", 0.3)
	column.add_theme_constant_override("separation", 14)
	# Ánh sáng nằm sau nội dung, hạt bay nằm trước.
	add_child(_stage)
	move_child(_stage, 2)
	var good: bool = result["stars"] > 0
	_banner = _make_banner("Giỏi lắm!" if good else "Cố lên nhé!")
	column.add_child(_banner)
	var row := Kit.row(column, 6)
	for i in 3:
		var star := Kit.icon("star-empty", STAR_SIZES[i])
		star.size_flags_vertical = Control.SIZE_SHRINK_BEGIN if i == 1 else Control.SIZE_SHRINK_END
		row.add_child(star)
		_stars.append(star)

	var card := Kit.panel(40)
	card.custom_minimum_size.x = 620
	column.add_child(card)
	var facts := VBoxContainer.new()
	facts.add_theme_constant_override("separation", 2)
	card.add_child(facts)
	var score := Kit.label("0 điểm", 62, Kit.BLUE)
	facts.add_child(score)
	if result["is_best"]:
		facts.add_child(Kit.label("Kỷ lục mới!", 32, Kit.PINK))
	var counts := Kit.row(facts, 12)
	counts.add_child(Kit.icon("check", 48))
	counts.add_child(Kit.label("%d/%d" % [result["correct"], result["total"]], 34, Kit.INK))
	counts.add_child(Control.new())
	counts.add_child(Kit.picture(Assets.theme_texture("candy-2"), Vector2(56, 56)))
	counts.add_child(Kit.label("%d/%d" % [result["candies"], Balance.TOTAL_CANDIES], 34, Kit.INK))
	var weak: Array = result["weak"]
	if not weak.is_empty():
		var words: Array[String] = []
		for item: Dictionary in PackLoader.load_pack(result["pack_id"]).get("items", []):
			if weak.has(item["id"]):
				words.append(item["text"])
		var review := Kit.label("Từ cần ôn: " + ", ".join(words), 27, Kit.INK)
		review.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		review.custom_minimum_size.x = 560
		facts.add_child(review)
	var badges: Array = result["new_badges"]
	if not badges.is_empty():
		var names: Array[String] = []
		for badge: String in badges:
			names.append(BADGES.get(badge, badge))
		var prize := Kit.row(column, 12)
		prize.add_child(Kit.icon("medal", 76))
		var text := Kit.label("Huy hiệu mới\n" + ", ".join(names), 28, Kit.YELLOW)
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.custom_minimum_size.x = 480
		prize.add_child(text)
	var again := Kit.button("Chơi lại", Kit.GREEN, Router.go.bind("run"), 46, "replay")
	again.custom_minimum_size = Vector2(360, 108)
	var finish := Kit.row(column, 18)
	finish.add_child(Mascot.create("hippo" if good else "fox", 170))
	finish.add_child(again)
	again.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var actions := Kit.row(column)
	actions.add_child(Kit.button("Xếp hạng", Kit.PINK, Router.go.bind("ranking"), 30, "trophy"))
	actions.add_child(Kit.button("Màn chính", Kit.BLUE, Router.go.bind("home"), 30, "home"))
	add_child(_front)
	_celebrate(result, column, score, good)


func _make_banner(text: String) -> Control:
	var node := Kit.picture(Assets.theme_texture("banner"), Vector2(660, 227))
	var shine := ShaderMaterial.new()
	shine.shader = preload("res://ui/shine.gdshader")
	node.material = shine
	var title := Kit.label(text, 70, Color.WHITE)
	title.add_theme_constant_override("outline_size", 18)
	title.add_theme_color_override("font_outline_color", Color("#8f1220"))
	node.add_child(title)
	title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title.offset_bottom = -26
	return node


## Sao lớn bung ra giữa màn, rồi banner bật sáng và từng sao rơi vào chỗ.
func _celebrate(result: Dictionary, column: Control, score: Label, good: bool) -> void:
	# Chặn chạm trong lúc diễn, để bé đang lái dở không bấm nhầm nút.
	var shield := Control.new()
	add_child(shield)
	shield.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.modulate.a = 0.0
	# Chờ bố cục xếp xong mới biết chỗ của banner và sao.
	await _wait(0.05)

	var middle := size / 2 - Vector2(0, 60)
	Assets.sfx("celebrate")
	var halo := _turning_rays(middle, 1300.0)
	var big := Fx.picture(_front, "big-star", middle, 470.0)
	var full := big.scale
	big.scale = Vector2.ZERO
	big.rotation = -1.2
	var grow := big.create_tween().set_parallel()
	grow.tween_property(big, "scale", full, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	grow.tween_property(big, "rotation", 0.0, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await _wait(0.45)
	Fx.flash(_stage, middle, 1300.0, 0.7)
	await _wait(0.55)
	var pop := big.create_tween().set_parallel()
	pop.tween_property(big, "scale", full * 1.7, 0.2).set_ease(Tween.EASE_OUT)
	pop.tween_property(big, "modulate:a", 0.0, 0.2)
	pop.chain().tween_callback(big.queue_free)
	Assets.sfx("star", 0.85)
	Fx.flash(_front, middle, 1500.0, 0.6)
	Fx.burst(_front, "big-star", middle, 26, 120.0, 1250.0, 1.3)
	Fx.burst(_front, "sparkle", middle, 30, 80.0, 1000.0, 1.1)
	Fx.burst(_front, "petal", middle, 24, 58.0, 820.0, 1.5)
	halo.create_tween().tween_property(halo, "modulate:a", 0.0, 0.4)

	create_tween().tween_property(column, "modulate:a", 1.0, 0.25)
	_light_up_banner()
	await _wait(0.5)
	for i: int in result["stars"]:
		_land_star(i)
		await _wait(0.38)
	create_tween().tween_method(func(value: int) -> void: score.text = "%d điểm" % value,
		0, int(result["score"]), 0.6)
	shield.queue_free()
	Assets.speak({"audio": "great-job" if good else "try-again", "text": "Great job!" if good else "Try again!"})


func _light_up_banner() -> void:
	var at := _center(_banner)
	var rays := _turning_rays(at, 1150.0)
	rays.modulate.a = 0.0
	rays.create_tween().tween_property(rays, "modulate:a", 0.75, 0.4)
	var glow := Fx.light(_stage, "glow", at, 1000.0)
	glow.modulate = Color(GOLD, 0.0)
	var breathe := glow.create_tween()
	breathe.tween_property(glow, "modulate:a", 0.9, 0.25)
	breathe.tween_property(glow, "modulate:a", 0.45, 0.6)
	_banner.pivot_offset = _banner.size / 2
	_banner.scale = Vector2(0.2, 0.2)
	_banner.create_tween().tween_property(_banner, "scale", Vector2.ONE, 0.5) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var sweep := _banner.create_tween().set_loops()
	sweep.tween_interval(0.5)
	sweep.tween_method(func(value: float) -> void:
		(_banner.material as ShaderMaterial).set_shader_parameter("sweep", value), 0.0, 1.0, 0.9)
	sweep.tween_interval(2.0)


func _land_star(index: int) -> void:
	var star: TextureRect = _stars[index]
	star.texture = Assets.icon("star")
	star.pivot_offset = star.size / 2
	star.scale = Vector2.ONE * 2.6
	star.modulate.a = 0.0
	var tween := star.create_tween().set_parallel()
	tween.tween_property(star, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(star, "modulate:a", 1.0, 0.12)
	Assets.sfx("star", 1.0 + index * 0.14)
	var at := _center(star)
	Fx.flash(_stage, at, 460.0)
	Fx.burst(_front, "sparkle", at, 14, 54.0, 560.0, 0.7)


func _turning_rays(at: Vector2, width: float) -> Sprite2D:
	var rays := Fx.light(_stage, "rays", at, width)
	rays.self_modulate = GOLD
	rays.create_tween().set_loops().tween_property(rays, "rotation", TAU, 24.0).from(0.0)
	return rays


func _center(node: Control) -> Vector2:
	return node.global_position + node.size * node.scale / 2 - global_position


## Đếm giờ bằng tween của chính màn này, nên rời màn thì phần diễn còn lại dừng theo.
func _wait(seconds: float) -> Signal:
	var tween := create_tween()
	tween.tween_interval(seconds)
	return tween.finished
