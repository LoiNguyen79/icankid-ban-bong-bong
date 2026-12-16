class_name PackLoader
extends RefCounted
## Đọc và kiểm tra gói từ (định dạng: docs/CODE-MAP.md mục 5).

const PACK_DIR := "res://packs/"
const TEXT_FIELDS := ["id", "text", "vi", "image", "audio"]
const MIN_SPELL_ITEMS := 4
const SPELL_MIN := 3
const SPELL_MAX := 6
const STAR_MIN_WORDS := 3


static func list_packs() -> Array:
	var data: Variant = _read_json(PACK_DIR + "index.json")
	if data is Dictionary:
		var packs: Variant = (data as Dictionary).get("packs")
		if packs is Array:
			return packs
	return []


## Trả {} và cảnh báo nếu không đọc được hoặc gói không hợp lệ.
static func load_pack(id: String) -> Dictionary:
	if id.is_empty() or id.contains("/") or id.contains("\\") or id.contains(".."):
		push_warning("Mã gói không hợp lệ: '%s'" % id)
		return {}
	var data: Variant = _read_json(PACK_DIR + id + ".json")
	if not (data is Dictionary):
		push_warning("Không đọc được gói '%s'" % id)
		return {}
	var pack: Dictionary = data
	var errors := validate(pack)
	if not errors.is_empty():
		push_warning("Gói '%s' lỗi: %s" % [id, "; ".join(errors)])
		return {}
	return pack


## Danh sách lỗi (tiếng Việt); rỗng là hợp lệ.
static func validate(pack: Dictionary) -> PackedStringArray:
	var errors := PackedStringArray()
	if not (pack.get("id") is String) or String(pack["id"]).is_empty():
		errors.append("thiếu id gói")
	var items: Variant = pack.get("items")
	if not (items is Array):
		errors.append("thiếu danh sách items")
		return errors
	var list: Array = items
	if list.size() != Balance.PACK_ITEMS:
		errors.append("cần đúng %d mục, đang có %d" % [Balance.PACK_ITEMS, list.size()])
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
		if not item.has("spell"):
			errors.append("%s thiếu khóa spell" % label)
		if not ok_fields:
			continue
		var id: String = item["id"]
		label = "mục %d (%s)" % [i + 1, id]
		if seen.has(id):
			errors.append("%s trùng id" % label)
		seen[id] = true
		var spell: Variant = item.get("spell")
		if spell == null:
			continue
		if not (spell is String):
			errors.append("%s: spell phải là chuỗi hoặc null" % label)
			continue
		spell_count += 1
		var problem := _spell_problem(spell, item["text"])
		if not problem.is_empty():
			errors.append("%s: %s" % [label, problem])
	if spell_count < MIN_SPELL_ITEMS:
		errors.append("cần ít nhất %d mục có spell, đang có %d" % [MIN_SPELL_ITEMS, spell_count])
	return errors


## Các từ của một cụm (tách theo khoảng trắng).
static func words(text: String) -> PackedStringArray:
	return text.strip_edges().split(" ", false)


static func _spell_problem(spell: String, text: String) -> String:
	var parts := words(text)
	if spell == "*":
		return "" if parts.size() >= STAR_MIN_WORDS else "spell \"*\" chỉ dùng cho cụm từ 3 từ trở lên"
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


static func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))
