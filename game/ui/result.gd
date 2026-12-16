extends Control

const BADGES := {
	"first_run": "Chuyến đi đầu tiên", "three_stars": "Đủ 3 sao", "all_candies": "Vua nhặt kẹo",
	"perfect": "Không sai câu nào", "streak_20": "Đúng 20 câu liên tiếp",
}


func _ready() -> void:
	var column := Kit.backdrop(self)
	var result := Session.last_result
	if result.is_empty():
		Router.go("home")
		return
	column.add_child(Kit.label("⭐".repeat(result["stars"]) if result["stars"] > 0 else "Cố lên nhé!", 72, Kit.YELLOW))
	column.add_child(Kit.label("%d điểm" % result["score"], 64))
	if result["is_best"]:
		column.add_child(Kit.label("Kỷ lục mới!", 34, Kit.GREEN))
	column.add_child(Kit.label("Đúng %d/%d câu   ·   🍬 %d/%d" % [
		result["correct"], result["total"], result["candies"], Balance.TOTAL_CANDIES], 30))
	var weak: Array = result["weak"]
	if not weak.is_empty():
		var words: Array[String] = []
		for item: Dictionary in PackLoader.load_pack(result["pack_id"]).get("items", []):
			if weak.has(item["id"]):
				words.append(item["text"])
		var review := Kit.label("Từ cần ôn: " + ", ".join(words), 28, Kit.CREAM)
		review.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		review.custom_minimum_size.x = 640
		column.add_child(review)
	for badge: String in result["new_badges"]:
		column.add_child(Kit.label("🏅 Huy hiệu mới: " + BADGES.get(badge, badge), 28, Kit.YELLOW))
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 16)
	column.add_child(actions)
	actions.add_child(Kit.button("↻  Chơi lại", Kit.GREEN, Router.go.bind("run"), 34))
	actions.add_child(Kit.button("🏆  Xếp hạng", Kit.PINK, Router.go.bind("ranking")))
	actions.add_child(Kit.button("Về màn chính", Kit.BLUE, Router.go.bind("home")))
