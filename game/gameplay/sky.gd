class_name NightSky
extends Node2D
## Nền trời đêm tạm, đổi màu theo chặng.

const COLORS := {
	Balance.Stage.INTRO: Color("#12305f"), Balance.Stage.LEARN: Color("#12305f"),
	Balance.Stage.LISTEN: Color("#3b2a63"), Balance.Stage.READ: Color("#5a2440"),
	Balance.Stage.SPELL: Color("#0c2148"), Balance.Stage.MIX: Color("#1d4a45"),
	Balance.Stage.OUTRO: Color("#3a1f5c"),
}
const DECOR := {
	Balance.Stage.LISTEN: "🌸", Balance.Stage.READ: "🏮", Balance.Stage.SPELL: "🎆",
	Balance.Stage.MIX: "🐵", Balance.Stage.OUTRO: "🎆",
}

var lane_xs: Array[float] = []
var _color: Color = COLORS[Balance.Stage.INTRO]
var _offset := 0.0
var _decor: Array[Label] = []


func _ready() -> void:
	for i in 5:
		var label := Placeholder.text("", 60)
		label.modulate.a = 0.35
		add_child(label)
		_decor.append(label)


func show_stage(stage: int) -> void:
	create_tween().tween_property(self, "_color", COLORS[stage], 0.8)
	for label in _decor:
		label.text = DECOR.get(stage, "⭐")


func _process(delta: float) -> void:
	_offset += delta * 60.0
	var view := get_viewport_rect().size
	for i in _decor.size():
		var span := view.y + 200.0
		_decor[i].position = Vector2(
			view.x * (0.02 if i % 2 == 0 else 0.86),
			fposmod(i * span / _decor.size() + _offset, span) - 100.0)
	queue_redraw()


func _draw() -> void:
	var view := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, view), _color)
	for i in 40:
		var y := fposmod(i * 331.0 + _offset * (0.3 + (i % 3) * 0.2), view.y)
		draw_circle(Vector2(fposmod(i * 197.0, view.x), y), 1.5 + i % 3, Color(1, 1, 1, 0.5))
	for i in lane_xs.size() - 1:
		var x := (lane_xs[i] + lane_xs[i + 1]) / 2
		draw_line(Vector2(x, 260), Vector2(x, view.y), Color(1, 1, 1, 0.16), 4.0)
