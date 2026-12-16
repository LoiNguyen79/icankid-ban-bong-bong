class_name Boat
extends Node2D
## Thuyền rồng do Cáo lái.

const WIDTH := 216.0

var _tween: Tween
var _time := 0.0
var _body := Node2D.new()


func _ready() -> void:
	add_child(_body)
	var sprite := Sprite2D.new()
	sprite.texture = Assets.theme_texture("boat")
	if sprite.texture:
		sprite.scale = Vector2.ONE * WIDTH / sprite.texture.get_width()
	_body.add_child(sprite)


func _process(delta: float) -> void:
	_time += delta
	_body.position.y = sin(_time * 3.0) * 5.0


func move_to_x(x: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "position:x", x, 0.16)


func react(correct: bool) -> void:
	var tween := create_tween()
	if correct:
		tween.tween_property(_body, "scale", Vector2.ONE * 1.15, 0.1)
		tween.tween_property(_body, "scale", Vector2.ONE, 0.15)
	else:
		for angle: float in [0.14, -0.14, 0.07, 0.0]:
			tween.tween_property(_body, "rotation", angle, 0.1)
