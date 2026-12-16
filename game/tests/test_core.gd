extends RefCounted


func run(t) -> void:
	var seconds := 0.0
	var questions := 0
	var candies := 0
	for stage in Balance.STAGE_SECONDS:
		seconds += Balance.STAGE_SECONDS[stage]
		questions += Balance.STAGE_QUESTIONS[stage]
		candies += Balance.STAGE_QUESTIONS[stage] * Balance.STAGE_CANDIES_PER_QUESTION[stage]
	t.check(seconds == 300.0, "tổng 300 giây")
	t.check(questions == Balance.TOTAL_QUESTIONS, "tổng 40 câu")
	t.check(candies == Balance.TOTAL_CANDIES, "tổng 100 kẹo")
	var score := candies * Balance.POINTS_CANDY
	for streak in range(1, questions + 1):
		score += Balance.POINTS_CORRECT * Balance.multiplier(streak)
	t.check(score == Balance.MAX_SCORE, "điểm tối đa 11.700")
	t.check(Balance.stars(0.95) == 3 and Balance.stars(0.8) == 2 and Balance.stars(0.6) == 1 and Balance.stars(0.59) == 0, "mốc sao")
