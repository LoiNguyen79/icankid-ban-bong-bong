extends Node
## Chuyển màn theo tên.

const SCENES := {
	"home": "res://ui/home.tscn",
	"run": "res://gameplay/run.tscn",
	"result": "res://ui/result.tscn",
	"ranking": "res://ui/ranking.tscn",
}


func go(scene: String) -> void:
	get_tree().paused = false
	Assets.hush()
	get_tree().change_scene_to_file.call_deferred(SCENES[scene])
