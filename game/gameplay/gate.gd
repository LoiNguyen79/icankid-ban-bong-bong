class_name Gate
extends Node2D
## Một bao lì xì bay về phía thuyền, mang hình, chữ hoặc chữ cái.

const ASPECT := 560.0 / 640.0
## Ô kem trong hình bao lì xì, tính theo tỉ lệ khung hình.
const PAPER := Rect2(0.09, 0.25, 0.82, 0.53)

var _face := Control.new()


static func size_for(lanes: int) -> Vector2:
	var width := 224.0 if lanes > 2 else 290.0
	return Vector2(width, width * ASPECT)


func setup(content: Control, lanes: int) -> void:
	var size := size_for(lanes)
	var image := Kit.picture(Assets.theme_texture("envelope"), size)
	_face.size = size
	_face.position = -size / 2
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_face)
	_face.add_child(image)
	image.size = size
	content.custom_minimum_size = Vector2.ZERO
	_face.add_child(content)
	# Khung chữ của phông cao hơn ô kem, nên canh theo tâm ô chứ không theo mép trên.
	content.size = (PAPER.size * size).max(content.get_combined_minimum_size())
	content.position = PAPER.get_center() * size - content.size / 2
	scale = Vector2.ONE * 0.4
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT) \
		.tween_property(self, "scale", Vector2.ONE, 0.25)


func mark(correct: bool) -> void:
	var tween := create_tween()
	if correct:
		var check := Kit.icon("check", 84)
		check.size = Vector2(84, 84)
		check.position = Vector2(_face.size.x / 2 - 66, -_face.size.y / 2 - 22)
		add_child(check)
		tween.tween_property(self, "scale", Vector2.ONE * 1.2, 0.15)
		tween.tween_interval(0.2)
	else:
		modulate = Color(0.6, 0.65, 0.75)
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	tween.tween_callback(queue_free)
