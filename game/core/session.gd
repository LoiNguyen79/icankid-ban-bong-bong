extends Node
## Lựa chọn hiện tại của bé.

var profile_id := ""
var pack_id := "demo-new-year"
var level := 1
var theme_id := "tet"
var last_result: Dictionary = {}


func _ready() -> void:
	Events.result_ready.connect(func(result: Dictionary) -> void: last_result = result)
