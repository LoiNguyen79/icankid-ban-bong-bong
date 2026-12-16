extends Node
## Lấy hình và tiếng theo tên. Thiếu file thì trả null hoặc dùng giọng máy, không báo lỗi.

var _voice := ""
var _player := AudioStreamPlayer.new()
var _cache := {}


func _ready() -> void:
	add_child(_player)
	var voices := DisplayServer.tts_get_voices_for_language("en")
	if not voices.is_empty():
		_voice = voices[0]


## name: "boat", "envelope", "background"... trong theme hiện tại.
func theme_texture(texture_name: String) -> Texture2D:
	return _load("res://themes/%s/%s.png" % [Session.theme_id, texture_name]) as Texture2D


func word_texture(item: Dictionary) -> Texture2D:
	return _load("res://packs/images/%s.png" % item.get("image", "")) as Texture2D


func has_voice(item: Dictionary) -> bool:
	return _voice != "" or _load(_voice_path(item)) != null


func speak(item: Dictionary) -> void:
	var stream := _load(_voice_path(item)) as AudioStream
	if stream:
		_player.stream = stream
		_player.play()
	elif _voice != "":
		DisplayServer.tts_stop()
		DisplayServer.tts_speak(item.get("text", ""), _voice, 80, 1.0, 0.85)


func _voice_path(item: Dictionary) -> String:
	return "res://audio/words/%s.mp3" % item.get("audio", "")


func _load(path: String) -> Resource:
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _cache[path]
