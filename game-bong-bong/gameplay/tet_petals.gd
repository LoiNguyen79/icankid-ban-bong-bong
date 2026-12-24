extends Node2D
## Từng làn gió mang cánh đào, cánh mai từ hai cành ở góc màn hình.

# Mép cánh có khía nhỏ, gốc cánh thuôn về bên trái.
var _outline := PackedVector2Array([
	Vector2(-10, 0), Vector2(-6, -3.5), Vector2(-1, -6), Vector2(3, -6.8),
	Vector2(6.5, -4.7), Vector2(6.3, -2), Vector2(9, -2.6), Vector2(10, 0.3),
	Vector2(8.7, 3.6), Vector2(5.4, 5.6), Vector2(1, 5.8), Vector2(-5, 3.8)
])
var _fold := PackedVector2Array([Vector2(-9, 0), Vector2(-2, 1.2), Vector2(6.3, -2),
	Vector2(9, -2.6), Vector2(10, 0.3), Vector2(5.4, 5.6), Vector2(1, 5.8), Vector2(-5, 3.8)])
const PEACH := Color("#F789A1")
const PEACH_FOLD := Color("#FFD2D9")
const APRICOT := Color("#F5B431")
const APRICOT_FOLD := Color("#FFE989")

class Petal:
	var age: float
	var life: float
	var start: float
	var drift: float
	var phase: float
	var scale_factor: float
	var peach: bool

var gameplay := false
var _rng := RandomNumberGenerator.new()
var _petals: Array[Petal] = []
var _quiet_time := 0.8

func _process(delta: float) -> void:
	if _petals.is_empty():
		_quiet_time -= delta
		if _quiet_time > 0.0:
			return
		_start_breeze()
	for i in range(_petals.size() - 1, -1, -1):
		var p := _petals[i]
		p.age += delta
		if p.age >= p.life:
			_petals.remove_at(i)
	queue_redraw()

func _start_breeze() -> void:
	_quiet_time = _rng.randf_range(4.0, 7.0)
	var count := _rng.randi_range(4, 6) if gameplay else _rng.randi_range(7, 10)
	var left_first := _rng.randf() < 0.5
	for i in count:
		var p := Petal.new()
		p.peach = (i % 2 == 0) == left_first
		p.start = _rng.randf_range(0.035, 0.16)
		p.drift = _rng.randf_range(0.025, 0.11) if gameplay else _rng.randf_range(0.08, 0.30)
		p.phase = _rng.randf_range(0.0, TAU)
		p.scale_factor = _rng.randf_range(0.64, 1.08)
		p.life = _rng.randf_range(6.0, 8.8)
		p.age = -0.27 * i
		_petals.append(p)

func _draw() -> void:
	var vp := get_viewport_rect().size
	for p in _petals:
		if p.age <= 0.0:
			continue
		var t := p.age / p.life
		var sway := sin(p.age * 1.45 + p.phase)
		var x := vp.x * (p.start + p.drift * t) + sway * 18.0
		var pos := Vector2(x if p.peach else vp.x - x, 28.0 + vp.y * 0.78 * t)
		var angle := p.phase + p.age * 0.58 + 0.46 * sway
		var flutter := 0.3 + 0.7 * absf(cos(p.age * 1.6 + p.phase))
		draw_set_transform(pos, angle, Vector2(1.0, flutter) * p.scale_factor)
		var alpha := smoothstep(0.0, 0.07, t) * (1.0 - smoothstep(0.74, 1.0, t))
		draw_colored_polygon(_outline, Color(PEACH if p.peach else APRICOT, alpha))
		draw_colored_polygon(_fold, Color(PEACH_FOLD if p.peach else APRICOT_FOLD, alpha))
	draw_set_transform(Vector2.ZERO)
