extends Node
## Trạng thái phiên chơi hiện tại (autoload Session) + tự động nạp file ngân hàng từ ngoài (ngan-hang-tu.json).

signal external_packs_loaded
signal layout_changed(is_portrait: bool, vp_size: Vector2)

var profile_id := ""
var pack_id := "hello-2027-l1-1"
var level := 1
var theme_id := "vuon-may"
var is_tet := false
var muted := false
var skip_learn := false
var custom_packs: Dictionary = {}  # id -> pack Dictionary nạp từ file ngoài ngan-hang-tu.json
var custom_pack_order: Array[String] = []
var _external_loaded := false
var _http: HTTPRequest
var _portrait := false


func _ready() -> void:
	if OS.has_feature("web"):
		var location := JavaScriptBridge.get_interface("location")
		is_tet = str(location.search).trim_prefix("?").split("&").has("theme=tet")
	else:
		is_tet = OS.get_cmdline_user_args().has("--theme=tet")
	get_tree().root.size_changed.connect(_on_window_resized)
	_on_window_resized()
	load_external_word_bank()


func is_portrait() -> bool:
	return _portrait


func _on_window_resized() -> void:
	var win := DisplayServer.window_get_size()
	if win.x <= 0 or win.y <= 0:
		return
	var want_portrait := win.y > win.x
	var target_scale := Vector2i(720, 1280) if want_portrait else Vector2i(1280, 720)
	if get_tree().root.content_scale_size != target_scale:
		get_tree().root.content_scale_size = target_scale
	_portrait = want_portrait
	layout_changed.emit(_portrait, get_viewport().get_visible_rect().size)


func load_external_word_bank() -> void:
	if _external_loaded:
		return
	_external_loaded = true
	if OS.has_feature("web"):
		# Tải trực tiếp file ngan-hang-tu.json nằm cùng thư mục với index.html (không cần build lại game)
		_http = HTTPRequest.new()
		add_child(_http)
		_http.request_completed.connect(_on_web_bank_loaded)
		var document := JavaScriptBridge.get_interface("document")
		var file := "ngan-hang-tu.json?t=%d" % Time.get_unix_time_from_system()
		var bank_url: JavaScriptObject = JavaScriptBridge.create_object("URL", file, document.baseURI)
		var err := _http.request(str(bank_url.href))
		if err != OK:
			_http.queue_free()
	else:
		# Bản desktop/Godot: tìm file ngoài ngan-hang-tu.json ở thư mục web-bong-bong hoặc cạnh file chạy
		var candidates := [
			ProjectSettings.globalize_path("res://../web-bong-bong/ngan-hang-tu.json"),
			ProjectSettings.globalize_path("res://../build/web-bong-bong/ngan-hang-tu.json"),
			OS.get_executable_path().get_base_dir().path_join("ngan-hang-tu.json"),
		]
		for path: String in candidates:
			if FileAccess.file_exists(path):
				_apply_external_bundle_text(FileAccess.get_file_as_string(path))
				break


func _on_web_bank_loaded(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result == HTTPRequest.RESULT_SUCCESS and response_code == 200:
		_apply_external_bundle_text(body.get_string_from_utf8())
	if is_instance_valid(_http):
		_http.queue_free()


func _apply_external_bundle_text(json_text: String) -> void:
	var count := PackLoader.load_external_bundle_json(json_text)
	if count > 0:
		if not custom_pack_order.is_empty() and PackLoader.load_pack(pack_id).is_empty():
			pack_id = custom_pack_order[0]
		for pid: String in custom_pack_order:
			if custom_packs.has(pid) and not bool(custom_packs[pid].get("hidden", false)):
				Assets.preload_pack_images(custom_packs[pid] as Dictionary)
		external_packs_loaded.emit()


func select_default_profile() -> void:
	if profile_id != "" and not SaveStore.profile(profile_id).is_empty():
		return
	var profiles := SaveStore.profiles()
	if profiles.is_empty():
		profile_id = SaveStore.add_profile("Bin", "fox", 1)
	else:
		profile_id = SaveStore.last_profile_id()
		if profile_id.is_empty() or SaveStore.profile(profile_id).is_empty():
			profile_id = str(profiles[0]["id"])
	var p := SaveStore.profile(profile_id)
	if p.has("level"):
		level = clampi(int(p["level"]), 1, 2)
		pack_id = PackLoader.id_for_level(pack_id, level)


## Chọn bài; bài chia theo level thì đổi luôn mức độ của bé cho khớp.
func choose_pack(info: Dictionary) -> void:
	pack_id = str(info.get("id", ""))
	if info.has("level"):
		set_level(int(info["level"]))


func set_level(new_level: int) -> void:
	level = clampi(new_level, 1, 2)
	pack_id = PackLoader.id_for_level(pack_id, level)
	if profile_id != "":
		SaveStore.set_level(profile_id, level)
