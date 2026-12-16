extends RefCounted
## Kiểm tra gói từ trong game/packs: mọi gói trong index.json có file, đúng 10 mục, id không trùng, đủ trường, ít nhất 4 mục có spell.
## Đọc trực tiếp bằng FileAccess + JSON, không dùng PackLoader.

const INDEX_PATH := "res://packs/index.json"
const REQUIRED_FIELDS := ["id", "text", "vi", "image", "audio", "spell"]


func run(t) -> void:
	var index = _read_json(INDEX_PATH)
	var index_ok: bool = typeof(index) == TYPE_DICTIONARY and index.has("packs") and typeof(index["packs"]) == TYPE_ARRAY
	t.check(index_ok, "index.json có dạng {\"packs\": [...]}")
	if not index_ok:
		return
	t.check(index["packs"].size() > 0, "index.json có ít nhất 1 gói")
	for entry in index["packs"]:
		if typeof(entry) != TYPE_DICTIONARY or not entry.has("id"):
			t.check(false, "mục trong index.json thiếu id")
			continue
		_check_pack(t, str(entry["id"]))


func _check_pack(t, pack_id: String) -> void:
	var path := "res://packs/%s.json" % pack_id
	t.check(FileAccess.file_exists(path), "gói %s có file %s.json" % [pack_id, pack_id])
	var pack = _read_json(path)
	if typeof(pack) != TYPE_DICTIONARY:
		t.check(false, "gói %s đọc được JSON" % pack_id)
		return
	t.check(pack.get("id") == pack_id, "gói %s có id trùng tên file" % pack_id)

	var items = pack.get("items")
	var is_list: bool = typeof(items) == TYPE_ARRAY
	t.check(is_list and items.size() == 10, "gói %s có đúng 10 mục" % pack_id)
	if not is_list:
		return

	var fields_ok := true
	var seen := {}
	var duplicate := false
	var spell_count := 0
	for item in items:
		if typeof(item) != TYPE_DICTIONARY:
			fields_ok = false
			continue
		for field in REQUIRED_FIELDS:
			if not item.has(field):
				fields_ok = false
		var item_id = item.get("id")
		if seen.has(item_id):
			duplicate = true
		seen[item_id] = true
		if item.get("spell") != null:
			spell_count += 1
	t.check(fields_ok, "gói %s: mục nào cũng đủ id, text, vi, image, audio, spell" % pack_id)
	t.check(not duplicate, "gói %s: id mục không trùng" % pack_id)
	t.check(spell_count >= 4, "gói %s: ít nhất 4 mục có spell (hiện %d)" % [pack_id, spell_count])


func _read_json(path: String):
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	return parsed
