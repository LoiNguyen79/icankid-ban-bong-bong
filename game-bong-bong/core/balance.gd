class_name Balance
## Nơi duy nhất chứa thông số cân bằng cho Bong Bóng Giải Cứu.

enum RoundMode { LISTEN_IMAGE, IMAGE_WORD, SPELL_LETTERS, MIXED_ORDER }

const DEFAULT_ROUNDS := [
	{"round_id": 1, "mascot": "hedgehog", "mode": RoundMode.LISTEN_IMAGE, "count": 8, "title": "Vòng 1: Giải cứu Nhím", "hint": "Nghe từ và bắn bong bóng có hình đúng!"},
	{"round_id": 2, "mascot": "fox", "mode": RoundMode.IMAGE_WORD, "count": 8, "title": "Vòng 2: Giải cứu Cáo", "hint": "Nhìn hình và bắn bong bóng có từ đúng!"},
	{"round_id": 3, "mascot": "hippo", "mode": RoundMode.SPELL_LETTERS, "count": 4, "title": "Vòng 3: Giải cứu Hà Mã", "hint": "Bắn đúng chữ cái còn thiếu để ghép từ!"},
	{"round_id": 4, "mascot": "monkey", "mode": RoundMode.MIXED_ORDER, "count": 8, "title": "Vòng 4: Giải cứu Khỉ", "hint": "Thử thách tổng hợp & ghép cụm từ!"},
]

const TOTAL_ROUNDS := 4
const TOTAL_QUESTIONS := 28
const PACK_MIN_ITEMS := 6
const PACK_DEFAULT_ITEMS := 10
const MIN_SPELL_ITEMS := 4

const POINTS_CORRECT := 100
const POINTS_RESCUE_BONUS := 300
const MAX_SCORE := 8350
const STAR_ACCURACY := [0.6, 0.8, 0.95]

const LEVEL_1_BLANKS := 2

# Vật lý độ cao mascot (0.0 = mặt đất an toàn, 1.0 = chạm mây cảnh báo -> Cú bay đỡ)
const START_ALTITUDE := 0.54
const SAFE_ASSIST_ALTITUDE := 0.56
const DRIFT_UP_LEVEL_1 := 0.036
const DRIFT_UP_LEVEL_2 := 0.055
const WRONG_PENALTY_ALTITUDE := 0.16
const BUBBLE_DIAMETER := 152.0


static func bubble_count(level: int) -> int:
	return 3 if level == 1 else 4


static func multiplier(streak: int) -> float:
	if streak >= 10:
		return 3.0
	if streak >= 6:
		return 2.0
	if streak >= 3:
		return 1.5
	return 1.0


static func question_points(streak: int) -> int:
	return int(round(POINTS_CORRECT * multiplier(streak)))


static func stars(accuracy: float) -> int:
	var count := 0
	for threshold: float in STAR_ACCURACY:
		if accuracy >= threshold - 0.0001:
			count += 1
	return count


static func mode_from_name(name_str: String) -> int:
	match name_str.to_upper():
		"LISTEN_IMAGE", "LISTEN_TO_IMAGE", "LISTEN_PICTURE":
			return RoundMode.LISTEN_IMAGE
		"IMAGE_WORD", "IMAGE_TO_WORD", "PICTURE_TEXT":
			return RoundMode.IMAGE_WORD
		"SPELL_LETTERS", "SPELL":
			return RoundMode.SPELL_LETTERS
		"MIXED_ORDER", "MIXED_AND_ORDER", "MIX":
			return RoundMode.MIXED_ORDER
	return RoundMode.LISTEN_IMAGE
