extends Node
## Lấy hình, phát giọng đọc và âm thanh theo tên (autoload Assets).
## Thiếu file sẽ tự rơi về giọng đọc máy (TTS) hoặc im lặng, không bao giờ lỗi.

signal word_texture_ready(img_key: String)

const MUSIC_DB := -14.0
const MUSIC_DUCKED_DB := -24.0
const SFX_DB := -4.0

var _voice := ""
var _next_word := {}
var _tts_left := 0.0  # giây còn lại (ước lượng) của lời đọc bằng giọng máy
var _player := AudioStreamPlayer.new()
var _music := AudioStreamPlayer.new()
var _sfx: Array[AudioStreamPlayer] = []
var _next_sfx := 0
var _cache := {}
var _ext_textures := {}
var _pending_images := {}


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
	var target := -80.0 if Session.muted else (MUSIC_DUCKED_DB if is_speaking() else MUSIC_DB)
	_music.volume_db = move_toward(_music.volume_db, target, delta * 60.0)
	if _tts_left > 0.0:
		_tts_left -= delta
		if _tts_left <= 0.0 and not _next_word.is_empty():
			speak(_next_word)


func set_muted(value: bool) -> void:
	Session.muted = value
	AudioServer.set_bus_mute(0, value)


func theme_texture(texture_name: String) -> Texture2D:
	return _load("res://themes/%s/%s.png" % [Session.theme_id, texture_name]) as Texture2D


func icon(icon_name: String) -> Texture2D:
	return _load("res://ui/icons/%s.png" % icon_name) as Texture2D


func word_texture(item: Dictionary) -> Texture2D:
	var img_val := str(item.get("image", "")).strip_edges()
	if img_val.is_empty():
		return null
	if _ext_textures.has(img_val):
		return _ext_textures[img_val] as Texture2D

	# 1. Ảnh nhúng trực tiếp trong 1 file ngan-hang-tu.json (data:image/png;base64,...)
	if img_val.begins_with("data:image/"):
		var tex := _decode_data_uri(img_val)
		if tex:
			_ext_textures[img_val] = tex
		return tex

	# 2. Ảnh đóng gói sẵn trong game (res://packs/images/<name>.png)
	if not img_val.begins_with("http://") and not img_val.begins_with("https://") and not img_val.contains("/"):
		var base_name := img_val.get_basename() if img_val.contains(".") else img_val
		var builtin := _load("res://packs/images/%s.png" % base_name) as Texture2D
		if builtin:
			return builtin

	# 3. Ảnh ngoài (URL https://..., đường dẫn tương đối images/ten.png, hoặc file trên máy)
	_request_external_image(img_val)
	return null


func preload_pack_images(pack: Dictionary) -> void:
	for raw: Variant in pack.get("items", []):
		if raw is Dictionary:
			word_texture(raw as Dictionary)
	for q: Variant in pack.get("questions", []):
		word_texture({"image": q["image"]})
		if q["kind"] == "LISTEN_IMAGE":
			for img: Variant in q["steps"][0]["choices"]:
				word_texture({"image": img})


func _decode_data_uri(uri: String) -> Texture2D:
	var comma := uri.find(",")
	if comma == -1:
		return null
	var header := uri.substr(0, comma).to_lower()
	var b64 := uri.substr(comma + 1).strip_edges()
	var bytes := Marshalls.base64_to_raw(b64)
	if bytes.is_empty():
		return null
	return _bytes_to_texture(bytes, header)


func _bytes_to_texture(bytes: PackedByteArray, hint := "") -> Texture2D:
	var img := Image.new()
	var err := ERR_INVALID_DATA
	var h := hint.to_lower()
	if h.contains("png") or (bytes.size() >= 4 and bytes[0] == 0x89 and bytes[1] == 0x50):
		err = img.load_png_from_buffer(bytes)
	elif h.contains("webp") or (bytes.size() >= 12 and bytes[8] == 0x57 and bytes[9] == 0x45):
		err = img.load_webp_from_buffer(bytes)
	elif h.contains("jpg") or h.contains("jpeg") or (bytes.size() >= 2 and bytes[0] == 0xFF and bytes[1] == 0xD8):
		err = img.load_jpg_from_buffer(bytes)
	else:
		err = img.load_png_from_buffer(bytes)
		if err != OK:
			err = img.load_jpg_from_buffer(bytes)
		if err != OK:
			err = img.load_webp_from_buffer(bytes)
	if err != OK:
		return null
	img.generate_mipmaps()  # thu nhỏ vẫn mịn như hình đóng gói sẵn
	return ImageTexture.create_from_image(img)


