extends Node
## Tính điểm, chuỗi combo, thưởng giải cứu mascot, sao và huy hiệu (autoload ScoreKeeper).

const BADGE_FIRST_RESCUE := "first_rescue"
const BADGE_THREE_STARS := "three_stars"
const BADGE_HERO := "rescue_hero"
const BADGE_PERFECT := "perfect"
const BADGE_STREAK_10 := "streak_10"

var score := 0
var streak := 0
var correct_count := 0
var total_answered := 0
var rescued_count := 0
var perfect_rescues := 0
var _best_streak := 0
var _weak: Array[String] = []
var _asked: Array[String] = []
var _pack_id := ""
var _level := 1
var _finished := false


func _ready() -> void:
	Events.run_started.connect(_on_run_started)
	Events.question_answered.connect(_on_answered)
	Events.mascot_rescued.connect(_on_rescued)
	Events.run_finished.connect(_on_finished)


func _on_run_started(pack_id: String, level: int) -> void:
	score = 0
	streak = 0
	correct_count = 0
	total_answered = 0
	rescued_count = 0
	perfect_rescues = 0
	_best_streak = 0
	_weak.clear()
	_asked.clear()
	_pack_id = pack_id
	_level = level
	_finished = false
	_emit_score()


func _on_answered(question: Question, correct: bool) -> void:
	if _finished:
		return
	total_answered += 1
	var id := str(question.item.get("id", "")) if question != null else ""
	if id != "" and not _asked.has(id):
		_asked.append(id)
	if correct:
		streak += 1
		_best_streak = maxi(_best_streak, streak)
		correct_count += 1
		score += Balance.question_points(streak)
	else:
		streak = 0
		if id != "" and not _weak.has(id):
			_weak.append(id)
	_emit_score()


func _on_rescued(_round_index: int, _mascot_id: String, perfect: bool) -> void:
	if _finished:
		return
	rescued_count += 1
	if perfect:
		perfect_rescues += 1
		score += Balance.POINTS_RESCUE_BONUS
		_emit_score()


func _on_finished() -> void:
	if _finished:
		return
	_finished = true
	var denom := maxi(total_answered, Balance.TOTAL_QUESTIONS)
	var accuracy := float(correct_count) / float(denom)
	var stars := Balance.stars(accuracy)
	var owned: Array = []
	var old_best := -1
	var has_profile := Session.profile_id != ""
	if has_profile:
		var p := SaveStore.profile(Session.profile_id)
		owned = p.get("badges", [])
		var best: Dictionary = p.get("best", {})
		var key := "%s|%d" % [_pack_id, _level]
		if best.has(key):
			old_best = int(best[key]["score"])
	var earned: Array[String] = [BADGE_FIRST_RESCUE]
	if stars == 3:
		earned.append(BADGE_THREE_STARS)
	if perfect_rescues >= Balance.TOTAL_ROUNDS:
		earned.append(BADGE_HERO)
	if correct_count >= denom:
		earned.append(BADGE_PERFECT)
	if _best_streak >= 10:
		earned.append(BADGE_STREAK_10)
	var new_badges: Array[String] = []
	for badge in earned:
		if not owned.has(badge):
			new_badges.append(badge)
	var result := {
		"pack_id": _pack_id,
		"level": _level,
		"score": score,
		"correct": correct_count,
		"total": denom,
		"accuracy": accuracy,
		"stars": stars,
		"rescued": rescued_count,
		"perfect_rescues": perfect_rescues,
		"best_streak": _best_streak,
		"weak": _weak.duplicate(),
		"asked": _asked.duplicate(),
		"is_best": score > old_best,
		"new_badges": new_badges,
	}
	if has_profile:
		SaveStore.save_result(Session.profile_id, result)
	Events.result_ready.emit(result)


func _emit_score() -> void:
	Events.score_changed.emit(score, streak, Balance.multiplier(streak))
