class_name Kit
## Khối dựng giao diện theo thiết kế đã duyệt ở Cổng 3.

const BLUE := Color("#0058a4")
const GREEN := Color("#8dc540")
const YELLOW := Color("#fbb315")
const PINK := Color("#e13b8e")
const INK := Color("#14305f")
const CREAM := Color("#fff5dc")
const NIGHT := Color("#0b2a5b")
const MASCOTS: Array[String] = ["fox", "owl", "monkey", "hedgehog", "hippo"]


static func label(text: String, size: int, color := Color.WHITE) -> Label:
	var node := Placeholder.text(text, size, color)
	# Chữ sáng nằm trên nền trời thì thêm viền đậm cho dễ đọc.
	if color.get_luminance() > 0.45:
		node.add_theme_constant_override("outline_size", maxi(6, int(size * 0.22)))
		node.add_theme_color_override("font_outline_color", NIGHT)
	return node


static func picture(texture: Texture2D, size: Vector2) -> TextureRect:
	var node := TextureRect.new()
	node.texture = texture
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.custom_minimum_size = size
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func icon(icon_name: String, size: float) -> TextureRect:
	return picture(Assets.icon(icon_name), Vector2(size, size))


static func avatar(mascot: String, size: float) -> TextureRect:
	return icon("avatar-" + (mascot if mascot in MASCOTS else "fox"), size)


static func stars(count: int, size: float) -> HBoxContainer:
	var node := HBoxContainer.new()
	node.add_theme_constant_override("separation", int(size * 0.08))
	node.alignment = BoxContainer.ALIGNMENT_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 3:
		node.add_child(icon("star" if i < count else "star-empty", size))
	return node


static func box(color: Color, radius := 30, depth := 8) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = color.darkened(0.28)
	style.border_width_bottom = depth
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(14)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_bottom = 14 + depth
	style.corner_detail = 12
	return style


static func paper(radius := 30) -> StyleBoxFlat:
	var style := box(CREAM, radius, 9)
	style.border_color = Color("#f2b64c")
	style.border_width_left = 4
	style.border_width_right = 4
	style.border_width_top = 4
	style.shadow_color = Color(0, 0.05, 0.15, 0.35)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 5)
	return style


static func panel(radius := 30) -> PanelContainer:
	var node := PanelContainer.new()
	node.add_theme_stylebox_override("panel", paper(radius))
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func button(text: String, color: Color, action: Callable, size := 30, icon_name := "") -> Button:
	var node := Button.new()
	node.text = text
	node.custom_minimum_size = Vector2(88, 84)
	node.add_theme_font_size_override("font_size", size)
	if icon_name and text.is_empty():
		node.icon = Assets.icon(icon_name)
		node.add_theme_constant_override("icon_max_width", int(size * 1.15))
		node.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dress(node, box(color))
	var ink := INK if color.get_luminance() > 0.6 and color != GREEN else Color.WHITE
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		node.add_theme_color_override(state, ink)
	if ink == Color.WHITE:
		node.add_theme_constant_override("outline_size", maxi(4, int(size * 0.16)))
		node.add_theme_color_override("font_outline_color", color.darkened(0.45))
	node.pressed.connect(Assets.sfx.bind("tap"))
	node.pressed.connect(action)
	if icon_name and text:
		# Hình và chữ đi liền nhau ở giữa nút; Button có sẵn thì đẩy hình ra tận mép.
		node.text = ""
		var line := HBoxContainer.new()
		line.alignment = BoxContainer.ALIGNMENT_CENTER
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_theme_constant_override("separation", int(size * 0.35))
		line.add_child(icon(icon_name, size * 1.1))
		var caption := Placeholder.text(text, size, ink)
		caption.add_theme_constant_override("outline_size", maxi(4, int(size * 0.16)))
		caption.add_theme_color_override("font_outline_color", color.darkened(0.45))
		line.add_child(caption)
		node.add_child(line)
		line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		line.offset_bottom = -8
		# Bề rộng chữ chỉ đúng sau khi phông đã nạp vào cây, nên đo lại khi nó đổi.
		var widen := func() -> void:
			node.custom_minimum_size.x = maxf(node.custom_minimum_size.x, line.get_combined_minimum_size().x + 56)
		line.minimum_size_changed.connect(widen)
		widen.call()
	return node


## Nút là một tấm thẻ kem chứa nội dung tùy ý.
static func card(content: Control, action: Callable, min_size: Vector2, selected := false) -> Button:
	var node := Button.new()
	node.custom_minimum_size = min_size
	var style := paper()
	if selected:
		style.bg_color = Color("#ffe08a")
		style.border_color = GREEN
		for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP]:
			style.set_border_width(side, 7)
	_dress(node, style)
	node.add_child(content)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	content.offset_bottom -= 6
	node.pressed.connect(Assets.sfx.bind("tap"))
	node.pressed.connect(action)
	return node


static func _dress(node: Button, style: StyleBoxFlat) -> void:
	node.focus_mode = Control.FOCUS_NONE
	var down := style.duplicate() as StyleBoxFlat
	down.bg_color = style.bg_color.darkened(0.1)
	for state: String in ["normal", "hover", "disabled"]:
		node.add_theme_stylebox_override(state, style)
	for state: String in ["pressed", "hover_pressed"]:
		node.add_theme_stylebox_override(state, down)


## Nền phủ kín màn, giữ tỉ lệ. Trả về cột nội dung nằm giữa.
static func backdrop(parent: Control, background := "bg-home", dim := 0.0) -> VBoxContainer:
	parent.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if background:
		var image := picture(Assets.theme_texture(background), Vector2.ZERO)
		image.stretch_mode = TextureRect.STRETCH_SCALE
		parent.add_child(image)
		parent.clip_contents = true
		# Phủ kín và neo đáy để luôn thấy mây; phần thừa cắt ở phía trên.
		var fit := func() -> void:
			var view := parent.size
			var size := image.texture.get_size() if image.texture else view
			image.size = size * maxf(view.x / size.x, view.y / size.y)
			image.position = Vector2((view.x - image.size.x) / 2, view.y - image.size.y)
		parent.resized.connect(fit)
		fit.call()
	var color := ColorRect.new()
	color.color = Color(NIGHT, dim)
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


## Tên bé, thu nhỏ khi dài để không tràn thẻ.
static func nick(text: String, size: int, max_width: float) -> Label:
	var font: Font = preload("res://ui/fonts/Baloo2-Bold.ttf")
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	return label(text, int(size * minf(1.0, max_width / maxf(width, 1.0))), INK)


## Phần trên màn hình bị tai thỏ hoặc camera che, theo đơn vị khung 720.
static func safe_top(node: Node) -> float:
	if not OS.has_feature("mobile"):
		return 0.0
	var window := DisplayServer.window_get_size()
	if window.x <= 0:
		return 0.0
	var view := node.get_viewport().get_visible_rect().size
	return maxf(0.0, DisplayServer.get_display_safe_area().position.y * view.x / window.x)


static func row(parent: Control, gap := 16) -> HBoxContainer:
	var node := HBoxContainer.new()
	node.alignment = BoxContainer.ALIGNMENT_CENTER
	node.add_theme_constant_override("separation", gap)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	return node


static func centered(node: Control) -> Control:
	node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return node
