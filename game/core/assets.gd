extends Node
## Lấy hình và phát tiếng theo tên. Thiếu file thì trả null, dùng giọng máy hoặc im lặng, không báo lỗi.

const MUSIC_DB := -15.0
const MUSIC_DUCKED_DB := -25.0
const SFX_DB := -5.0

var _voice := ""
var _next_word := {}
var _player := AudioStreamPlayer.new()
var _music := AudioStreamPlayer.new()
var _sfx: Array[AudioStreamPlayer] = []
var _next_sfx := 0
var _cache := {}


func _ready() -> void:
	# Giọng, hiệu ứng và nhạc cộng lại vượt ngưỡng sẽ rè.
	AudioServer.set_bus_volume_db(0, -4.0)
	AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_player)
	_player.finished.connect(func() -> void:
		if not _next_word.is_empty():
			speak(_next_word))
	add_child(_music)
	_music.volume_db = MUSIC_DB
	for i in 4:
		var player := AudioStreamPlayer.new()
		player.volume_db = SFX_DB
		add_child(player)
		_sfx.append(player)
	var voices := DisplayServer.tts_get_voices_for_language("en")
	if not voices.is_empty():
		_voice = voices[0]


func _process(delta: float) -> void:
	var target := MUSIC_DUCKED_DB if _player.playing else MUSIC_DB
	_music.volume_db = move_toward(_music.volume_db, target, delta * 50.0)


## Hình trong theme hiện tại: "boat", "envelope", "bg-home"...
func theme_texture(texture_name: String) -> Texture2D:
	return _load("res://themes/%s/%s.png" % [Session.theme_id, texture_name]) as Texture2D


func icon(icon_name: String) -> Texture2D:
	return _load("res://ui/icons/%s.png" % icon_name) as Texture2D


func word_texture(item: Dictionary) -> Texture2D:
	return _load("res://packs/images/%s.png" % item.get("image", "")) as Texture2D


func has_voice(item: Dictionary) -> bool:
	return _voice != "" or _load(_voice_path(item)) != null


## wait: đang đọc dở từ trước thì đọc xong rồi mới tới từ này.
func speak(item: Dictionary, wait := false) -> void:
	if wait and _player.playing:
		_next_word = item
		return
	_next_word = {}
	var stream := _load(_voice_path(item)) as AudioStream
	if stream:
		_player.stream = stream
		_player.play()
	elif _voice != "":
		DisplayServer.tts_stop()
		DisplayServer.tts_speak(item.get("text", ""), _voice, 80, 1.0, 0.85)


## Ngừng đọc, dùng khi chuyển màn.
func hush() -> void:
	_next_word = {}
	_player.stop()


## sound: "correct", "wrong", "candy", "tap", "finish", "star", "celebrate". pitch lớn hơn 1 là cao hơn.
func sfx(sound: String, pitch := 1.0) -> void:
	var stream := _load("res://audio/sfx/%s.mp3" % sound) as AudioStream
	if stream:
		_sfx[_next_sfx].stream = stream
		_sfx[_next_sfx].pitch_scale = pitch
		_sfx[_next_sfx].play()
		_next_sfx = (_next_sfx + 1) % _sfx.size()


func play_music() -> void:
	if _music.playing:
		return
	var stream := _load("res://audio/music.mp3") as AudioStreamMP3
	if stream:
		stream.loop = true
		_music.stream = stream
		_music.play()


func _voice_path(item: Dictionary) -> String:
	return "res://audio/words/%s.mp3" % item.get("audio", "")


func _load(path: String) -> Resource:
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _cache[path]
