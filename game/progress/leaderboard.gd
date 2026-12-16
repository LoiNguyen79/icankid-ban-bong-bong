class_name Leaderboard
extends RefCounted
## Xếp hạng theo bài và mức độ. Hiện đọc từ máy; muốn nối máy chủ thì thay thân hàm top().


## Trả [{"nick","mascot","score","stars"}], điểm giảm dần, bằng điểm thì theo nick.
static func top(pack_id: String, level: int, limit: int = 10) -> Array:
	var key := "%s|%d" % [pack_id, level]
	var rows: Array = []
	for p: Dictionary in SaveStore.profiles():
		var best: Dictionary = p["best"]
		if best.has(key):
			rows.append({"nick": p["nick"], "mascot": p["mascot"],
				"score": best[key]["score"], "stars": best[key]["stars"]})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["score"] != b["score"]:
			return a["score"] > b["score"]
		return a["nick"] < b["nick"])
	return rows.slice(0, limit)
