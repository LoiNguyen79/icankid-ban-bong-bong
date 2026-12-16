class_name Balance
## Nơi duy nhất chứa con số cân bằng. Thời gian tính bằng giây.

enum Stage { INTRO, LEARN, LISTEN, READ, SPELL, MIX, OUTRO }

const STAGE_SECONDS := {
	Stage.INTRO: 15.0, Stage.LEARN: 40.0, Stage.LISTEN: 60.0, Stage.READ: 60.0,
	Stage.SPELL: 60.0, Stage.MIX: 45.0, Stage.OUTRO: 20.0,
}
const STAGE_QUESTIONS := {
	Stage.INTRO: 0, Stage.LEARN: 0, Stage.LISTEN: 12, Stage.READ: 12,
	Stage.SPELL: 4, Stage.MIX: 12, Stage.OUTRO: 0,
}
const STAGE_CANDIES_PER_QUESTION := {
	Stage.INTRO: 0, Stage.LEARN: 0, Stage.LISTEN: 2, Stage.READ: 2,
	Stage.SPELL: 7, Stage.MIX: 2, Stage.OUTRO: 0,
}
const TOTAL_QUESTIONS := 40
const TOTAL_CANDIES := 100
const PACK_ITEMS := 10

const POINTS_CORRECT := 100
const POINTS_CANDY := 10
const MAX_SCORE := 11700
const STAR_ACCURACY := [0.6, 0.8, 0.95]

const LEVEL_1_BLANKS := 2


static func lanes(level: int) -> int:
	return 2 if level == 1 else 3


static func multiplier(streak: int) -> int:
	if streak >= 10:
		return 3
	return 2 if streak >= 5 else 1


static func stars(accuracy: float) -> int:
	var count := 0
	for threshold: float in STAR_ACCURACY:
		if accuracy >= threshold - 0.0001:
			count += 1
	return count
