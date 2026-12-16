extends Control

const BADGES := {
	"first_run": "Chuyến đi đầu tiên", "three_stars": "Đủ 3 sao", "all_candies": "Vua nhặt kẹo",
	"perfect": "Không sai câu nào", "streak_20": "Đúng 20 câu liên tiếp",
}


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Router.go("home")


func _ready() -> void:
	var result := Session.last_result
	if result.is_empty():
		Router.go("home")
		return
	var column := Kit.backdrop(self, "bg-spell", 0.3)
	column.add_theme_constant_override("separation", 14)
	var good: bool = result["stars"] > 0
	Assets.speak({"audio": "great-job" if good else "try-again", "text": "Great job!" if good else "Try again!"})
	column.add_child(Kit.label("Giỏi lắm!" if good else "Cố lên nhé!", 64, Kit.YELLOW))
	column.add_child(Kit.stars(result["stars"], 130))
	column.add_child(Kit.centered(Mascot.create("hippo" if good else "fox", 210)))

	var card := Kit.panel(40)
	card.custom_minimum_size.x = 620
	column.add_child(card)
	var facts := VBoxContainer.new()
	facts.add_theme_constant_override("separation", 2)
	card.add_child(facts)
	facts.add_child(Kit.label("%d điểm" % result["score"], 62, Kit.BLUE))
	if result["is_best"]:
		facts.add_child(Kit.label("Kỷ lục mới!", 32, Kit.PINK))
	var counts := Kit.row(facts, 12)
	counts.add_child(Kit.icon("check", 48))
	counts.add_child(Kit.label("%d/%d" % [result["correct"], result["total"]], 34, Kit.INK))
	counts.add_child(Control.new())
	counts.add_child(Kit.picture(Assets.theme_texture("candy-2"), Vector2(56, 56)))
	counts.add_child(Kit.label("%d/%d" % [result["candies"], Balance.TOTAL_CANDIES], 34, Kit.INK))
	var weak: Array = result["weak"]
	if not weak.is_empty():
		var words: Array[String] = []
		for item: Dictionary in PackLoader.load_pack(result["pack_id"]).get("items", []):
			if weak.has(item["id"]):
				words.append(item["text"])
		var review := Kit.label("Từ cần ôn: " + ", ".join(words), 27, Kit.INK)
		review.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		review.custom_minimum_size.x = 560
		facts.add_child(review)
	var badges: Array = result["new_badges"]
	if not badges.is_empty():
		var names: Array[String] = []
		for badge: String in badges:
			names.append(BADGES.get(badge, badge))
		var prize := Kit.row(column, 12)
		prize.add_child(Kit.icon("medal", 76))
		var text := Kit.label("Huy hiệu mới\n" + ", ".join(names), 28, Kit.YELLOW)
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.custom_minimum_size.x = 480
		prize.add_child(text)
	var again := Kit.button("Chơi lại", Kit.GREEN, Router.go.bind("run"), 46, "replay")
	again.custom_minimum_size = Vector2(360, 108)
	column.add_child(Kit.centered(again))
	var actions := Kit.row(column)
	actions.add_child(Kit.button("Xếp hạng", Kit.PINK, Router.go.bind("ranking"), 30, "trophy"))
	actions.add_child(Kit.button("Màn chính", Kit.BLUE, Router.go.bind("home"), 30, "home"))
