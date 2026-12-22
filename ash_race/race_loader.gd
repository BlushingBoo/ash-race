extends Node

const MOD_DIR := "user://ash_race/"
const MANIFEST_URL := "https://github.com/BlushingBoo/ash-race/releases/latest/download/manifest.json"
const CORE_SCRIPTS: Array[String] = [
	"race_blocks.gd",
	"race_gen.gd",
	"race_main.gd",
	"race_net.gd",
	"race_ui.gd",
	"race_world.gd",
]

var _main_node: Node = null
var _http: HTTPRequest = null
var _checking := false
var _updating := false
var _skipped_hashes: Dictionary = {}
var _pending_manifest: Dictionary = {}
var _download_queue: Array[String] = []
var _downloaded_files: Dictionary = {}

var _overlay: CanvasLayer = null
var _panel: PanelContainer = null
var _title_lbl: Label = null
var _body_lbl: Label = null
var _update_btn: Button = null
var _skip_btn: Button = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_http = HTTPRequest.new()
	_http.name = "UpdateHttp"
	_http.timeout = 10.0
	_http.max_redirects = 8
	add_child(_http)
	_build_update_ui()
	_spawn_main()
	call_deferred("_check_for_updates")

func _spawn_main() -> void:
	var main_script: GDScript = ResourceLoader.load(MOD_DIR + "race_main.gd", "", ResourceLoader.CACHE_MODE_IGNORE)
	if main_script == null:
		push_error("[AshRace] Failed to load race_main.gd from " + MOD_DIR)
		return
	_main_node = main_script.new()
	_main_node.name = "AshRaceMain"
	add_child(_main_node)

func _compute_local_hash() -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	for fname in CORE_SCRIPTS:
		var p: String = MOD_DIR + fname
		var content := ""
		if FileAccess.file_exists(p):
			content = FileAccess.get_file_as_string(p).replace("\r\n", "\n")
		ctx.update((fname + "\n" + content + "\n").to_utf8_buffer())
	return ctx.finish().hex_encode().substr(0, 8)

func _compute_dict_hash(file_map: Dictionary) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	for fname in CORE_SCRIPTS:
		var content: String = String(file_map.get(fname, "")).replace("\r\n", "\n")
		ctx.update((fname + "\n" + content + "\n").to_utf8_buffer())
	return ctx.finish().hex_encode().substr(0, 8)

func _is_safe_to_prompt() -> bool:
	if _main_node != null and is_instance_valid(_main_node):
		if bool(_main_node.get("race_active")):
			return false
	return true

func _check_for_updates() -> void:
	if _checking or _updating or _http == null:
		return
	_checking = true
	if _http.request_completed.is_connected(_on_file_downloaded):
		_http.request_completed.disconnect(_on_file_downloaded)
	if not _http.request_completed.is_connected(_on_manifest_downloaded):
		_http.request_completed.connect(_on_manifest_downloaded)
	var headers := PackedStringArray(["User-Agent: AshRace-Updater/1.0"])
	var err := _http.request(MANIFEST_URL, headers)
	if err != OK:
		_checking = false

