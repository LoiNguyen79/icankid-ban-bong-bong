extends Control


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Router.go("home")


func _ready() -> void:
	var column := Kit.backdrop(self, "bg-home", 0.45)
	var title := Kit.row(column)
	title.add_child(Kit.icon("trophy", 92))
	title.add_child(Kit.label("Xếp hạng", 60, Kit.YELLOW))
	column.add_child(Kit.label(["Lớp 1–2", "Lớp 3–5"][Session.level - 1], 32))
	var rows := Leaderboard.top(Session.pack_id, Session.level, 6)
	if rows.is_empty():
		column.add_child(Kit.centered(Mascot.create("monkey", 280)))
		column.add_child(Kit.label("Chưa có ai chơi bài này.\nBé mở hàng nhé!", 34))
	for i in rows.size():
		var entry: Dictionary = rows[i]
		var card := Kit.panel()
		card.custom_minimum_size = Vector2(660, 108)
		column.add_child(card)
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 14)
		card.add_child(line)
		var place := Kit.label(str(i + 1), 40, Kit.PINK if i == 0 else Kit.BLUE)
		place.custom_minimum_size.x = 40
		line.add_child(place)
		line.add_child(Kit.avatar(entry["mascot"], 72))
		var nick := Kit.label(entry["nick"], 32, Kit.INK)
		nick.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		nick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nick.clip_text = true
		line.add_child(nick)
		line.add_child(Kit.stars(entry["stars"], 34))
		var score := Kit.label(str(entry["score"]), 36, Kit.BLUE)
		score.custom_minimum_size.x = 120
		score.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		line.add_child(score)
	column.add_child(Kit.centered(Kit.button("Về màn chính", Kit.BLUE, Router.go.bind("home"), 32, "home")))
