extends Node
## Chạy mọi res://tests/test_*.gd, hoặc chỉ các phần nêu sau "--".
## Mỗi file test: extends RefCounted, có func run(t) -> void; dùng t.check(điều_kiện, "mô tả"). Được phép await.

var _passed := 0
var _failed := 0


func _ready() -> void:
	var wanted := OS.get_cmdline_user_args()
	for file in DirAccess.get_files_at("res://tests"):
		if not file.begins_with("test_") or not file.ends_with(".gd"):
			continue
		var part := file.trim_prefix("test_").trim_suffix(".gd")
		if not wanted.is_empty() and not wanted.has(part):
			continue
		print("== ", part)
		var script: GDScript = load("res://tests/" + file)
		if script == null or not script.can_instantiate():
			check(false, file + " không nạp được")
			continue
		@warning_ignore("redundant_await")
		await script.new().run(self)
	print("ĐẠT %d, HỎNG %d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 or _passed == 0 else 0)


func check(condition: bool, message: String) -> void:
	if condition:
		_passed += 1
	else:
		_failed += 1
		print("  HỎNG: ", message)
