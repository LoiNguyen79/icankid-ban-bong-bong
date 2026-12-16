class_name Boat
extends Node2D
## Thuyền rồng do Cáo lái. Bản tạm vẽ bằng hình khối.

var _tween: Tween
var _time := 0.0
var _body := Node2D.new()


func _ready() -> void:
	add_child(_body)
	var texture := Assets.theme_texture("boat")
	if texture:
		var sprite := Sprite2D.new()
		sprite.texture = texture
		_body.add_child(sprite)
		return
	var hull := Polygon2D.new()
	hull.polygon = PackedVector2Array([
		Vector2(-104, -30), Vector2(-76, 5), Vector2(76, 5), Vector2(104, -30),
		Vector2(96, 20), Vector2(58, 62), Vector2(-58, 62), Vector2(-96, 20)])
	hull.color = Color("#e13b8e")
	_body.add_child(hull)
	var stripe := Polygon2D.new()
	stripe.polygon = PackedVector2Array([
		Vector2(-76, 5), Vector2(76, 5), Vector2(90, 22), Vector2(-90, 22)])
	stripe.color = Color("#fbb315")
	_body.add_child(stripe)
	var fox := Placeholder.text("🦊", 76)
	fox.position = Vector2(-52, -92)
	_body.add_child(fox)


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