func _on_manifest_downloaded(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_checking = false
	if _http.request_completed.is_connected(_on_manifest_downloaded):
		_http.request_completed.disconnect(_on_manifest_downloaded)
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		return
	var parsed = JSON.parse_string(body.get_string_from_utf8())
	if not (parsed is Dictionary):
		return
	var remote_hash: String = String(parsed.get("build_hash", "")).strip_edges().to_lower()
	var remote_ver: String = String(parsed.get("version", "")).strip_edges()
	var files = parsed.get("files", null)
	if remote_hash.length() != 8 or not (files is Dictionary):
		return
	for fname in CORE_SCRIPTS:
		if not files.has(fname) or String(files[fname]) == "":
			return
	var local_hash := _compute_local_hash().to_lower()
	if remote_hash == local_hash or _skipped_hashes.has(remote_hash):
		return
	var local_ver := ""
	if _main_node != null and is_instance_valid(_main_node):
		var mv = _main_node.get("MOD_VERSION")
		if mv != null:
			local_ver = String(mv).strip_edges()
	# Never prompt to downgrade or overwrite a local dev build at the same/newer version.
	if local_ver != "" and remote_ver != "":
		if _compare_versions(remote_ver, local_ver) <= 0:
			return
	if not _is_safe_to_prompt():
		return
	_pending_manifest = parsed
	var local_label := ("%s (%s)" % [local_ver, local_hash]) if local_ver != "" else local_hash
	_show_prompt(
		"ASH RACE UPDATE AVAILABLE",
		"New release %s (%s) is available.\nInstalled build: %s\n\nUpdate now without restarting?" % [
			remote_ver if remote_ver != "" else "update",
			remote_hash,
			local_label,
		],
		true
	)

func _parse_version(ver: String) -> Array[int]:
	var cleaned := ver.strip_edges().to_lower()
	if cleaned.begins_with("v"):
		cleaned = cleaned.substr(1)
	var out: Array[int] = [0, 0, 0]
	var parts := cleaned.split(".")
	for i in range(mini(3, parts.size())):
		out[i] = int(parts[i])
	return out

func _compare_versions(a: String, b: String) -> int:
	var va := _parse_version(a)
	var vb := _parse_version(b)
	for i in 3:
		if va[i] < vb[i]:
			return -1
		if va[i] > vb[i]:
			return 1
	return 0

func _on_update_pressed() -> void:
	if _updating or _pending_manifest.is_empty():
		return
	if not _is_safe_to_prompt():
		_hide_prompt()
		return
	_updating = true
	_downloaded_files.clear()
	_download_queue.clear()
	for fname in CORE_SCRIPTS:
		_download_queue.append(fname)
	_update_btn.visible = false
	_skip_btn.disabled = true
	_skip_btn.text = "WORKING..."
	_download_next_file()

func _download_next_file() -> void:
	if _download_queue.is_empty():
		_finish_update()
		return
	var fname: String = _download_queue[0]
	var files: Dictionary = _pending_manifest["files"]
	var url: String = String(files.get(fname, ""))
	var done_count := CORE_SCRIPTS.size() - _download_queue.size() + 1
	_body_lbl.text = "Downloading %d/%d: %s..." % [done_count, CORE_SCRIPTS.size(), fname]
	if _http.request_completed.is_connected(_on_manifest_downloaded):
		_http.request_completed.disconnect(_on_manifest_downloaded)
	if not _http.request_completed.is_connected(_on_file_downloaded):
		_http.request_completed.connect(_on_file_downloaded)
	var headers := PackedStringArray(["User-Agent: AshRace-Updater/1.0"])
	var err := _http.request(url, headers)
	if err != OK:
		_fail_update("Failed to start download for %s." % fname)

func _on_file_downloaded(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if _download_queue.is_empty():
		return
	var fname: String = _download_queue.pop_front()
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200 or body.is_empty():
		_fail_update("Download failed for %s (HTTP %d). Existing files were not modified." % [fname, response_code])
		return
	_downloaded_files[fname] = body.get_string_from_utf8().replace("\r\n", "\n")
	_download_next_file()

func _fail_update(reason: String) -> void:
	_updating = false
	if _http.request_completed.is_connected(_on_file_downloaded):
		_http.request_completed.disconnect(_on_file_downloaded)
	_downloaded_files.clear()
	_download_queue.clear()
	_title_lbl.text = "UPDATE FAILED"
	_body_lbl.text = reason
	_update_btn.visible = false
	_skip_btn.disabled = false
	_skip_btn.text = "CLOSE"
	_skip_btn.grab_focus()

func _finish_update() -> void:
	if _http.request_completed.is_connected(_on_file_downloaded):
		_http.request_completed.disconnect(_on_file_downloaded)
	var expected_hash: String = String(_pending_manifest.get("build_hash", "")).strip_edges().to_lower()
	var actual_hash := _compute_dict_hash(_downloaded_files).to_lower()
	if actual_hash != expected_hash:
		_fail_update("Checksum mismatch (expected %s, got %s). Update aborted safely." % [expected_hash, actual_hash])
		return

	_body_lbl.text = "Applying update (%s)..." % actual_hash
	for fname in CORE_SCRIPTS:
		var p: String = MOD_DIR + fname
		var f := FileAccess.open(p, FileAccess.WRITE)
		if f == null:
			_fail_update("Could not write %s." % p)
			return
		f.store_string(String(_downloaded_files[fname]))
		f.close()

	await _hot_swap_main()
	_updating = false
	var ver: String = String(_pending_manifest.get("version", ""))
	_title_lbl.text = "ASH RACE UPDATED"
	_body_lbl.text = "Updated to %s (%s) — ready to play!" % [ver if ver != "" else "latest", actual_hash]
	_update_btn.visible = false
	_skip_btn.disabled = false
	_skip_btn.text = "OK"
	_skip_btn.grab_focus()

func _hot_swap_main() -> void:
	if _main_node != null and is_instance_valid(_main_node):
		if _main_node.has_method("prepare_hot_reload"):
			_main_node.prepare_hot_reload()
		remove_child(_main_node)
		_main_node.queue_free()
		_main_node = null
	await get_tree().process_frame
	_spawn_main()

func _on_skip_pressed() -> void:
	if _updating:
		return
	var rhash: String = String(_pending_manifest.get("build_hash", "")).strip_edges().to_lower()
	if rhash != "":
		_skipped_hashes[rhash] = true
	_hide_prompt()

func _input(event: InputEvent) -> void:
	if _overlay == null or not _overlay.visible or _updating:
		return
	var cancel := event.is_action_pressed("ioa_escape") or event.is_action_pressed("ui_cancel")
	if not cancel and event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B:
		cancel = true
	if cancel:
		_on_skip_pressed()
		get_viewport().set_input_as_handled()

func _build_update_ui() -> void:
	_overlay = CanvasLayer.new()
	_overlay.name = "AshRaceUpdateOverlay"
	_overlay.layer = 40
	_overlay.visible = false
	add_child(_overlay)

	var dimmer := ColorRect.new()
	dimmer.set_anchors_preset(Control.PRESET_FULL_RECT)
	dimmer.color = Color(0.0, 0.0, 0.0, 0.68)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.add_child(dimmer)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.offset_left = -195
	_panel.offset_top = -76
	_panel.offset_right = 195
	_panel.offset_bottom = 76
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.03, 0.03, 0.96)
	sb.border_color = Color(0.68, 0.0, 0.0, 0.95)
	sb.set_border_width_all(2)
	sb.set_content_margin_all(12)
	_panel.add_theme_stylebox_override("panel", sb)
	_overlay.add_child(_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_panel.add_child(vb)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_size_override("font_size", 14)
	_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.12, 0.12, 1.0))
	vb.add_child(_title_lbl)

	_body_lbl = Label.new()
	_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_lbl.add_theme_font_size_override("font_size", 11)
	_body_lbl.add_theme_color_override("font_color", Color(0.92, 0.88, 0.82, 1.0))
	vb.add_child(_body_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 18)
	vb.add_child(btn_row)

	_update_btn = _make_btn("UPDATE NOW", _on_update_pressed)
	_skip_btn = _make_btn("LATER", _on_skip_pressed)
	btn_row.add_child(_update_btn)
	btn_row.add_child(_skip_btn)
	_update_btn.focus_neighbor_right = _update_btn.get_path_to(_skip_btn)
	_skip_btn.focus_neighbor_left = _skip_btn.get_path_to(_update_btn)

