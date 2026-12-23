class_name PackLoader
extends RefCounted
## Đọc, kiểm tra và nạp gói từ (hỗ trợ ngân hàng từ theo từng vòng + tương thích ngược gói cũ + nạp gói tùy chỉnh động).

const PACK_DIR := "res://packs/"
const USER_PACK_DIR := "user://custom_packs/"
const TEXT_FIELDS := ["id", "text", "vi"]
const SPELL_MIN := 3
const SPELL_MAX := 8
const STAR_MIN_WORDS := 2


static func list_packs() -> Array:
	var result: Array = []
	var seen := {}
	# 1. Ưu tiên các gói từ file ngoài ngan-hang-tu.json do giáo viên cập nhật
	var ordered_ids: Array = Session.custom_pack_order if not Session.custom_pack_order.is_empty() else Session.custom_packs.keys()
	for pid_v: Variant in ordered_ids:
		var pid := str(pid_v)
		if Session.custom_packs.has(pid) and not seen.has(pid):
			var p: Dictionary = Session.custom_packs[pid]
			seen[pid] = true
			result.append(_summary(p, true))
	# 2. Các gói đóng gói sẵn dự phòng trong game
	var data: Variant = _read_json(PACK_DIR + "index.json")
	if data is Dictionary and data.get("packs") is Array:
		for entry: Variant in data["packs"]:
			if entry is Dictionary and not seen.has(str(entry.get("id", ""))):
				seen[str(entry.get("id", ""))] = true
				result.append(entry)
	return result


## Nạp trọn bộ nhiều gói từ file ngoài ngan-hang-tu.json ({"packs": [...]}) hoặc 1 gói đơn.
## Trả số gói hợp lệ đã nạp.
static func load_external_bundle_json(json_text: String) -> int:
	var parsed: Variant = JSON.parse_string(json_text)
	if not (parsed is Dictionary):
		return 0
	var dict := parsed as Dictionary
	var raw_list: Array = []
	if dict.get("packs") is Array:
		raw_list = dict["packs"]
	elif dict.has("items") or dict.has("word_bank"):
		raw_list = [dict]
	var loaded := 0
	var new_packs: Dictionary = {}
	var new_order: Array[String] = []
	for entry: Variant in raw_list:
		if not (entry is Dictionary):
			continue
		var pack := _normalize(entry as Dictionary)
		if validate(pack).is_empty():
			var pid := str(pack["id"])
			new_packs[pid] = pack
			if not new_order.has(pid):
				new_order.append(pid)
			loaded += 1
	if loaded > 0:
		Session.custom_packs = new_packs
		Session.custom_pack_order = new_order
	return loaded


static func load_pack(id: String) -> Dictionary:
	if id.is_empty() or id.contains("/") or id.contains("\\") or id.contains(".."):
		push_warning("Mã gói không hợp lệ: '%s'" % id)
		return {}
	if Session.custom_packs.has(id):
		return Session.custom_packs[id]
	var data: Variant = _read_json(USER_PACK_DIR + id + ".json")
	if data == null:
		data = _read_json(PACK_DIR + id + ".json")
	if not (data is Dictionary):
		push_warning("Không đọc được gói '%s'" % id)
		return {}
	var pack: Dictionary = _normalize(data as Dictionary)
	var errors := validate(pack)
	if not errors.is_empty():
		push_warning("Gói '%s' lỗi: %s" % [id, "; ".join(errors)])
		return {}
	return pack


## Nạp trực tiếp một chuỗi JSON gói từ mới (giáo viên tự cập nhật ngân hàng từ từng vòng).
## Trả {"ok": bool, "pack": Dictionary, "errors": PackedStringArray}
static func import_pack_json(json_text: String, persist := true) -> Dictionary:
	var parsed: Variant = JSON.parse_string(json_text)
	if not (parsed is Dictionary):
		return {"ok": false, "pack": {}, "errors": PackedStringArray(["Nội dung không phải JSON hợp lệ."])}
	var pack: Dictionary = _normalize(parsed as Dictionary)
	var errors := validate(pack)
	if not errors.is_empty():
		return {"ok": false, "pack": {}, "errors": errors}
	var pid := str(pack["id"])
	Session.custom_packs[pid] = pack
	if persist:
		_save_custom_pack(pack)
	return {"ok": true, "pack": pack, "errors": PackedStringArray()}


