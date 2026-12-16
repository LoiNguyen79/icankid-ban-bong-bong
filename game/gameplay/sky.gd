class_name NightSky
extends Node2D
## Nền trời theo chặng, cánh hoa và sao bay xuống, vạch chia làn.

const BACKGROUNDS := {
	Balance.Stage.LISTEN: "bg-listen", Balance.Stage.READ: "bg-read",
	Balance.Stage.SPELL: "bg-spell", Balance.Stage.MIX: "bg-mix", Balance.Stage.OUTRO: "bg-spell",
}
const LANE_TOP := 310.0

var lane_xs: Array[float] = []
var _old: Texture2D
var _now: Texture2D = Assets.theme_texture("bg-home")
var _fade := 1.0
var _offset := 0.0


func show_stage(stage: int) -> void:
	var next := Assets.theme_texture(BACKGROUNDS.get(stage, "bg-home"))
	if next == _now:
		return
	_old = _now
	_now = next
	_fade = 0.0
	create_tween().tween_property(self, "_fade", 1.0, 0.8)


func _process(delta: float) -> void:
	_offset += delta
	queue_redraw()


func _draw() -> void:
	var view := get_viewport_rect().size
	if _fade < 1.0:
		_cover(_old, view, 1.0)
	_cover(_now, view, _fade)
	for i in 34:
		var speed := 60.0 + (i % 4) * 45.0
		var at := Vector2(fposmod(i * 197.0, view.x), fposmod(i * 331.0 + _offset * speed, view.y + 40.0) - 20.0)
		if i % 5 == 0:
			at.x += sin(_offset * 1.5 + i) * 24.0
			draw_set_transform(at, _offset * 0.9 + i, Vector2(1.0, 0.6))
			draw_circle(Vector2.ZERO, 8.0, Color("#f58fb5", 0.75))
			draw_set_transform(Vector2.ZERO)
		else:
			draw_circle(at, 1.5 + i % 3, Color(1, 1, 1, 0.5))
	for i in lane_xs.size() - 1:
		var x := (lane_xs[i] + lane_xs[i + 1]) / 2
		draw_line(Vector2(x, LANE_TOP), Vector2(x, view.y), Color(0.75, 0.88, 1, 0.28), 4.0)


func _cover(texture: Texture2D, view: Vector2, alpha: float) -> void:
	if texture == null:
		return
	var size := texture.get_size()
	size *= maxf(view.x / size.x, view.y / size.y)
	draw_texture_rect(texture, Rect2(Vector2((view.x - size.x) / 2, view.y - size.y), size), false, Color(1, 1, 1, alpha))
