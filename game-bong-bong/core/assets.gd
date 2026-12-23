extends Node
## Lấy hình, phát giọng đọc và âm thanh theo tên (autoload Assets).
## Thiếu file sẽ tự rơi về giọng đọc máy (TTS) hoặc im lặng, không bao giờ lỗi.

const MUSIC_DB := -14.0
const MUSIC_DUCKED_DB := -24.0
const SFX_DB := -4.0

var _voice := ""
var _next_word := {}
var _player := AudioStreamPlayer.new()
var _music := AudioStreamPlayer.new()
var _sfx: Array[AudioStreamPlayer] = []
var _next_sfx := 0
var _cache := {}


func _ready() -> void:
	AudioServer.set_bus_volume_db(0, -3.0)
	AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_player)
	_player.finished.connect(func() -> void:
		if not _next_word.is_empty():
			speak(_next_word))
	add_child(_music)
	_music.volume_db = MUSIC_DB
	for i in 6:
		var player := AudioStreamPlayer.new()
		player.volume_db = SFX_DB
		add_child(player)
		_sfx.append(player)
	var voices := DisplayServer.tts_get_voices_for_language("en")
	if not voices.is_empty():
		_voice = voices[0]


func _process(delta: float) -> void:
	var target := -80.0 if Session.muted else (MUSIC_DUCKED_DB if _player.playing else MUSIC_DB)
	_music.volume_db = move_toward(_music.volume_db, target, delta * 60.0)


func set_muted(value: bool) -> void:
	Session.muted = value
	AudioServer.set_bus_mute(0, value)


func theme_texture(texture_name: String) -> Texture2D:
	return _load("res://themes/%s/%s.png" % [Session.theme_id, texture_name]) as Texture2D


func icon(icon_name: String) -> Texture2D:
	return _load("res://ui/icons/%s.png" % icon_name) as Texture2D


func word_texture(item: Dictionary) -> Texture2D:
	var img_name := str(item.get("image", ""))
	if img_name.is_empty():
		return null
	return _load("res://packs/images/%s.png" % img_name) as Texture2D


func speak(item: Dictionary, wait := false) -> void:
	if Session.muted:
		return
	if wait and _player.playing:
		_next_word = item
		return
	_next_word = {}
	var stream := _load(_voice_path(item)) as AudioStream
	if stream:
		_player.stream = stream
		_player.play()
	else:
		var text := str(item.get("text", ""))
		if not text.is_empty():
			if OS.has_feature("web"):
				var escaped := text.replace("\\", "\\\\").replace("'", "\\'")
				JavaScriptBridge.eval("try{if(window.speechSynthesis){speechSynthesis.cancel();var u=new SpeechSynthesisUtterance('%s');u.lang='en-US';u.rate=0.85;speechSynthesis.speak(u);}}catch(e){}" % escaped)
			elif _voice != "":
				DisplayServer.tts_stop()
				DisplayServer.tts_speak(text, _voice, 85, 1.0, 0.85)


func speak_clip(clip_name: String) -> void:
	if Session.muted:
		return
	var stream := _load("res://audio/words/%s.mp3" % clip_name) as AudioStream
	if stream:
		_player.stream = stream
		_player.play()


func hush() -> void:
	_next_word = {}
	_player.stop()


func sfx(sound: String, pitch := 1.0) -> void:
	if Session.muted:
		return
	var stream := _load("res://audio/sfx/%s.mp3" % sound) as AudioStream
	if stream == null:
		# Fallback an toàn nếu file SFX riêng chưa có
		var fallback: String = str({"pop": "correct", "boing": "wrong", "shoot": "tap", "rescue": "celebrate", "owl_help": "star"}.get(sound, ""))
		if not fallback.is_empty():
			stream = _load("res://audio/sfx/%s.mp3" % fallback) as AudioStream
	if stream:
		_sfx[_next_sfx].stream = stream
		_sfx[_next_sfx].pitch_scale = pitch
		_sfx[_next_sfx].play()
		_next_sfx = (_next_sfx + 1) % _sfx.size()


func play_music() -> void:
	if _music.playing:
		return
	var stream := _load("res://audio/music-day.mp3") as AudioStreamMP3
	if stream == null:
		stream = _load("res://audio/music.mp3") as AudioStreamMP3
	if stream:
		stream.loop = true
		_music.stream = stream
		_music.play()


func _voice_path(item: Dictionary) -> String:
	return "res://audio/words/%s.mp3" % str(item.get("audio", ""))


func _load(path: String) -> Resource:
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _cache[path]
