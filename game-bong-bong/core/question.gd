class_name Question
extends RefCounted
## Một câu hỏi trong Bong Bóng Giải Cứu.
## steps: danh sách bước bắn {"choices": Array[String], "answer_index": int}

enum Kind { LISTEN_IMAGE, IMAGE_WORD, SPELL_LETTERS, ORDER_WORDS }

var kind: Kind
var item: Dictionary = {}
var steps: Array[Dictionary] = []
var tokens: Array[String] = []
var blanks: Array[int] = []
## Câu soạn sẵn (gói có "questions"): lời đọc đề và lời mẫu riêng, lựa chọn là mã hình hoặc chữ nguyên văn.
var fixed := false
var prompt: Dictionary = {}
var model: Dictionary = {}
var picture := ""


func spoken_prompt() -> Dictionary:
	return prompt if fixed else item


func picture_item() -> Dictionary:
	return {"image": picture} if fixed else item


func answer(step: int) -> String:
	return steps[step]["choices"][steps[step]["answer_index"]]


func is_building() -> bool:
	return kind == Kind.SPELL_LETTERS or kind == Kind.ORDER_WORDS