func _make_btn(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", 12)
	var normal_sb := StyleBoxFlat.new()
	normal_sb.bg_color = Color(0.10, 0.10, 0.10, 1.0)
	normal_sb.border_color = Color(0.45, 0.45, 0.45, 0.9)
	normal_sb.set_border_width_all(1)
	normal_sb.content_margin_left = 10
	normal_sb.content_margin_right = 10
	normal_sb.content_margin_top = 4
	normal_sb.content_margin_bottom = 4
	var focus_sb := normal_sb.duplicate()
	focus_sb.bg_color = Color(0.58, 0.0, 0.0, 1.0)
	focus_sb.border_color = Color(1.0, 0.92, 0.65, 1.0)
	b.add_theme_stylebox_override("normal", normal_sb)
	b.add_theme_stylebox_override("hover", focus_sb)
	b.add_theme_stylebox_override("pressed", focus_sb)
	b.add_theme_stylebox_override("focus", focus_sb)
	b.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.85, 1.0))
	b.add_theme_color_override("font_focus_color", Color(1.0, 0.96, 0.85, 1.0))
	b.pressed.connect(cb)
	return b

func _show_prompt(title_text: String, body_text: String, show_update: bool) -> void:
	_title_lbl.text = title_text
	_body_lbl.text = body_text
	_update_btn.visible = show_update
	_skip_btn.disabled = false
	_skip_btn.text = "LATER" if show_update else "CLOSE"
	_overlay.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if show_update:
		_update_btn.call_deferred("grab_focus")
	else:
		_skip_btn.call_deferred("grab_focus")

func _hide_prompt() -> void:
	if _overlay != null:
		_overlay.visible = false
