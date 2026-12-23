class_name Leaderboard
extends RefCounted
## Bảng xếp hạng cục bộ theo bài học và mức độ.


static func top(pack_id: String, level: int, limit: int = 10) -> Array:
	var key := "%s|%d" % [pack_id, level]
	var rows: Array = []
	for raw: Variant in SaveStore.profiles():
		if not (raw is Dictionary):
			continue
		var p: Dictionary = raw
		var best: Dictionary = p.get("best", {})
		if not best.has(key):
			continue
		var rec: Dictionary = best[key]
		rows.append({
			"id": str(p.get("id", "")),
			"nick": str(p.get("nick", "Bé")),
			"mascot": str(p.get("mascot", "fox")),
			"score": int(rec.get("score", 0)),
			"stars": int(rec.get("stars", 0)),
		})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["score"]) != int(b["score"]):
			return int(a["score"]) > int(b["score"])
		return int(a["stars"]) > int(b["stars"]))
	if rows.size() > limit:
		rows.resize(limit)
	return rows
