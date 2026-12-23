extends Node
## Tín hiệu chung giữa các phần của Bong Bóng Giải Cứu.
@warning_ignore_start("unused_signal")

signal run_started(pack_id: String, level: int, question_count: int, round_count: int)
signal round_started(round_index: int, mascot_id: String, mode: int, total_questions: int)
signal question_shown(question: Question)
signal question_answered(question: Question, correct: bool)
signal mascot_altitude_changed(altitude: float)
signal mascot_rescued(round_index: int, mascot_id: String, perfect: bool)
signal owl_assisted(round_index: int)
signal powerup_triggered(kind: String)
signal score_changed(score: int, streak: int, multiplier: float)
signal run_finished
signal result_ready(result: Dictionary)