func _request_external_image(img_val: String) -> void:
	if _pending_images.has(img_val) or _ext_textures.has(img_val):
		return
	_pending_images[img_val] = true

	if OS.has_feature("web"):
		var url := img_val
		if not url.begins_with("http://") and not url.begins_with("https://"):
			var rel := url if (url.contains("/") or url.contains(".")) else ("images/%s.png" % url)
			var document := JavaScriptBridge.get_interface("document")
			var resolved: JavaScriptObject = JavaScriptBridge.create_object("URL", rel, document.baseURI)
			url = str(resolved.href)
		var http := HTTPRequest.new()
		add_child(http)
		http.request_completed.connect(func(res: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
			_pending_images.erase(img_val)
			if res == HTTPRequest.RESULT_SUCCESS and code == 200 and not body.is_empty():
				var tex := _bytes_to_texture(body, img_val)
				if tex:
					_ext_textures[img_val] = tex
					word_texture_ready.emit(img_val)
			http.queue_free())
		if http.request(url) != OK:
			_pending_images.erase(img_val)
			http.queue_free()
	else:
		if img_val.begins_with("http://") or img_val.begins_with("https://"):
			var http := HTTPRequest.new()
			add_child(http)
			http.request_completed.connect(func(res: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
				_pending_images.erase(img_val)
				if res == HTTPRequest.RESULT_SUCCESS and code == 200 and not body.is_empty():
					var tex := _bytes_to_texture(body, img_val)
					if tex:
						_ext_textures[img_val] = tex
						word_texture_ready.emit(img_val)
				http.queue_free())
			if http.request(img_val) != OK:
				_pending_images.erase(img_val)
				http.queue_free()
			return
		var rel := img_val if (img_val.contains("/") or img_val.contains(".")) else ("images/%s.png" % img_val)
		var candidates := [
			img_val,
			ProjectSettings.globalize_path("res://../web-bong-bong").path_join(rel),
			ProjectSettings.globalize_path("res://../build/web-bong-bong").path_join(rel),
			OS.get_executable_path().get_base_dir().path_join(rel),
		]
		for p: String in candidates:
			if FileAccess.file_exists(p):
				var bytes := FileAccess.get_file_as_bytes(p)
				var tex := _bytes_to_texture(bytes, p)
				if tex:
					_ext_textures[img_val] = tex
					word_texture_ready.emit(img_val)
				break
		_pending_images.erase(img_val)


func speak(item: Dictionary, wait := false) -> void:
	if Session.muted:
		return
	if wait and is_speaking():
		_next_word = item
		return
	_next_word = {}
	_stop_tts()
	var stream := _load(_voice_path(item)) as AudioStream
	if stream:
		_player.stream = stream
		_player.play()
	else:
		var text := str(item.get("text", ""))
		if not text.is_empty():
			_player.stop()
			_tts_left = _tts_length(text)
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


func is_speaking() -> bool:
	return _player.playing or _tts_left > 0.0


func voice_length(item: Dictionary) -> float:
	var stream := _load(_voice_path(item)) as AudioStream
	if Session.muted:
		return 0.0
	return stream.get_length() if stream else _tts_length(str(item.get("text", "")))


func _tts_length(text: String) -> float:
	return 0.7 + text.length() * 0.085


func _stop_tts() -> void:
	if _tts_left <= 0.0:
		return
	_tts_left = 0.0
	if OS.has_feature("web"):
		JavaScriptBridge.eval("try{speechSynthesis.cancel()}catch(e){}")
	else:
		DisplayServer.tts_stop()


func hush() -> void:
	_next_word = {}
	_stop_tts()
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
