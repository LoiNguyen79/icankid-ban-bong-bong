extends Node
## Tín hiệu chung giữa các phần. Bên phát/bên nghe: xem docs/CODE-MAP.md mục 4.
@warning_ignore_start("unused_signal")

signal run_started(pack_id: String, level: int)
signal stage_started(stage: int)
signal question_shown(question: Question)
signal question_answered(question: Question, correct: bool)
signal candy_collected
signal score_changed(score: int, streak: int, multiplier: int)
signal run_finished
signal result_ready(result: Dictionary)
