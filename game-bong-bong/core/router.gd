extends Node
## Chuyển màn hình (autoload Router).

const SCENES := {
	"home": "res://ui/home.tscn",
	"run": "res://gameplay/run.tscn",
	"result": "res://ui/result.tscn",
	"ranking": "res://ui/ranking.tscn",
}

var last_result: Dictionary = {}


func go(screen: String) -> void:
	Assets.hush()
	var path: String = SCENES.get(screen, "")
	if path.is_empty():
		push_warning("Không tìm thấy màn '%s'" % screen)
		return
	get_tree().change_scene_to_file(path)


func go_result(result: Dictionary) -> void:
	last_result = result
	go("result")