static func validate(pack: Dictionary) -> PackedStringArray:
	var errors := PackedStringArray()
	if not (pack.get("id") is String) or String(pack["id"]).strip_edges().is_empty():
		errors.append("thiếu id gói")
	var items: Variant = pack.get("items")
	if not (items is Array):
		errors.append("thiếu danh sách items")
		return errors
	var list: Array = items
	if list.size() < Balance.PACK_MIN_ITEMS:
		errors.append("cần ít nhất %d mục từ, đang có %d" % [Balance.PACK_MIN_ITEMS, list.size()])
	var seen := {}
	var spell_count := 0
	for i in list.size():
		var label := "mục %d" % (i + 1)
		if not (list[i] is Dictionary):
			errors.append("%s không phải đối tượng" % label)
			continue
		var item: Dictionary = list[i]
		var ok_fields := true
		for field: String in TEXT_FIELDS:
			if not (item.get(field) is String) or String(item[field]).strip_edges().is_empty():
				errors.append("%s thiếu trường %s" % [label, field])
				ok_fields = false
		if not ok_fields:
			continue
		var id := str(item["id"])
		label = "mục %d (%s)" % [i + 1, id]
		if seen.has(id):
			errors.append("%s trùng id" % label)
		seen[id] = true
		var spell: Variant = item.get("spell", null)
		if spell != null and spell is String and not String(spell).is_empty():
			var problem := _spell_problem(String(spell), str(item["text"]))
			if not problem.is_empty():
				errors.append("%s: %s" % [label, problem])
			else:
				spell_count += 1
	if spell_count < mini(Balance.MIN_SPELL_ITEMS, list.size()):
		errors.append("cần ít nhất %d mục có spell để chơi Vòng 3, đang có %d" % [Balance.MIN_SPELL_ITEMS, spell_count])
	return errors


static func words(text: String) -> PackedStringArray:
	return text.strip_edges().split(" ", false)


static func _normalize(raw: Dictionary) -> Dictionary:
	var pack := raw.duplicate(true)
	if not pack.has("items") and pack.has("word_bank"):
		pack["items"] = pack["word_bank"]
	if pack.get("items") is Array:
		var items: Array = pack["items"]
		for i in items.size():
			if not (items[i] is Dictionary):
				continue
			var it: Dictionary = items[i]
			if not it.has("image"):
				it["image"] = str(it.get("id", ""))
			if not it.has("audio"):
				it["audio"] = str(it.get("id", ""))
			if not it.has("spell"):
				it["spell"] = _auto_spell(str(it.get("text", "")))
			if not it.has("rounds"):
				it["rounds"] = [1, 2, 3, 4]
	return pack


static func _auto_spell(text: String) -> Variant:
	var parts := words(text)
	if parts.size() >= 3:
		return "*"
	for p in parts:
		var clean := _letters_only(p)
		if clean.length() >= 3 and clean.length() <= 6 and not ["a", "an", "the"].has(clean):
			return clean
	return null


static func _spell_problem(spell: String, text: String) -> String:
	var parts := words(text)
	if spell == "*":
		return "" if parts.size() >= STAR_MIN_WORDS else "spell \"*\" chỉ dùng cho cụm từ 2 từ trở lên"
	if spell.length() < SPELL_MIN or spell.length() > SPELL_MAX:
		return "spell phải dài %d-%d chữ cái" % [SPELL_MIN, SPELL_MAX]
	if _letters_only(spell) != spell:
		return "spell chỉ gồm chữ cái a-z viết thường"
	for part in parts:
		if _letters_only(part) == spell:
			return ""
	return "spell phải là một từ có trong text"


static func _letters_only(word: String) -> String:
	var out := ""
	var lower := word.to_lower()
	for i in lower.length():
		var ch := lower[i]
		if ch >= "a" and ch <= "z":
			out += ch
	return out


static func _summary(pack: Dictionary, is_custom: bool) -> Dictionary:
	return {
		"id": str(pack.get("id", "")),
		"grade": int(pack.get("grade", 0)),
		"unit": int(pack.get("unit", 0)),
		"lesson": int(pack.get("lesson", 1)),
		"title": str(pack.get("title", pack.get("id", ""))),
		"title_vi": str(pack.get("title_vi", "")),
		"custom": is_custom,
	}


static func _save_custom_pack(pack: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(USER_PACK_DIR)
	var pid := str(pack["id"])
	var f := FileAccess.open(USER_PACK_DIR + pid + ".json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(pack, "  "))
		f.close()
	var index: Variant = _read_json(USER_PACK_DIR + "index.json")
	var list: Array = index["packs"] if (index is Dictionary and index.get("packs") is Array) else []
	var updated := false
	var summary := _summary(pack, true)
	for i in list.size():
		if list[i] is Dictionary and str(list[i].get("id", "")) == pid:
			list[i] = summary
			updated = true
			break
	if not updated:
		list.append(summary)
	var idx_file := FileAccess.open(USER_PACK_DIR + "index.json", FileAccess.WRITE)
	if idx_file:
		idx_file.store_string(JSON.stringify({"packs": list}, "  "))
		idx_file.close()


static func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))
