class_name Question
extends RefCounted
## Một câu hỏi. Mỗi phần tử của steps là một cổng:
## {"choices": Array[String], "answer_index": int}
## choices là id mục từ (LISTEN_PICTURE, PICTURE_TEXT), chữ cái (SPELL_LETTERS) hoặc từ (ORDER_WORDS).

enum Kind { LISTEN_PICTURE, PICTURE_TEXT, SPELL_LETTERS, ORDER_WORDS }

var kind: Kind
var item: Dictionary
var steps: Array[Dictionary] = []
## Chỉ cho hai kiểu ghép: toàn bộ chữ cái/từ theo thứ tự, và vị trí các ô trống bé phải điền
## (steps[i] ứng với blanks[i]).
var tokens: Array[String] = []
var blanks: Array[int] = []


func answer(step: int) -> String:
	return steps[step]["choices"][steps[step]["answer_index"]]


func is_building() -> bool:
	return kind == Kind.SPELL_LETTERS or kind == Kind.ORDER_WORDS
