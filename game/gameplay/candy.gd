class_name Candy
extends Node2D

const SIZE := 76.0


func _ready() -> void:
	var face := Sprite2D.new()
	face.texture = Assets.theme_texture("candy-%d" % randi_range(1, 4))
	if face.texture:
		face.scale = Vector2.ONE * SIZE / face.texture.get_width()
	add_child(face)
	scale = Vector2.ZERO
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT) \
		.tween_property(self, "scale", Vector2.ONE, 0.25)


func pass_by(collected: bool) -> void:
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	if collected:
		tween.tween_property(self, "position:y", position.y - 90, 0.3)
	else:
		tween.tween_property(self, "position:y", position.y + 160, 0.3)
	tween.chain().tween_callback(queue_free)
