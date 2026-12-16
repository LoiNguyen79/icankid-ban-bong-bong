class_name Placeholder
## Hình tạm bằng emoji cho bản chơi thử, dùng khi chưa có hình thật.

const WORDS := {
	"gift": "🎁", "cake": "🎂", "party": "🥳", "family": "👪", "lantern": "🏮",
	"fireworks": "🎆", "lion-dance": "🦁", "lucky-money": "🧧", "peach-blossom": "🌸",
	"happy-new-year": "🎊",
}


## Hình của một từ: ảnh thật nếu có, không thì emoji, không nữa thì nghĩa tiếng Việt.
static func picture(item: Dictionary, size: float) -> Control:
	var texture := Assets.word_texture(item)
	if texture:
		var image := TextureRect.new()
		image.texture = texture
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.custom_minimum_size = Vector2(size, size)
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return image
	var emoji: String = WORDS.get(item["id"], "")
	var fallback := text(emoji if emoji else item["vi"], int(size * (0.75 if emoji else 0.2)))
	fallback.custom_minimum_size = Vector2(size, size)
	return fallback


static func text(content: String, font_size: int, color := Color("#1c2b4a")) -> Label:
	var label := Label.new()
	label.text = content
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
