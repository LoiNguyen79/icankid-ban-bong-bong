extends Control


func _ready() -> void:
	var column := Kit.backdrop(self)
	column.add_child(Kit.label("🏆 Xếp hạng\n%s" % ["Lớp 1–2", "Lớp 3–5"][Session.level - 1], 48, Kit.YELLOW))
	var rows := Leaderboard.top(Session.pack_id, Session.level, 6)
	if rows.is_empty():
		column.add_child(Kit.label("Chưa có ai chơi bài này. Bé mở hàng nhé!", 30))
	for i in rows.size():
		var entry: Dictionary = rows[i]
		var line := Kit.row(column, 12)
		for cell: Array in [["%d" % (i + 1), 40], [Kit.MASCOTS.get(entry["mascot"], "🙂"), 60],
				[entry["nick"], 190], ["⭐".repeat(entry["stars"]), 140], ["%d" % entry["score"], 140]]:
			var text := Kit.label(cell[0], 32)
			text.custom_minimum_size.x = cell[1]
			line.add_child(text)
	column.add_child(Kit.button("Về màn chính", Kit.BLUE, Router.go.bind("home")))
