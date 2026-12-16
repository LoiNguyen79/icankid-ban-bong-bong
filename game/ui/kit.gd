class_name Kit
## Khối dựng giao diện tạm cho bản chơi thử. Sẽ thay bằng thiết kế đã duyệt ở bước 3.

const BLUE := Color("#0058a4")
const GREEN := Color("#8dc540")
const YELLOW := Color("#fbb315")
const PINK := Color("#e13b8e")
const INK := Color("#1c2b4a")
const CREAM := Color("#fff6e0")
const MASCOTS := {"fox": "🦊", "owl": "🦉", "monkey": "🐵", "hedgehog": "🦔", "hippo": "🦛"}


static func label(text: String, size: int, color := Color.WHITE) -> Label:
	return Placeholder.text(text, size, color)


static func box(color: Color, radius := 24) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(16)
	return style


static func button(text: String, color: Color, action: Callable, size := 30) -> Button:
	var node := Button.new()
	node.text = text
	node.custom_minimum_size = Vector2(96, 76)
	node.focus_mode = Control.FOCUS_NONE
	node.add_theme_font_size_override("font_size", size)
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		node.add_theme_stylebox_override(state, box(color.darkened(0.15) if state == "pressed" else color))
	var ink := INK if color.get_luminance() > 0.35 else Color.WHITE
	for state: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		node.add_theme_color_override(state, ink)
	node.pressed.connect(action)
	return node


static func backdrop(parent: Control) -> VBoxContainer:
	parent.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var color := ColorRect.new()
	color.color = Color("#12305f")
	parent.add_child(color)
	color.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	parent.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 20)
	center.add_child(column)
	return column


static func row(parent: Control, gap := 16) -> HBoxContainer:
	var node := HBoxContainer.new()
	node.alignment = BoxContainer.ALIGNMENT_CENTER
	node.add_theme_constant_override("separation", gap)
	parent.add_child(node)
	return node
