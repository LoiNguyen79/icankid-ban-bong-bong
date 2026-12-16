extends Node
## Lưu và đọc dữ liệu của các bé trên máy (định dạng: docs/CODE-MAP.md mục 5).

const VERSION := 1
const NICK_MAX := 12
const NICK_DEFAULT := "Bé"

## Đổi được để test dùng file riêng; sau khi đổi gọi reload().
var path := "user://save.json"
## Bé chơi gần nhất, để mở lại app không nhầm bé.
var last_profile := ""
var _profiles: Array[Dictionary] = []


func _ready() -> void:
	reload()


## Đọc lại từ `path`. File hỏng: đổi tên sang .corrupt, thử .bak, không được thì rỗng.
func reload() -> void:
	_profiles = []
	last_profile = ""
	var loaded: Variant = _read(path)
	if loaded == null and FileAccess.file_exists(path):
		DirAccess.rename_absolute(path, path + ".corrupt")
	if loaded == null:
		loaded = _read(path + ".bak")
	if loaded != null:
		_profiles = loaded


func profiles() -> Array:
	return _profiles.duplicate(true)


func profile(id: String) -> Dictionary:
	var found := _find(id)
	return found.duplicate(true)


func add_profile(nick: String, mascot: String, level: int) -> String:
	var id := _new_id()
	_profiles.append(_clean_profile({"id": id, "nick": nick, "mascot": mascot, "level": level}))
	_write()
	return id


func choose(id: String) -> void:
	if last_profile != id:
		last_profile = id
		_write()


func set_level(id: String, level: int) -> void:
	var p := _find(id)
	if not p.is_empty() and p["level"] != level:
		p["level"] = level
		_write()


func save_result(profile_id: String, result: Dictionary) -> void:
	var p := _find(profile_id)
	if p.is_empty():
		return
	var key := "%s|%d" % [result.get("pack_id", ""), int(result.get("level", 1))]
	var best: Dictionary = p["best"]
	var old: Dictionary = best.get(key, {"score": 0, "stars": 0, "accuracy": 0.0})
	# Giữ mức cao nhất của từng thứ: phá kỷ lục điểm không được làm mất sao.
	best[key] = {"score": maxi(old["score"], int(result.get("score", 0))),
		"stars": maxi(old["stars"], int(result.get("stars", 0))),
		"accuracy": maxf(old["accuracy"], float(result.get("accuracy", 0.0)))}
	var wrong: Array = result.get("weak", [])
	var weak: Dictionary = p["weak"]
	var asked: Array = result.get("asked", [])
	for word: String in weak.keys():
		if asked.has(word) and not wrong.has(word):
			weak[word] -= 1
			if weak[word] <= 0:
				weak.erase(word)
	for word: String in wrong:
		weak[word] = int(weak.get(word, 0)) + 1
	var badges: Array = p["badges"]
	for badge: String in result.get("new_badges", []):
		if not badges.has(badge):
			badges.append(badge)
	_write()


func _find(id: String) -> Dictionary:
	for p in _profiles:
		if p["id"] == id:
			return p
	return {}


func _new_id() -> String:
	var n := _profiles.size() + 1
	while not _find("p%d" % n).is_empty():
		n += 1
	return "p%d" % n


## Trả mảng hồ sơ đã chuẩn hóa, hoặc null nếu file thiếu/hỏng/sai kiểu.
func _read(file_path: String) -> Variant:
	if not FileAccess.file_exists(file_path):
		return null
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(file_path)) != OK:
		return null
	var data: Variant = json.data
	if not data is Dictionary or not data.get("profiles") is Array:
		return null
	var out: Array[Dictionary] = []
	for raw: Variant in data["profiles"]:
		if not raw is Dictionary or str(raw.get("id", "")) == "":
			return null
		out.append(_clean_profile(raw))
	last_profile = str(data.get("last_profile", ""))
	return out


## JSON đọc số thành float nên ép lại kiểu từng trường.
func _clean_profile(raw: Dictionary) -> Dictionary:
	var nick := str(raw.get("nick", "")).strip_edges().left(NICK_MAX).strip_edges()
	var best := {}
	var raw_best: Variant = raw.get("best")
	if raw_best is Dictionary:
		for key: String in raw_best:
			var b: Variant = raw_best[key]
			if b is Dictionary:
				best[key] = {"score": int(b.get("score", 0)), "stars": int(b.get("stars", 0)),
					"accuracy": float(b.get("accuracy", 0.0))}
	var weak := {}
	var raw_weak: Variant = raw.get("weak")
	if raw_weak is Dictionary:
		for word: String in raw_weak:
			if int(raw_weak[word]) > 0:
				weak[word] = int(raw_weak[word])
	var badges: Array = []
	var raw_badges: Variant = raw.get("badges")
	if raw_badges is Array:
		for badge: Variant in raw_badges:
			badges.append(str(badge))
	return {"id": str(raw.get("id", "")), "nick": nick if nick != "" else NICK_DEFAULT,
		"mascot": str(raw.get("mascot", "")), "level": int(raw.get("level", 1)),
		"best": best, "weak": weak, "badges": badges}


## Ghi file tạm, giữ bản .bak của file cũ, rồi mới thay file chính.
func _write() -> void:
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_warning("Không ghi được " + tmp)
		return
	file.store_string(JSON.stringify({"version": VERSION, "last_profile": last_profile, "profiles": _profiles}, "\t"))
	file.flush()
	var failed := file.get_error() != OK
	file.close()
	if failed:
		push_warning("Ghi dở " + tmp + ", giữ nguyên bản lưu cũ")
		return
	if FileAccess.file_exists(path):
		DirAccess.copy_absolute(path, path + ".bak")
	DirAccess.rename_absolute(tmp, path)
