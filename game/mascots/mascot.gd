class_name Mascot
extends Control
## Mascot chuyển động, chạy từ tấm lưới hình mascots/<tên>.png.

var _sheet: Texture2D
var _meta := {}
var _time := 0.0


## who: "fox", "owl", "monkey", "hedgehog", "hippo".
static func create(who: String, height: float) -> Mascot:
	var node := Mascot.new()
	node._sheet = load("res://mascots/%s.png" % who)
	node._meta = JSON.parse_string(FileAccess.get_file_as_string("res://mascots/%s.json" % who))
	node.custom_minimum_size = Vector2(height * node._meta["width"] / node._meta["height"], height)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var frame := int(_time * _meta["fps"]) % int(_meta["frames"])
	var cols := int(_meta["cols"])
	var cell := Vector2(_meta["width"], _meta["height"])
	@warning_ignore("integer_division")
	var at := Vector2(frame % cols, frame / cols) * cell
	var fit := custom_minimum_size
	draw_texture_rect_region(_sheet, Rect2((size - fit) / 2, fit), Rect2(at, cell))
