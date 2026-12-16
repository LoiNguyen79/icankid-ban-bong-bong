class_name Gate
extends Node2D
## Một bao lì xì bay về phía thuyền, mang hình, chữ hoặc chữ cái.

const SIZE := Vector2(206, 176)

var _panel := Panel.new()
var _style := StyleBoxFlat.new()


func setup(content: Control) -> void:
	_style.bg_color = Color("#d7263d")
	_style.border_color = Color("#fbb315")
	_style.set_border_width_all(6)
	_style.set_corner_radius_all(22)
	_panel.size = SIZE
	_panel.position = -SIZE / 2
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_theme_stylebox_override("panel", _style)
	add_child(_panel)
	var paper := ColorRect.new()
	paper.color = Color("#fff6e0")
	paper.position = Vector2(16, 16)
	paper.size = SIZE - Vector2(32, 32)
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(paper)
	content.custom_minimum_size = Vector2.ZERO
	paper.add_child(content)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scale = Vector2.ONE * 0.4
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT) \
		.tween_property(self, "scale", Vector2.ONE, 0.25)


func mark(correct: bool) -> void:
	_style.border_color = Color("#8dc540") if correct else Color("#9aa4b5")
	_style.set_border_width_all(12)
	var tween := create_tween()
	if correct:
		tween.tween_property(self, "scale", Vector2.ONE * 1.25, 0.15)
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)
