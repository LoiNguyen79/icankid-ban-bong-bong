extends Node
## Lưu hồ sơ bé, điểm cao nhất, sao, từ yếu cục bộ (autoload SaveStore).

const SAVE_PATH := "user://bong_bong_save.json"
const TMP_PATH := "user://bong_bong_save.tmp"

var _data: Dictionary = {"version": 1, "last_profile": "", "profiles": []}


func _ready() -> void:
	load_from_disk()


func load_from_disk(path: String = SAVE_PATH) -> void:
	_data = {"version": 1, "last_profile": "", "profiles": []}
	if not FileAccess.file_exists(path):
		return
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if raw is Dictionary and raw.get("profiles") is Array:
		_data = raw as Dictionary


func save_to_disk(path: String = SAVE_PATH) -> bool:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(_data, "  "))
	f.close()
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path))
	if err != OK:
		# Fallback ghi trực tiếp (Web IndexedDB đôi khi không rename được)
		var f2 := FileAccess.open(path, FileAccess.WRITE)
		if f2 == null:
			return false
		f2.store_string(JSON.stringify(_data, "  "))
		f2.close()
	return true


func profiles() -> Array:
	return _data.get("profiles", [])


func last_profile_id() -> String:
	return str(_data.get("last_profile", ""))


func profile(id: String) -> Dictionary:
	for p: Variant in profiles():
		if p is Dictionary and str((p as Dictionary).get("id", "")) == id:
			return p as Dictionary
	return {}


func add_profile(nick: String, mascot: String = "fox", level: int = 1) -> String:
	var clean_nick := nick.strip_edges()
	if clean_nick.is_empty():
		clean_nick = "Bé iCan"
	var pid := "p%d_%d" % [profiles().size() + 1, Time.get_ticks_msec() % 10000]
	var entry := {
		"id": pid,
		"nick": clean_nick,
		"mascot": mascot,
		"level": clampi(level, 1, 2),
		"best": {},
		"weak": {},
		"badges": [],
	}
	(_data["profiles"] as Array).append(entry)
	_data["last_profile"] = pid
	save_to_disk()
	return pid


func set_level(profile_id: String, level: int) -> void:
	var p := profile(profile_id)
	if p.is_empty():
		return
	p["level"] = clampi(level, 1, 2)
	_data["last_profile"] = profile_id
	save_to_disk()


func save_result(profile_id: String, result: Dictionary) -> void:
	var p := profile(profile_id)
	if p.is_empty():
		return
	_data["last_profile"] = profile_id
	var best: Dictionary = p.get("best", {})
	var key := "%s|%d" % [str(result.get("pack_id", "")), int(result.get("level", 1))]
	var prev: Dictionary = best.get(key, {"score": 0, "stars": 0, "accuracy": 0.0})
	best[key] = {
		"score": maxi(int(prev.get("score", 0)), int(result.get("score", 0))),
		"stars": maxi(int(prev.get("stars", 0)), int(result.get("stars", 0))),
		"accuracy": maxf(float(prev.get("accuracy", 0.0)), float(result.get("accuracy", 0.0))),
	}
	p["best"] = best
	var weak: Dictionary = p.get("weak", {})
	var asked: Array = result.get("asked", [])
	var wrong_list: Array = result.get("weak", [])
	for id: Variant in asked:
		var sid := str(id)
		if wrong_list.has(sid):
			weak[sid] = int(weak.get(sid, 0)) + 1
		elif weak.has(sid):
			var next_v := int(weak[sid]) - 1
			if next_v <= 0:
				weak.erase(sid)
			else:
				weak[sid] = next_v
	p["weak"] = weak
	var badges: Array = p.get("badges", [])
	for b: Variant in result.get("new_badges", []):
		if not badges.has(b):
			badges.append(b)
	p["badges"] = badges
	save_to_disk()
