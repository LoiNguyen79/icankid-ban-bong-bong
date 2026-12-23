class_name Mascot
extends Control
## Mascot chuyển động từ tấm lưới Spine (hỗ trợ đổi animation: bay lơ lửng _float, ăn mừng _happy, mặc định).

var _sheet: Texture2D
var _meta := {}
var _time := 0.0
var _target_height := 150.0


static func create(who: String, height: float) -> Mascot:
	var node := Mascot.new()
	node._target_height = height
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.play_anim(who)
	return node


func play_anim(anim_key: String, fallback_key := "") -> void:
	var key := anim_key
	if not ResourceLoader.exists("res://mascots/%s.png" % key) or not FileAccess.file_exists("res://mascots/%s.json" % key):
		if not fallback_key.is_empty() and ResourceLoader.exists("res://mascots/%s.png" % fallback_key):
			key = fallback_key
		else:
			var base := anim_key.split("_")[0]
			if ResourceLoader.exists("res://mascots/%s.png" % base):
				key = base
	_sheet = load("res://mascots/%s.png" % key) as Texture2D
	var meta_path := "res://mascots/%s.json" % key
	if FileAccess.file_exists(meta_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
		if parsed is Dictionary:
			_meta = parsed as Dictionary
	if _meta.has("width") and _meta.has("height"):
		var w := _target_height * float(_meta["width"]) / maxf(1.0, float(_meta["height"]))
		var h := _target_height
		var max_w := _target_height * 1.45
		if w > max_w:
			var sc := max_w / w
			w *= sc
			h *= sc
		custom_minimum_size = Vector2(w, h)
		size = custom_minimum_size
		pivot_offset = custom_minimum_size * 0.5
	_time = randf() * 1.5
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if _sheet == null or _meta.is_empty():
		return
	var frames := maxi(1, int(_meta.get("frames", 1)))
	var fps := maxf(1.0, float(_meta.get("fps", 15.0)))
	var frame := int(_time * fps) % frames
	var cols := maxi(1, int(_meta.get("cols", 1)))
	var cell := Vector2(float(_meta["width"]), float(_meta["height"]))
	@warning_ignore("integer_division")
	var at := Vector2(frame % cols, frame / cols) * cell
	var fit := custom_minimum_size
	draw_texture_rect_region(_sheet, Rect2((size - fit) * 0.5, fit), Rect2(at, cell))
