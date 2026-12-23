extends Node

const MOD_DIR := "user://ash_race/"
const MOD_VERSION := "1.1.3"
const CODE_ALPHABET := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const TEAM_NAMES := ["Ember", "Ash"]
const MODE_NAMES := ["Free-For-All", "Teams", "Team Rush"]
const TEAM_COLORS := [Color(1.0, 0.56, 0.34), Color(0.55, 0.80, 1.0)]
# Idols of Ash WorldEnvironment runs adjustment_brightness=2.0, adjustment_saturation=0.56, and a 1D
# color-correction LUT that clips any channel >= 0.563 to pure white (1.0). These 3D palette values
# are calibrated to stay below the clip knee so every player pill and 3D nameplate renders with a
# distinct, vivid color instead of blowing out to white.
const TEAM_LABEL3D_COLORS := [Color(0.38, 0.16, 0.02), Color(0.06, 0.24, 0.40)]
const PLAYER_PILL_PALETTE: Array[Color] = [
	Color(0.36, 0.00, 0.00), # Crimson Red
	Color(0.00, 0.08, 0.38), # Cobalt Blue
	Color(0.00, 0.33, 0.04), # Emerald Green
	Color(0.36, 0.23, 0.00), # Amber Gold
	Color(0.00, 0.30, 0.33), # Electric Cyan
	Color(0.24, 0.00, 0.38), # Royal Purple
	Color(0.36, 0.00, 0.24), # Hot Magenta
	Color(0.38, 0.13, 0.00), # Tangerine
	Color(0.21, 0.34, 0.00), # Lime Green
	Color(0.00, 0.31, 0.19), # Deep Teal
	Color(0.36, 0.04, 0.12), # Rose
	Color(0.04, 0.22, 0.38), # Sky Blue
]
# Matching 2D CanvasLayer UI colors (unaffected by the 3D WorldEnvironment LUT) for each palette slot.
const PLAYER_UI_PALETTE: Array[Color] = [
	Color(0.92, 0.22, 0.22), # Crimson Red
	Color(0.28, 0.48, 1.00), # Cobalt Blue
	Color(0.22, 0.86, 0.32), # Emerald Green
	Color(1.00, 0.72, 0.22), # Amber Gold
	Color(0.26, 0.90, 0.98), # Electric Cyan
	Color(0.76, 0.34, 1.00), # Royal Purple
	Color(1.00, 0.28, 0.72), # Hot Magenta
	Color(1.00, 0.48, 0.18), # Tangerine
	Color(0.64, 0.94, 0.22), # Lime Green
	Color(0.20, 0.86, 0.56), # Deep Teal
	Color(0.98, 0.34, 0.46), # Rose
	Color(0.34, 0.72, 1.00), # Sky Blue
]
const PILL_SHADER_CODE := """shader_type spatial;
render_mode unshaded, fog_disabled;

uniform vec4 pill_color : source_color = vec4(0.36, 0.0, 0.0, 1.0);

void fragment() {
	vec3 light_dir = normalize(vec3(0.28, 0.65, 0.70));
	float ndotl = clamp(dot(normalize(NORMAL), light_dir), 0.0, 1.0);
	float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float shade = mix(0.42, 1.05, ndotl * 0.55 + facing * 0.45);
	ALBEDO = pill_color.rgb * shade;
}
"""

const ROPE_SHADER_CODE := """
shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;

uniform vec4 rope_color : source_color = vec4(0.32, 0.28, 0.24, 1.0);

void fragment() {
	ALBEDO = rope_color.rgb;
}
"""

var gen
var net
var ui
var world_script

var menu_button: Button
var challenge_menu_button: Button
var menu_host: Node
var hidden_menu_nodes: Array[CanvasItem] = []
var load_banner: CanvasLayer
var _fallback_ember_sfx: AudioStreamPlayer
var leaving := false
var mod_ready := false
var race_active := false
var race_scene_seen := false
var practice_run := false
var race_seed := 1
var has_custom_seed := false
var custom_seed_value := 0
var race_difficulty := 1
var race_length := 1
var race_mode := 0
var race_team_mode := false
var race_lives := 0
var local_role := "climber"
var local_team := 0

var race_time := 0.0
var countdown := 0.0
var local_finished := false
var local_finish_time := 0.0
var local_forfeited := false
var local_forfeit_depth := 0.0
var local_conceded := false
var local_concede_time := 0.0
var local_concede_checkpoint := 0.0
var local_checkpoint_depth := 0.0
var spectating := false
var showing_results := false
var deaths := 0
var respawning := false
var sync_accum := 0.0
var scorecard_accum := 0.0
var progress_graph_accum := 0.0

var spectate_camera: Camera3D = null
var spectate_yaw := 0.0
var spectate_pitch := -0.35
var show_player_names := true
var show_progress_graph := true
var show_race_hud := false
var _spectate_origin_pos := Vector3.ZERO
var _spectate_origin_yaw := 0.0
var _has_spectate_origin := false
var _last_heal_msg_seen := false
var _last_heal_toast_msec := 0
var _pending_pb_upload: Dictionary = {}
var _surrender_button: Button = null
var _return_lobby_button: Button = null
var _cached_pause_ui: Node = null
var _cached_hud_ref: Node = null
var _cached_healed_lbl: CanvasItem = null
var _cached_saved_lbl: CanvasItem = null
var _cached_upper_right: CanvasItem = null
var _cached_sandbox_box: CanvasItem = null
var _reopen_lobby_on_menu := false
var mod_checksum := ""
var _challenge_tab := "daily"
var _challenge_offset := 0
var _challenge_scope := "global"
var _challenge_entries: Dictionary = {}
var _challenge_status: Dictionary = {}

var ghosts: Dictionary = {}
var ghost_ropes: Dictionary = {}
var _player_colors: Dictionary = {}
var _player_ui_colors: Dictionary = {}
var _shuffled_palette: Array[Color] = []
var _shuffled_ui_palette: Array[Color] = []
var _pill_shader: Shader = null
var _rope_shader: Shader = null
var _hook_mesh: Mesh = null
var _hook_mesh_loaded := false
var _hook_local_xform: Transform3D = Transform3D.IDENTITY
var log_lines: PackedStringArray = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var gen_script = ResourceLoader.load(MOD_DIR + "race_gen.gd", "", ResourceLoader.CACHE_MODE_IGNORE)
	world_script = ResourceLoader.load(MOD_DIR + "race_world.gd", "", ResourceLoader.CACHE_MODE_IGNORE)
	var net_script = ResourceLoader.load(MOD_DIR + "race_net.gd", "", ResourceLoader.CACHE_MODE_IGNORE)
	var ui_script = ResourceLoader.load(MOD_DIR + "race_ui.gd", "", ResourceLoader.CACHE_MODE_IGNORE)
	if gen_script == null or world_script == null or net_script == null or ui_script == null:
		_log("Ash Race failed to load. Scripts are missing from user://ash_race/")
		_show_banner("Ash Race did not load. Reinstall the mod scripts.")
		return
	gen = gen_script.new()
	net = net_script.new()
	net.name = "Net"
	add_child(net)
	ui = ui_script.new()
	ui.name = "Ui"
	add_child(ui)
	_connect_ui()
	net.lobby_updated.connect(_refresh_lobby_ui)
	net.invite_joining.connect(_on_invite_joining)
	net.race_started.connect(_on_race_started)
	net.standings_updated.connect(_refresh_results)
	net.player_finished.connect(_on_player_finished_announce)
	net.player_conceded.connect(_on_player_conceded_announce)
	net.team_checkpoint_advanced.connect(_on_team_checkpoint_advanced)
	net.team_death_recorded.connect(_on_team_death_recorded)
	net.team_peer_eliminated.connect(_on_team_peer_eliminated)
	net.team_eliminated.connect(_on_team_eliminated)
	net.net_error.connect(_on_net_error)
	net.peer_left.connect(_drop_ghost)
	net.leaderboard_loaded.connect(_on_leaderboard_loaded)
	net.leaderboard_user_pb_loaded.connect(_on_leaderboard_user_pb_loaded)
	net.leaderboard_submitted.connect(_on_leaderboard_submitted)
	mod_checksum = _compute_mod_checksum()
	net.mod_checksum = mod_checksum
	mod_ready = true
	_log("Ash Race loaded for Idols of Ash %s (build %s)" % [ProjectSettings.get_setting("application/config/version"), mod_checksum])
	call_deferred("_bind_steam_when_ready")

func _connect_ui() -> void:
	ui.host_steam.connect(_host_steam)
	ui.join_steam.connect(_join_steam)
	ui.host_direct.connect(_host_direct)
	ui.join_direct.connect(_join_direct)
	ui.practice.connect(_start_practice)
	ui.reroll.connect(_reroll)
	ui.seed_changed.connect(_on_seed_changed)
	ui.difficulty_selected.connect(_set_difficulty)
	ui.length_selected.connect(_set_length)
	ui.cycle_difficulty.connect(_cycle_difficulty)
	ui.toggle_team_mode.connect(_toggle_team_mode)
	ui.lives_changed.connect(_on_lives_changed)
	ui.toggle_role.connect(_toggle_role)
	ui.toggle_team.connect(_toggle_team)
	ui.start_race.connect(_start_lobby_race)
	ui.invite_steam_friends.connect(_invite_steam_friends)
	ui.disconnect_lobby.connect(_disconnect_lobby_in_menu)
	ui.leave_lobby.connect(_leave)
	ui.return_to_lobby.connect(_return_to_lobby)
	ui.spectate_requested.connect(_on_results_spectate)
	ui.close_results.connect(_close_results)
	ui.back_requested.connect(_close_submenu)
	ui.challenge_preset_selected.connect(_apply_challenge_preset)
	ui.challenge_tab_selected.connect(_on_challenge_tab_selected)
	ui.challenge_period_step.connect(_on_challenge_period_step)
	ui.challenge_scope_selected.connect(_on_challenge_scope_selected)
	ui.challenge_refresh.connect(_on_challenge_refresh)
	ui.challenge_quick_start.connect(_on_challenge_quick_start)
	ui.challenge_closed.connect(_close_submenu)
	ui.pb_upload_confirmed.connect(_on_pb_upload_confirmed)
	ui.pb_upload_declined.connect(_on_pb_upload_declined)

func _bind_steam_when_ready() -> void:
	for i in 90:
		if Game and Game.steam_api:
			net.bind_steam(Game.steam_api)
			_log("Steam networking ready")
			return
		await get_tree().process_frame
	_log("Steam is not active. Direct lobbies are still available.")

func _input(event: InputEvent) -> void:
	if not mod_ready:
		return
	if not race_active:
		if ui.menu_open():
			var cancel_pressed := event.is_action_pressed("ioa_escape") or event.is_action_pressed("ui_cancel")
			if not cancel_pressed and event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B:
				cancel_pressed = true
			if cancel_pressed:
				var owner := get_viewport().gui_get_focus_owner()
				if owner is LineEdit:
					owner.release_focus()
					ui.ensure_menu_focus()
				else:
					_close_submenu()
				get_viewport().set_input_as_handled()
				return
			if ui.challenge_menu_open() and event is InputEventJoypadButton and event.pressed:
				var tabs := ["daily", "weekly", "monthly"]
				var idx := tabs.find(_challenge_tab)
				if idx < 0:
					idx = 0
				if event.button_index == JOY_BUTTON_LEFT_SHOULDER:
					_on_challenge_tab_selected(tabs[(idx + tabs.size() - 1) % tabs.size()])
					ui.focus_challenge_default()
					get_viewport().set_input_as_handled()
					return
				elif event.button_index == JOY_BUTTON_RIGHT_SHOULDER:
					_on_challenge_tab_selected(tabs[(idx + 1) % tabs.size()])
					ui.focus_challenge_default()
					get_viewport().set_input_as_handled()
					return
			if get_viewport().gui_get_focus_owner() == null and (
				event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down")
				or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")
				or event.is_action_pressed("ui_accept")
			):
				ui.ensure_menu_focus()
				get_viewport().set_input_as_handled()
				return
		return
	if ui.pb_prompt_open():
		var cancel_pb := event.is_action_pressed("ioa_escape") or event.is_action_pressed("ui_cancel")
		if not cancel_pb and event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B:
			cancel_pb = true
		if cancel_pb:
			_on_pb_upload_declined()
			get_viewport().set_input_as_handled()
			return
		if get_viewport().gui_get_focus_owner() == null and (
			event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down")
			or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")
		):
			if ui.pb_upload_button:
				ui.pb_upload_button.grab_focus()
			get_viewport().set_input_as_handled()
			return
		return
	if showing_results:
		if get_viewport().gui_get_focus_owner() == null and (
			event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down")
			or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")
		):
			ui.focus_results_default()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_B or event.physical_keycode == KEY_B):
		if not get_tree().paused and not ui.menu_open() and not showing_results and not _is_pause_menu_open():
			show_race_hud = not show_race_hud
			ui.set_hud_visible(show_race_hud)
			if countdown <= 0.0:
				ui.show_toast("Debug Mode: %s" % ("ON" if show_race_hud else "OFF"), Color(0.92, 0.88, 0.78, 1.0))
			return
	if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_N or event.physical_keycode == KEY_N):
		if not get_tree().paused and not ui.menu_open() and not showing_results and not _is_pause_menu_open():
			show_player_names = not show_player_names
			_apply_ghost_name_visibility()
			ui.show_toast("Player names: %s" % ("ON" if show_player_names else "OFF"), Color(0.92, 0.88, 0.78, 1.0))
			return
	if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_M or event.physical_keycode == KEY_M):
		if not get_tree().paused and not ui.menu_open() and not showing_results and not _is_pause_menu_open():
			show_progress_graph = not show_progress_graph
			progress_graph_accum = 99.0
			_update_progress_graph(0.0, get_tree().current_scene)
			ui.show_toast("Progress graph: %s" % ("ON" if show_progress_graph else "OFF"), Color(0.92, 0.88, 0.78, 1.0))
			return
	if not spectating:
		return
	if event.is_action_pressed("ioa_escape") and not ui.menu_open() and not ui.pb_prompt_open() and not showing_results and not _is_pause_menu_open():
		_open_spectator_pause_menu()
		get_viewport().set_input_as_handled()
		return
	if get_tree().paused or ui.menu_open() or ui.pb_prompt_open() or _is_pause_menu_open():
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens := 0.0024
		spectate_yaw -= event.relative.x * sens
		spectate_pitch = clampf(spectate_pitch - event.relative.y * sens, -1.52, 1.52)

func _process(delta: float) -> void:
	if not mod_ready:
		return
	net.pump()
	_ensure_menu_button()
	_watch_race_scene()
	if ui.menu_open() and not race_active:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if ui.pb_prompt_open():
		if not get_tree().paused:
			get_tree().paused = true
		if Game:
			Game.in_main_menu = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if showing_results:
		_release_menu_input()
	if not race_active:
		return
	_ensure_pause_surrender_button()
	_update_race(delta)

func _ensure_menu_button() -> void:
	var scene := get_tree().current_scene
	if scene == null or scene.name == "AshRaceWorld":
		return
	var menu_ui := scene.find_child("MainMenuUI", true, false)
	if menu_ui == null:
		return
	if race_active:
		_end_race_session()
	var list := menu_ui.find_child("MainList", true, false)
	var sandbox := list.get_node_or_null("Sandbox") if list != null else menu_ui.find_child("Sandbox", true, false)
	var settings := list.get_node_or_null("Settings") if list != null else menu_ui.find_child("Settings", true, false)
	var existing := menu_ui.find_child("AshRaceButton", true, false)
	if existing is Button and is_instance_valid(existing):
		menu_button = existing
	else:
		menu_button = Button.new()
		menu_button.name = "AshRaceButton"
		menu_button.text = "ASH RACE"
		menu_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
		menu_button.focus_mode = Control.FOCUS_ALL
		menu_button.mouse_filter = Control.MOUSE_FILTER_STOP
		var ref_btn := sandbox if sandbox is Button else menu_ui.find_child("Begin", true, false)
		if ref_btn is Button:
			menu_button.theme = ref_btn.theme
			menu_button.alignment = ref_btn.alignment
			var font_size: int = ref_btn.get_theme_font_size("font_size")
			if font_size > 0:
				menu_button.add_theme_font_size_override("font_size", font_size)
		menu_button.pressed.connect(_open_lobby_menu)
		if list != null:
			list.add_child(menu_button)
		else:
			menu_ui.add_child(menu_button)
		_log("Added Ash Race to the main menu")

	# Keep AshRaceButton slotted natively inside MainList right between Sandbox and Settings.
	if list != null:
		if menu_button.get_parent() != list:
			menu_button.reparent(list, false)
		var target_idx := -1
		if sandbox != null and sandbox.get_parent() == list:
			target_idx = sandbox.get_index() + 1
		elif settings != null and settings.get_parent() == list:
			target_idx = settings.get_index()
		if target_idx >= 0 and menu_button.get_index() != target_idx:
			list.move_child(menu_button, mini(target_idx, list.get_child_count() - 1))
		if list is Control:
			if not list.has_meta("_ash_race_orig_offset_top"):
				list.set_meta("_ash_race_orig_offset_top", list.offset_top)
				list.set_meta("_ash_race_orig_offset_bottom", list.offset_bottom)
			var orig_top: float = float(list.get_meta("_ash_race_orig_offset_top"))
			var orig_bot: float = float(list.get_meta("_ash_race_orig_offset_bottom"))
			list.offset_top = orig_top + 26.0
			list.offset_bottom = orig_bot + 26.0
			if list is VBoxContainer:
				list.add_theme_constant_override("separation", 2)
		if sandbox is Control and settings is Control:
			sandbox.focus_neighbor_bottom = sandbox.get_path_to(menu_button)
			menu_button.focus_neighbor_top = menu_button.get_path_to(sandbox)
			menu_button.focus_neighbor_bottom = menu_button.get_path_to(settings)
			settings.focus_neighbor_top = settings.get_path_to(menu_button)
	else:
		var view := menu_ui.get_viewport().get_visible_rect().size
		menu_button.set_anchors_preset(Control.PRESET_TOP_LEFT)
		menu_button.position = Vector2(view.x * 0.5 - 78.0, view.y * 0.5 + 80.0)

	# Top-right main menu button for Climb of the Day / Week / Month & Steam Leaderboards.
	var existing_ch := menu_ui.find_child("ClimbChallengeButton", true, false)
	if existing_ch is Button and is_instance_valid(existing_ch):
		challenge_menu_button = existing_ch
	else:
		challenge_menu_button = Button.new()
		challenge_menu_button.name = "ClimbChallengeButton"
		challenge_menu_button.text = "CLIMB LEADERBOARDS"
		challenge_menu_button.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		challenge_menu_button.focus_mode = Control.FOCUS_ALL
		challenge_menu_button.mouse_filter = Control.MOUSE_FILTER_STOP
		var ref_btn2 := sandbox if sandbox is Button else menu_ui.find_child("Begin", true, false)
		if ref_btn2 is Button:
			challenge_menu_button.theme = ref_btn2.theme
		challenge_menu_button.add_theme_font_size_override("font_size", 12)
		challenge_menu_button.add_theme_color_override("font_focus_color", Color(0.95, 0.0, 0.0, 1.0))
		challenge_menu_button.add_theme_color_override("font_hover_color", Color(0.95, 0.0, 0.0, 1.0))
		challenge_menu_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		challenge_menu_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		challenge_menu_button.offset_left = -196
		challenge_menu_button.offset_top = 10
		challenge_menu_button.offset_right = -12
		challenge_menu_button.offset_bottom = 34
		challenge_menu_button.pressed.connect(_open_challenge_menu)
		menu_ui.add_child(challenge_menu_button)

	# Wire controller navigation between MainList and the top-right Climb Leaderboards button.
	if list != null and challenge_menu_button != null and is_instance_valid(challenge_menu_button):
		for child in list.get_children():
			if child is Control and child.focus_mode != Control.FOCUS_NONE:
				child.focus_neighbor_right = child.get_path_to(challenge_menu_button)
		if menu_button != null and is_instance_valid(menu_button):
			challenge_menu_button.focus_neighbor_left = challenge_menu_button.get_path_to(menu_button)
			challenge_menu_button.focus_neighbor_bottom = challenge_menu_button.get_path_to(menu_button)

	if _reopen_lobby_on_menu and not ui.menu_open():
		_reopen_lobby_on_menu = false
		_open_lobby_menu(menu_ui)
		return
	menu_button.visible = not ui.menu_open()
	if challenge_menu_button and is_instance_valid(challenge_menu_button):
		challenge_menu_button.visible = not ui.menu_open()

	# Append the Ash Race build checksum to the main menu's Version label and sharpen legibility.
	var ver_lbl := menu_ui.find_child("Version", true, false)
	if ver_lbl is Label and mod_checksum != "":
		if not ver_lbl.has_meta("_ash_race_orig_text"):
			ver_lbl.set_meta("_ash_race_orig_text", ver_lbl.text)
		var orig_ver := String(ver_lbl.get_meta("_ash_race_orig_text"))
		var desired_ver := "%s  •  Ash Race %s" % [orig_ver, mod_checksum]
		if ver_lbl.text != desired_ver:
			ver_lbl.text = desired_ver
			ver_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			ver_lbl.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			var ver_font = load("res://Fonts/Beholden/Beholden-Bold.ttf")
			if ver_font:
				ver_lbl.add_theme_font_override("font", ver_font)
			ver_lbl.add_theme_font_size_override("font_size", 12)
			ver_lbl.add_theme_color_override("font_color", Color(0.94, 0.90, 0.84, 1.0))
			ver_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.98))
			ver_lbl.add_theme_constant_override("outline_size", 2)
			ver_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
			ver_lbl.add_theme_constant_override("shadow_offset_x", 1)
			ver_lbl.add_theme_constant_override("shadow_offset_y", 1)

func _show_banner(message: String) -> void:
	if load_banner and is_instance_valid(load_banner):
		load_banner.queue_free()
	load_banner = CanvasLayer.new()
	load_banner.layer = 30
	load_banner.process_mode = Node.PROCESS_MODE_ALWAYS
	var label := Label.new()
	label.text = message
	label.position = Vector2(8, 8)
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(0.95, 0.86, 0.7))
	load_banner.add_child(label)
	add_child(load_banner)
	get_tree().create_timer(7.0).timeout.connect(func():
		if load_banner and is_instance_valid(load_banner):
			load_banner.queue_free()
	)

func _open_lobby_menu(host: Node = null) -> void:
	if host == null:
		host = get_tree().current_scene.find_child("MainMenuUI", true, false)
	if host == null:
		host = get_tree().current_scene
	_show_submenu(host)
	ui.set_difficulty(race_difficulty)
	var can_edit: bool = (not net.connected) or bool(net.is_host)
	if can_edit:
		ui.set_seed_display(str(custom_seed_value) if has_custom_seed else "", true)
	else:
		ui.set_seed_display(str(net.seed_value), false)
	ui.show_menu("Ash Race", "Opening the lobby.")
	_refresh_lobby_ui()
	ui.call_deferred("focus_lobby_default")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _show_submenu(host: Node) -> void:
	_restore_menu_nodes()
	menu_host = host
	ui.attach_menu(ui.hud_root)
	ui.visible = true
	if host.name == "MainMenuUI" or host.find_child("MainList", true, false):
		var default_tab := host.find_child("DefaultTab", true, false)
		if default_tab is CanvasItem:
			default_tab.visible = false
			hidden_menu_nodes.append(default_tab)
		else:
			var list := host.find_child("MainList", true, false)
			if list is CanvasItem:
				list.visible = false
				hidden_menu_nodes.append(list)
		var ver := host.find_child("Version", true, false)
		if ver is CanvasItem:
			ver.visible = false
			hidden_menu_nodes.append(ver)
	elif host.find_child("VBoxContainer", true, false):
		var box := host.find_child("VBoxContainer", true, false)
		if box is CanvasItem:
			box.visible = false
			hidden_menu_nodes.append(box)
	ui.menu_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.menu_panel.offset_left = 0
	ui.menu_panel.offset_top = 0
	ui.menu_panel.offset_right = 0
	ui.menu_panel.offset_bottom = 0

func _close_submenu() -> void:
	ui.hide_all()
	_restore_menu_nodes()
	_ensure_menu_button()
	if menu_button and is_instance_valid(menu_button) and menu_button.visible:
		menu_button.grab_focus()

func _restore_menu_nodes() -> void:
	for node in hidden_menu_nodes:
		if is_instance_valid(node):
			node.visible = true
	hidden_menu_nodes.clear()

func _release_menu_input() -> void:
	if not get_tree().paused and Game and Game.has_method("request_pause_next_frame"):
		Game.request_pause_next_frame()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if ui.menu_panel.get_parent() != ui.hud_root:
		ui.attach_menu(ui.hud_root)
	ui.menu_panel.set_anchors_preset(Control.PRESET_CENTER)
	ui.menu_panel.offset_left = -210
	ui.menu_panel.offset_top = -135
	ui.menu_panel.offset_right = 210
	ui.menu_panel.offset_bottom = 135

func _is_team_rush() -> bool:
	return race_mode == 2

func _resolve_run_seed() -> int:
	if has_custom_seed:
		race_seed = custom_seed_value
		return race_seed
	race_seed = _new_seed()
	return race_seed

func _on_seed_changed(raw_text: String) -> void:
	if net.connected and not net.is_host:
		_refresh_lobby_ui()
		return
	var trimmed := raw_text.strip_edges()
	if trimmed != "" and trimmed.is_valid_int():
		has_custom_seed = true
		custom_seed_value = abs(int(trimmed))
		race_seed = custom_seed_value
		if net.connected and net.is_host:
			net.set_lobby_rules(race_seed, net.difficulty, net.game_mode, net.lives_limit, race_length)
	else:
		has_custom_seed = false
	_refresh_lobby_ui()

func _refresh_lobby_ui() -> void:
	if race_active or not ui.menu_open():
		return
	var active_diff: int = race_difficulty if not net.connected else int(net.difficulty)
	var active_length: int = race_length if not net.connected else int(net.length_id)
	var active_seed: int = (custom_seed_value if has_custom_seed else race_seed) if not net.connected else int(net.seed_value)
	var active_mode: int = race_mode if not net.connected else int(net.game_mode)
	var active_teams: bool = active_mode != 0
	var active_lives: int = race_lives if not net.connected else int(net.lives_limit)
	var can_edit: bool = (not net.connected) or bool(net.is_host)
	var can_invite_steam: bool = bool(net.steam_available) and int(net.lobby_id) != 0
	var is_in_lobby: bool = bool(net.connected) or int(net.lobby_id) != 0
	var active_ch := _match_active_challenge(active_seed, active_diff, active_length)
	var active_ch_kind := String(active_ch.get("kind", "")) if (has_custom_seed or is_in_lobby) else ""
	ui.update_lobby_controls(active_mode, active_diff, local_role, local_team, active_lives, can_edit, can_invite_steam, is_in_lobby, has_custom_seed, active_seed, active_length, active_ch_kind)
	var lines: PackedStringArray = []
	if net.lobby_code != "":
		lines.append("Lobby Code: %s" % net.lobby_code)
	if is_in_lobby:
		lines.append("Seed: %d" % active_seed)
	if net.players.is_empty():
		lines.append("No lobby active.")
		lines.append("Click START for solo, or host/join above.")
		lines.append("Steam uses 5-letter codes. Direct uses IP:24567.")
	else:
		var climbers_list: PackedStringArray = []
		var spectators_list: PackedStringArray = []
		for peer_id in net.players.keys():
			var pid := int(peer_id)
			var meta: Dictionary = net.get_peer_meta(pid)
			var pname := String(meta.get("name", net.players[peer_id]))
			var prole := String(meta.get("role", "climber"))
			var pteam := int(meta.get("team", 0))
			if prole == "spectator":
				spectators_list.append("  %s" % pname)
			elif active_teams:
				climbers_list.append("  %s [%s]" % [pname, TEAM_NAMES[pteam % 2]])
			else:
				climbers_list.append("  %s" % pname)
		if not climbers_list.is_empty():
			lines.append("Climbers:")
			for cl in climbers_list:
				lines.append(cl)
		if not spectators_list.is_empty():
			lines.append("Spectators:")
			for sp in spectators_list:
				lines.append(sp)
	ui.show_menu(net.status, "\n".join(lines))

func _host_steam(difficulty: int) -> void:
	race_difficulty = difficulty
	var run_seed := _resolve_run_seed()
	net.set_local_profile(local_role, local_team)
	net.host_steam_lobby(_new_code(), run_seed, race_difficulty, race_mode, race_lives, race_length)

func _join_steam(code: String) -> void:
	if code.length() != 5:
		_on_net_error("Enter the 5-letter lobby code.")
		return
	net.set_local_profile(local_role, local_team)
	net.join_steam_lobby(code)

func _host_direct() -> void:
	var run_seed := _resolve_run_seed()
	net.seed_value = run_seed
	net.difficulty = race_difficulty
	net.length_id = race_length
	net.game_mode = race_mode
	net.lives_limit = race_lives
	net.set_local_profile(local_role, local_team)
	net.host_direct()
	_refresh_lobby_ui()

func _join_direct(address: String) -> void:
	if address == "":
		_on_net_error("Enter the host IP address.")
		return
	net.set_local_profile(local_role, local_team)
	net.join_direct(address)

func _set_difficulty(difficulty: int) -> void:
	if net.connected and not net.is_host:
		_on_net_error("Only the host can change the difficulty.")
		return
	race_difficulty = clampi(difficulty, 0, 2)
	ui.set_difficulty(race_difficulty)
	if net.connected:
		net.set_lobby_rules(net.seed_value, race_difficulty, net.game_mode, net.lives_limit, race_length)
	_refresh_lobby_ui()

func _set_length(length_id: int) -> void:
	if net.connected and not net.is_host:
		_on_net_error("Only the host can change the cave length.")
		_refresh_lobby_ui()
		return
	race_length = length_id if length_id == 0 or length_id == 2 else 1
	ui.set_length(race_length)
	if net.connected:
		net.set_lobby_rules(net.seed_value, net.difficulty, net.game_mode, net.lives_limit, race_length)
	_refresh_lobby_ui()

func _cycle_difficulty() -> void:
	_set_difficulty((race_difficulty + 1) % 3)

func _toggle_team_mode() -> void:
	if net.connected and not net.is_host:
		_on_net_error("Only the host can change the game mode.")
		return
	race_mode = (race_mode + 1) % 3
	race_team_mode = race_mode != 0
	if net.connected:
		net.set_lobby_rules(net.seed_value, net.difficulty, race_mode, net.lives_limit, race_length)
	_refresh_lobby_ui()

func _on_lives_changed(lives: int) -> void:
	var clamped := clampi(lives, 0, 99)
	if net.connected and not net.is_host:
		_refresh_lobby_ui()
		return
	race_lives = clamped
	if net.connected:
		net.set_lobby_rules(net.seed_value, net.difficulty, net.game_mode, race_lives, race_length)
	_refresh_lobby_ui()

func _toggle_role() -> void:
	local_role = "spectator" if local_role == "climber" else "climber"
	net.set_local_profile(local_role, local_team)
	_refresh_lobby_ui()

func _toggle_team() -> void:
	local_team = 1 - local_team
	net.set_local_profile(local_role, local_team)
	_refresh_lobby_ui()

func _reroll() -> void:
	if net.connected and not net.is_host:
		_on_net_error("Only the host can reroll the seed.")
		return
	race_seed = _new_seed()
	has_custom_seed = true
	custom_seed_value = race_seed
	ui.set_seed_display(str(race_seed), true)
	if net.connected:
		net.set_lobby_rules(race_seed, net.difficulty, net.game_mode, net.lives_limit, race_length)
	_refresh_lobby_ui()

func _start_practice(difficulty: int) -> void:
	practice_run = true
	race_difficulty = difficulty
	var run_seed := _resolve_run_seed()
	_begin_local_race(run_seed, race_difficulty, race_mode, race_lives, race_length)

func _start_lobby_race() -> void:
	if not net.connected:
		_on_net_error("Host or join a lobby first.")
		return
	if not net.is_host:
		_on_net_error("Only the host can start the race.")
		return
	practice_run = false
	net.start_race()

func _on_race_started(seed_value: int, difficulty: int, game_mode: int, lives_limit: int = 0, length_id: int = -1) -> void:
	practice_run = false
	_begin_local_race(seed_value, difficulty, game_mode, lives_limit, length_id)

func _begin_local_race(seed_value: int, difficulty: int, game_mode: int = 0, lives_limit: int = 0, length_id: int = -1) -> void:
	get_tree().paused = false
	leaving = false
	_reopen_lobby_on_menu = false
	respawning = false
	race_seed = seed_value
	has_custom_seed = true
	custom_seed_value = seed_value
	race_difficulty = difficulty
	race_length = length_id if length_id == 0 or length_id == 2 else (race_length if length_id < 0 else 1)
	race_mode = clampi(game_mode, 0, 2)
	race_team_mode = race_mode != 0
	race_lives = clampi(lives_limit, 0, 99)
	if practice_run or not net.connected:
		net.difficulty = race_difficulty
		net.length_id = race_length
		net.game_mode = race_mode
		net.lives_limit = race_lives
		net.standings.clear()
		net.conceded.clear()
		net.forfeited.clear()
		net.team_checkpoints.clear()
		net.team_deaths = {0: 0, 1: 0}
		net.team_conceded.clear()
		net.team_finished.clear()
		net.set_host_race_time(0.0)
		net.players[1] = net.local_name()
		net.player_meta[1] = {"name": net.local_name(), "role": local_role, "team": local_team}
	race_active = true
	race_scene_seen = false
	local_finished = false
	local_finish_time = 0.0
	local_forfeited = false
	local_forfeit_depth = 0.0
	local_conceded = false
	local_concede_time = 0.0
	local_concede_checkpoint = 0.0
	local_checkpoint_depth = 0.0
	spectating = false
	showing_results = false
	_pending_pb_upload.clear()
	_has_spectate_origin = false
	_spectate_origin_pos = Vector3.ZERO
	_spectate_origin_yaw = 0.0
	deaths = 0
	race_time = 0.0
	countdown = 3.0
	_last_heal_msg_seen = false
	_last_heal_toast_msec = 0
	_pending_pb_upload.clear()
	_clear_ghosts()
	_reset_player_colors(seed_value)
	_clear_spectate_camera()
	_cached_pause_ui = null
	_cached_hud_ref = null
	_cached_healed_lbl = null
	_cached_saved_lbl = null
	_cached_upper_right = null
	_cached_sandbox_box = null
	_apply_balance(difficulty)
	var layout: Dictionary = gen.generate(seed_value, difficulty, race_length)
	var world: Node3D = world_script.new()
	world.allow_upward_checkpoints = not _is_team_rush()
	world.build(layout)
	world.finished.connect(_on_local_finish)
	world.fell_out.connect(_respawn)
	world.checkpoint_reached.connect(_on_checkpoint)
	world.pickup_collected.connect(_on_ember_pickup_collected)
	get_tree().change_scene_to_node(world)
	ui.hide_all()
	_restore_menu_nodes()
	Game.request_hide_mouse_next_frame()
	_log("Race start seed %d climb %s length %dm mode=%s role=%s" % [seed_value, gen.difficulty_name(difficulty), int(gen.length_depth(race_length)), MODE_NAMES[race_mode], local_role])

func _enter_initial_spectator() -> void:
	if not race_active or local_role != "spectator":
		return
	var world := get_tree().current_scene
	var start_pos := Vector3(0.0, 26.0, 0.0)
	if world and world.get("layout") is Dictionary:
		var sp: Vector3 = world.layout.get("spawn", Vector3.ZERO)
		start_pos = sp + Vector3(0.0, 10.0, 0.0)
	var yaw := atan2(-start_pos.x, -start_pos.z)
	_enter_spectate_mode(start_pos, yaw)

func _apply_balance(difficulty: int) -> void:
	var source = Game.normal_balance_settings
	var sandbox_diff := SandboxData.EDifficultyLevel.Normal
	var game_diff := 0
	if difficulty == 2:
		source = Game.nightmare_balance_settings
		sandbox_diff = SandboxData.EDifficultyLevel.Nightmare
		game_diff = 1
	elif difficulty == 0:
		source = Game.unleashed_balance_settings
		sandbox_diff = SandboxData.EDifficultyLevel.Unleashed
		game_diff = 2
	var balance = source.duplicate()
	balance.disable_centipedes = false
	balance.additional_centipedes = 0
	Game.difficulty = game_diff
	Game.active_balance_settings = balance
	Game.active_sandbox_map_data = SandboxMapData.new().setup("ASH RACE", "res://scenes/FogLands.tscn", sandbox_diff)
	Game.in_sandbox_mode = true
	Game.in_foglands_scene = false
	Game.in_main_menu = false
	Game.active_run = true
	Game.active_run_time = 0.0
	Game.on_new_loaded_level()

func _update_race(delta: float) -> void:
	var world = get_tree().current_scene
	if world == null or world.name != "AshRaceWorld":
		return
	var climber = Game.climber
	if climber != null and is_instance_valid(climber):
		climber.prevent_player_death = true
		_intercept_heal_toast(climber)
		if local_role == "spectator" and not spectating:
			_enter_initial_spectator()

	if countdown > 0.0:
		countdown -= delta
		if world.has_method("update_opening_lighting"):
			world.update_opening_lighting(0.0)
		if not spectating and climber != null and is_instance_valid(climber):
			climber.global_position = world.layout["spawn"]
			climber.velocity = Vector3.ZERO
		if spectating:
			_update_spectator_camera(delta)
		_sync_and_draw_ghosts(delta, climber)
		_update_scorecard(delta)
		_update_progress_graph(delta, world)
		_update_race_hud("Hold  %0.1f" % max(countdown, 0.0))
		if countdown <= 0.0:
			if world.has_method("arm_finish"):
				world.arm_finish()
			if not show_race_hud:
				ui.show_toast("GO!", Color(1.0, 0.88, 0.42, 1.0))
		elif not show_race_hud:
			ui.toast_label.text = "HOLD  %0.1f" % max(countdown, 0.0)
			ui.toast_label.add_theme_color_override("font_color", Color(1.0, 0.90, 0.62, 1.0))
			ui.toast_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
			ui.toast_label.visible = true
		return

	if not get_tree().paused or (not practice_run and net.connected):
		race_time += delta
	if practice_run or not net.connected or net.is_host:
		net.set_host_race_time(race_time)
	if world.has_method("update_opening_lighting"):
		world.update_opening_lighting(race_time)

	# Spectate mode loop (pre-race spectator, surrendered climber, or post-finish spectator).
	if spectating:
		_update_spectator_camera(delta)
		_sync_and_draw_ghosts(delta, climber)
		_update_scorecard(delta)
		_update_progress_graph(delta, world)
		_update_race_hud("SPECTATING")
		return

	if climber == null or not is_instance_valid(climber):
		return

	# Check finish BEFORE checking lethal damage so clipping the finish zone wins immediately even if the player dies on landing!
	if not local_finished and not local_conceded and local_role == "climber" and not local_forfeited and world.has_method("check_finish") and world.check_finish(climber.global_position):
		_on_local_finish()
	if showing_results:
		_silence_climber_audio()
		_sync_and_draw_ghosts(delta, climber)
		_refresh_results()
		_release_menu_input()
		return

	if respawning:
		return
	if climber.health <= 0.0 or climber.lethalDamageHandled:
		if world.has_method("update_checkpoints"):
			world.update_checkpoints(0.0, climber)
		_respawn()
		return

	if world.has_method("update_checkpoints"):
		world.update_checkpoints(delta, climber)

	_sync_and_draw_ghosts(delta, climber)
	_update_scorecard(delta)
	_update_progress_graph(delta, world)
	_update_race_hud("")

func _intercept_heal_toast(climber: Node) -> void:
	var hud_node: Node = climber.get("hud") if climber.get("hud") != null else climber.get_node_or_null("Hud")
	if hud_node == null or not is_instance_valid(hud_node):
		return
	if hud_node != _cached_hud_ref:
		_cached_hud_ref = hud_node
		var found_healed: Node = hud_node.get_node_or_null("HealedMessage")
		if found_healed == null:
			found_healed = hud_node.find_child("HealedMessage", true, false)
		_cached_healed_lbl = found_healed as CanvasItem
		_cached_saved_lbl = hud_node.get_node_or_null("GameSavedMessage") as CanvasItem
		_cached_upper_right = hud_node.get_node_or_null("UpperRightInfoSection") as CanvasItem
		var found_sb: Node = hud_node.get_node_or_null("VBoxContainer")
		if found_sb is CanvasItem and found_sb.get_node_or_null("SandboxSettings") != null:
			_cached_sandbox_box = found_sb
		else:
			_cached_sandbox_box = null
	if _cached_healed_lbl != null and is_instance_valid(_cached_healed_lbl):
		var is_showing: bool = _cached_healed_lbl.visible and _cached_healed_lbl.modulate.a > 0.02
		if is_showing:
			_cached_healed_lbl.visible = false
			_cached_healed_lbl.modulate.a = 0.0
			if not _last_heal_msg_seen:
				_show_ember_heal_toast()
				_last_heal_msg_seen = true
		else:
			_last_heal_msg_seen = false
	if _cached_saved_lbl != null and is_instance_valid(_cached_saved_lbl) and _cached_saved_lbl.visible:
		_cached_saved_lbl.visible = false
		_cached_saved_lbl.modulate.a = 0.0
	# Hide native campaign/sandbox corner labels so Ash Race's top-right and bottom-left HUD never overlap them.
	if _cached_upper_right != null and is_instance_valid(_cached_upper_right) and _cached_upper_right.visible:
		_cached_upper_right.visible = false
	if _cached_sandbox_box != null and is_instance_valid(_cached_sandbox_box) and _cached_sandbox_box.visible:
		_cached_sandbox_box.visible = false

func _compute_live_rankings() -> Dictionary:
	var my_id := 1 if (practice_run or not net.connected) else multiplayer.get_unique_id()
	var finished_map: Dictionary = {}
	var finish_order_map: Dictionary = {}
	for i in net.standings.size():
		var row: Dictionary = net.standings[i]
		var fid := int(row["id"])
		finished_map[fid] = row
		finish_order_map[fid] = i
	if local_finished and finished_map.has(my_id):
		local_finish_time = float(finished_map[my_id]["time"])

	var seen_ids: Dictionary = {}
	if not practice_run and net.connected:
		for pid in net.players.keys():
			seen_ids[int(pid)] = true
		for pid in net.player_meta.keys():
			seen_ids[int(pid)] = true
		for pid in net.remote_states.keys():
			seen_ids[int(pid)] = true
		for pid in net.conceded.keys():
			seen_ids[int(pid)] = true
	seen_ids[my_id] = true

	var racers: Array = []
	var spectator_count := 0

	for raw_pid in seen_ids.keys():
		var pid := int(raw_pid)
		var is_local := (pid == my_id)
		var pname: String
		var prole: String
		var pteam: int
		var depth := 0.0
		var cp_depth := 0.0
		var is_fin := finished_map.has(pid)
		var fin_time := float(finished_map[pid]["time"]) if is_fin else 0.0
		var is_forfeit: bool = bool(net.forfeited.has(pid)) or (is_local and local_forfeited)
		var has_concede_rec: bool = bool(net.conceded.has(pid))
		var is_conceded: bool = has_concede_rec or (is_local and local_conceded)
		var concede_time := 0.0
		if has_concede_rec:
			var crec: Dictionary = net.conceded[pid]
			cp_depth = maxf(0.0, float(crec.get("checkpoint_depth", 0.0)))
			concede_time = maxf(0.0, float(crec.get("time", 0.0)))
		var is_spec_now := false

		if is_local:
			pname = net.local_name()
			prole = local_role
			pteam = local_team
			cp_depth = local_concede_checkpoint if local_conceded else local_checkpoint_depth
			if _is_team_rush() and net.team_checkpoints.has(pteam):
				cp_depth = maxf(cp_depth, float(net.team_checkpoints[pteam].get("depth", 0.0)))
			if local_finished:
				is_fin = true
				fin_time = float(finished_map[pid]["time"]) if finished_map.has(pid) else local_finish_time
			if local_conceded:
				is_conceded = true
				concede_time = local_concede_time
				depth = cp_depth
			elif is_forfeit:
				depth = local_forfeit_depth
			elif Game.climber and is_instance_valid(Game.climber) and not spectating:
				depth = maxf(0.0, -Game.climber.global_position.y)
			is_spec_now = spectating
		else:
			var meta: Dictionary = net.get_peer_meta(pid)
			var st: Dictionary = net.remote_states.get(pid, {})
			pname = String(meta.get("name", st.get("name", "Climber")))
			prole = String(meta.get("role", st.get("role", "climber")))
			pteam = int(meta.get("team", st.get("team", 0)))
			depth = maxf(0.0, float(st.get("depth", 0.0)))
			if not has_concede_rec:
				cp_depth = maxf(0.0, float(st.get("checkpoint_depth", 0.0)))
			if _is_team_rush() and net.team_checkpoints.has(pteam % 2):
				cp_depth = maxf(cp_depth, float(net.team_checkpoints[pteam % 2].get("depth", 0.0)))
			if bool(st.get("finished", false)) and not is_fin:
				is_fin = true
				fin_time = float(st.get("time", 0.0))
			if bool(st.get("conceded", false)) and not is_conceded:
				is_conceded = true
				concede_time = maxf(0.0, float(st.get("concede_time", 0.0)))
			if bool(st.get("forfeited", false)):
				is_forfeit = true
			if net.forfeited.has(pid):
				depth = float(net.forfeited[pid])
			if is_conceded:
				depth = cp_depth
			is_spec_now = bool(st.get("spectating", false))

		if prole == "spectator":
			spectator_count += 1
			continue
		if (is_fin or is_conceded) and is_spec_now:
			spectator_count += 1

		racers.append({
			"id": pid,
			"name": pname,
			"team": pteam % 2,
			"depth": depth,
			"checkpoint_depth": cp_depth,
			"finished": is_fin,
			"finish_order": int(finish_order_map.get(pid, 999999)),
			"time": fin_time,
			"conceded": is_conceded,
			"concede_time": concede_time,
			"forfeited": is_forfeit,
			"local": is_local,
			"points": 0,
		})

	# Sort racers:
	# 1. Finished racers (official host arrival order, then time asc)
	# 2. Active climbers (ranked by live depth) & Out-of-lives conceded racers (ranked by checkpoint_depth);
	#    ties between conceded racers at the same checkpoint are broken by longest survival time (concede_time desc).
	# 3. Manually surrendered racers (forfeit depth desc).
	racers.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_fin := bool(a["finished"])
		var b_fin := bool(b["finished"])
		if a_fin != b_fin:
			return a_fin
		if a_fin and b_fin:
			var a_ord := int(a["finish_order"])
			var b_ord := int(b["finish_order"])
			if a_ord != b_ord:
				return a_ord < b_ord
			return float(a["time"]) < float(b["time"])
		var a_ff := bool(a["forfeited"])
		var b_ff := bool(b["forfeited"])
		if a_ff != b_ff:
			return not a_ff
		if a_ff and b_ff:
			if absf(float(a["depth"]) - float(b["depth"])) > 0.01:
				return float(a["depth"]) > float(b["depth"])
			return int(a["id"]) < int(b["id"])
		var a_con := bool(a["conceded"])
		var b_con := bool(b["conceded"])
		var a_rank_d := float(a["checkpoint_depth"]) if a_con else float(a["depth"])
		var b_rank_d := float(b["checkpoint_depth"]) if b_con else float(b["depth"])
		if absf(a_rank_d - b_rank_d) > 0.5:
			return a_rank_d > b_rank_d
		if a_con and b_con:
			if absf(float(a["concede_time"]) - float(b["concede_time"])) > 0.001:
				return float(a["concede_time"]) > float(b["concede_time"])
			return int(a["id"]) < int(b["id"])
		if a_con != b_con:
			return not a_con
		return int(a["id"]) < int(b["id"])
	)

	# Team scoring (mode == 1 "Teams" only):
	# Each racer earns 100 pts * (# of enemy team racers behind them).
	# First racer to reach the finish earns +50 tiebreaker pts for their team!
	var team_scores := [0, 0]
	var first_finisher_team := -1
	if race_mode == 1:
		for i in racers.size():
			var my_team := int(racers[i]["team"])
			var enemies_behind := 0
			for j in range(i + 1, racers.size()):
				if int(racers[j]["team"]) != my_team:
					enemies_behind += 1
			var pts := enemies_behind * 100
			if i == 0 and bool(racers[i]["finished"]):
				pts += 50
				first_finisher_team = my_team
			racers[i]["points"] = pts
			team_scores[my_team] += pts

	var team_rush := _compute_team_rush_standings(racers) if _is_team_rush() else {}

	return {
		"racers": racers,
		"spectator_count": spectator_count,
		"team_scores": team_scores,
		"first_finisher_team": first_finisher_team,
		"team_rush": team_rush,
	}

func _compute_team_rush_standings(racers: Array) -> Dictionary:
	var teams: Array = []
	for t in [0, 1]:
		var climber_count := 0
		var active_count := 0
		var best_depth := 0.0
		var cp_depth := float(net.team_checkpoints.get(t, {}).get("depth", 0.0))
		var fin := bool(net.team_finished.has(t))
		var fin_time := float(net.team_finished.get(t, {}).get("time", 0.0))
		var fin_place := int(net.team_finished.get(t, {}).get("place", 999999))
		var fin_name := String(net.team_finished.get(t, {}).get("name", ""))
		var elim := bool(net.team_conceded.has(t))
		var surv_time := float(net.team_conceded.get(t, {}).get("time", 0.0))
		var max_concede_time := 0.0
		var all_out := true
		for r in racers:
			if int(r["team"]) != t:
				continue
			climber_count += 1
			cp_depth = maxf(cp_depth, float(r["checkpoint_depth"]))
			if bool(r["finished"]):
				all_out = false
				if not fin or float(r["time"]) < fin_time:
					fin = true
					fin_time = float(r["time"])
					fin_name = String(r["name"])
					fin_place = mini(fin_place, int(r["finish_order"]) + 1)
			elif bool(r["conceded"]):
				max_concede_time = maxf(max_concede_time, float(r["concede_time"]))
			elif bool(r["forfeited"]):
				best_depth = maxf(best_depth, float(r["depth"]))
			else:
				all_out = false
				active_count += 1
				best_depth = maxf(best_depth, float(r["depth"]))
		if climber_count > 0 and all_out and not fin:
			elim = true
			if surv_time <= 0.0:
				surv_time = max_concede_time
		if elim and not fin:
			best_depth = cp_depth
		var used_deaths := int(net.team_deaths.get(t, 0))
		teams.append({
			"team": t,
			"name": TEAM_NAMES[t],
			"climber_count": climber_count,
			"active_count": active_count,
			"finished": fin,
			"finish_time": fin_time,
			"finish_place": fin_place,
			"finisher_name": fin_name,
			"eliminated": elim,
			"survival_time": surv_time,
			"checkpoint_depth": cp_depth,
			"best_depth": best_depth,
			"deaths": used_deaths,
			"lives_left": maxi(0, race_lives - used_deaths) if race_lives > 0 else -1,
		})

	teams.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_fin := bool(a["finished"])
		var b_fin := bool(b["finished"])
		if a_fin != b_fin:
			return a_fin
		if a_fin and b_fin:
			if int(a["finish_place"]) != int(b["finish_place"]):
				return int(a["finish_place"]) < int(b["finish_place"])
			return float(a["finish_time"]) < float(b["finish_time"])
		var a_has := int(a["climber_count"]) > 0
		var b_has := int(b["climber_count"]) > 0
		if a_has != b_has:
			return a_has
		var a_d := float(a["checkpoint_depth"]) if bool(a["eliminated"]) else float(a["best_depth"])
		var b_d := float(b["checkpoint_depth"]) if bool(b["eliminated"]) else float(b["best_depth"])
		if absf(a_d - b_d) > 0.5:
			return a_d > b_d
		if bool(a["eliminated"]) and bool(b["eliminated"]):
			if absf(float(a["survival_time"]) - float(b["survival_time"])) > 0.001:
				return float(a["survival_time"]) > float(b["survival_time"])
		if bool(a["eliminated"]) != bool(b["eliminated"]):
			return not bool(a["eliminated"])
		return int(a["team"]) < int(b["team"])
	)

	var tie_by_survival := false
	if teams.size() == 2:
		var t0: Dictionary = teams[0]
		var t1: Dictionary = teams[1]
		if not bool(t0["finished"]) and not bool(t1["finished"]) and bool(t0["eliminated"]) and bool(t1["eliminated"]):
			if absf(float(t0["checkpoint_depth"]) - float(t1["checkpoint_depth"])) <= 0.5 and absf(float(t0["survival_time"]) - float(t1["survival_time"])) > 0.001:
				tie_by_survival = true

	var by_team := {}
	for tinfo in teams:
		by_team[int(tinfo["team"])] = tinfo
	return {
		"ranked": teams,
		"by_team": by_team,
		"tie_by_survival": tie_by_survival,
	}

func _format_team_rush_brief(tinfo: Dictionary) -> String:
	var tname := String(tinfo.get("name", "Team"))
	if bool(tinfo.get("finished", false)):
		return "%s FINISHED %s" % [tname, ui.format_time(float(tinfo.get("finish_time", 0.0)))]
	if bool(tinfo.get("eliminated", false)):
		return "%s OUT @ %dm (%s)" % [tname, int(float(tinfo.get("checkpoint_depth", 0.0))), ui.format_time(float(tinfo.get("survival_time", 0.0)))]
	var lives_part := (", %d/%d lives" % [int(tinfo.get("lives_left", 0)), race_lives]) if race_lives > 0 else ""
	return "%s %dm (cp %dm%s)" % [tname, int(float(tinfo.get("best_depth", 0.0))), int(float(tinfo.get("checkpoint_depth", 0.0))), lives_part]

func _current_biome_label(depth: float) -> String:
	var world := get_tree().current_scene
	if world == null or world.name != "AshRaceWorld":
		return ""
	var world_layout = world.get("layout")
	if not (world_layout is Dictionary):
		return ""
	var finish_depth := -float(world_layout.get("finish_y", -2500.0))
	if depth >= finish_depth - 48.0:
		return "Finish Arena"
	var zones = world_layout.get("biomes", [])
	if not (zones is Array) or zones.is_empty():
		return ""
	var chosen: Dictionary = zones[0]
	for raw_z in zones:
		if not (raw_z is Dictionary):
			continue
		var sd := float(raw_z.get("start_depth", 0.0))
		var ed := float(raw_z.get("end_depth", sd + float(raw_z.get("span", 420.0))))
		if depth >= sd and depth < ed:
			chosen = raw_z
			break
		if depth >= sd:
			chosen = raw_z
	var dname := String(chosen.get("display_name", ""))
	if dname != "":
		return dname
	return gen.biome_display_name(String(chosen.get("biome", "")))

func _update_race_hud(prefix: String) -> void:
	var ranking := _compute_live_rankings()
	var racers: Array = ranking["racers"]
	var my_rank := 0
	if local_role == "climber":
		for i in racers.size():
			if bool(racers[i]["local"]):
				my_rank = i + 1
				break
	ui.show_hud(_hud_text(prefix, ranking, my_rank), show_race_hud)
	ui.set_rank_badge(local_role == "climber" and racers.size() > 1, my_rank, racers.size(), local_conceded or local_forfeited)
	var show_climber_hud := local_role == "climber" and not spectating
	if show_climber_hud:
		var cur_depth := 0.0
		if Game.climber and is_instance_valid(Game.climber):
			cur_depth = maxf(0.0, -Game.climber.global_position.y)
		var cp_depth := local_checkpoint_depth
		if _is_team_rush():
			cp_depth = maxf(cp_depth, float(net.team_checkpoints.get(local_team % 2, {}).get("depth", 0.0)))
		var used_deaths := int(net.team_deaths.get(local_team % 2, 0)) if (_is_team_rush() and race_lives > 0) else deaths
		ui.set_climber_hud(true, cur_depth, cp_depth, race_time, race_lives, used_deaths, _is_team_rush())
	else:
		ui.set_climber_hud(false)

func _hud_text(prefix: String, ranking: Dictionary = {}, my_rank: int = -1) -> String:
	var depth := 0.0
	if spectating and spectate_camera and is_instance_valid(spectate_camera):
		depth = maxf(0.0, -spectate_camera.global_position.y)
	elif Game.climber and is_instance_valid(Game.climber):
		depth = maxf(0.0, -Game.climber.global_position.y)

	if ranking.is_empty():
		ranking = _compute_live_rankings()
	var racers: Array = ranking["racers"]
	if my_rank < 0 and local_role == "climber":
		my_rank = 0
		for i in racers.size():
			if bool(racers[i]["local"]):
				my_rank = i + 1
				break
	var place_str := ("%s/%d" % [ui.ordinal(my_rank), racers.size()]) if my_rank > 0 else "-"

	var time_str: String = ui.format_time(race_time)
	var stat_str: String
	if _is_team_rush():
		var used := int(net.team_deaths.get(local_team, 0))
		stat_str = ("team lives %d/%d" % [maxi(0, race_lives - used), race_lives]) if race_lives > 0 else ("falls %d" % deaths)
	else:
		stat_str = ("lives %d/%d" % [maxi(0, race_lives - deaths), race_lives]) if race_lives > 0 else ("falls %d" % deaths)
	var biome_str := _current_biome_label(depth)
	var biome_part := ("  •  %s" % biome_str) if biome_str != "" else ""
	var line := "ASH RACE  %s  %dm  seed %d%s\n%s   depth %dm   place %s   %s" % [
		gen.difficulty_name(race_difficulty), int(gen.length_depth(race_length)), race_seed, biome_part, time_str, int(depth), place_str, stat_str
	]
	if _is_team_rush():
		var by_team: Dictionary = ranking["team_rush"].get("by_team", {})
		if by_team.has(0) and by_team.has(1):
			line += "\nTeam Rush: %s  -  %s" % [_format_team_rush_brief(by_team[0]), _format_team_rush_brief(by_team[1])]
	elif race_mode == 1:
		var ts: Array = ranking["team_scores"]
		line += "\nTeams: Ember %d  -  Ash %d" % [int(ts[0]), int(ts[1])]
	if prefix != "":
		line += "\n" + prefix
	if local_finished:
		line += "\nFinished in %s" % ui.format_time(local_finish_time)
	elif local_conceded:
		line += "\nOut of lives at %dm checkpoint (%s)" % [int(local_concede_checkpoint), ui.format_time(local_concede_time)]
	return line

func _update_scorecard(delta: float) -> void:
	if ui.menu_open():
		ui.set_scorecard(false)
		return
	var tab_held := Input.is_key_pressed(KEY_TAB)
	if not tab_held:
		ui.set_scorecard(false)
		return
	scorecard_accum += delta
	if scorecard_accum < 0.08 and ui.scorecard_panel.visible:
		return
	scorecard_accum = 0.0

	var ranking := _compute_live_rankings()
	var racers: Array = ranking["racers"]
	var spec_count := int(ranking["spectator_count"])
	var lives_tag := ("  •  %d %s" % [race_lives, "Team Lives" if _is_team_rush() else "Lives"]) if race_lives > 0 else ""
	var title := "ASH RACE  •  %s  •  %dm%s  • " % [gen.difficulty_name(race_difficulty), int(gen.length_depth(race_length)), lives_tag]
	var team_banner := ""
	if _is_team_rush():
		var by_team: Dictionary = ranking["team_rush"].get("by_team", {})
		if by_team.has(0) and by_team.has(1):
			team_banner = "%s   |   %s" % [_format_team_rush_brief(by_team[0]), _format_team_rush_brief(by_team[1])]
	elif race_mode == 1:
		var ts: Array = ranking["team_scores"]
		team_banner = "Team Ember: %d pts   |   Team Ash: %d pts" % [int(ts[0]), int(ts[1])]

	var rows: Array = []
	for i in racers.size():
		var r: Dictionary = racers[i]
		var is_loc := bool(r["local"])
		var rteam := int(r["team"])
		var prefix := "> " if is_loc else "  "
		var team_tag := (" [%s]" % TEAM_NAMES[rteam]) if race_team_mode else ""
		var left := "%s%d. %s%s" % [prefix, i + 1, String(r["name"]), team_tag]
		var right := ""
		if bool(r["finished"]):
			right = "FINISHED %s" % ui.format_time(float(r["time"]))
		elif bool(r["conceded"]):
			right = "OUT (%s)" % ui.format_time(float(r["concede_time"]))
		elif bool(r["forfeited"]):
			right = "FORFEIT (%dm)" % int(float(r["depth"]))
		else:
			right = "%dm" % int(float(r["depth"]))
		var cp_d := int(float(r["checkpoint_depth"]))
		var cp_text := "%dm" % cp_d
		var col: Color = Color(1.0, 0.94, 0.62) if is_loc else (TEAM_COLORS[rteam] if race_team_mode else Color(0.90, 0.85, 0.78))
		var cp_col := Color(0.60, 0.56, 0.54) if bool(r["forfeited"]) else (Color(1.0, 0.72, 0.66) if bool(r["conceded"]) else Color(0.74, 0.90, 0.92))
		if bool(r["forfeited"]):
			col = Color(0.60, 0.56, 0.54)
		elif bool(r["conceded"]) and not is_loc:
			col = Color(0.95, 0.56, 0.52)
		elif bool(r["finished"]) and not is_loc:
			col = Color(0.75, 0.98, 0.78)
		rows.append({
			"left": left,
			"checkpoint": cp_text,
			"checkpoint_color": cp_col,
			"right": right,
			"points": ("+%d" % int(r["points"])) if race_mode == 1 else "",
			"color": col,
			"dot_color": _get_player_ui_color(int(r["id"])),
			"local": is_loc,
		})

	ui.set_scorecard(true, title, team_banner, rows, "Spectators: %d   •   Hold Tab" % spec_count, ui.format_time(race_time))

func _update_progress_graph(delta: float, world: Node) -> void:
	if not show_progress_graph or ui.menu_open() or showing_results or world == null or world.name != "AshRaceWorld":
		ui.set_progress_graph(false)
		return
	progress_graph_accum += delta
	if progress_graph_accum < 0.06 and ui.progress_graph and ui.progress_graph.visible:
		return
	progress_graph_accum = 0.0

	var total_depth := 2500.0
	if world.get("layout") is Dictionary:
		total_depth = maxf(1.0, -float(world.layout.get("finish_y", -2500.0)))
	var cp_depths: Array = []
	if world.get("checkpoints") is Array:
		for cp in world.checkpoints:
			if cp is Vector3:
				cp_depths.append(maxf(0.0, -cp.y))

	var ranking := _compute_live_rankings()
	var racers: Array = ranking["racers"]
	var entries: Array = []
	for i in racers.size():
		var r: Dictionary = racers[i]
		var pid := int(r["id"])
		var is_conceded := bool(r["conceded"])
		var depth_val := float(r["checkpoint_depth"]) if is_conceded else float(r["depth"])
		entries.append({
			"id": pid,
			"name": String(r["name"]),
			"depth": depth_val,
			"color": _get_player_ui_color(pid),
			"team": int(r["team"]),
			"local": bool(r["local"]),
			"finished": bool(r["finished"]),
			"place": i + 1,
			"conceded": is_conceded,
			"forfeited": bool(r["forfeited"]),
		})
	var active_cp_depth := -1.0
	if local_role == "climber" and not spectating and not local_forfeited:
		active_cp_depth = local_checkpoint_depth
		if _is_team_rush():
			active_cp_depth = maxf(active_cp_depth, float(net.team_checkpoints.get(local_team % 2, {}).get("depth", 0.0)))
	var local_spec_depth := -1.0
	if spectating and spectate_camera != null and is_instance_valid(spectate_camera):
		local_spec_depth = maxf(0.0, -spectate_camera.global_position.y)
	ui.set_progress_graph(true, total_depth, cp_depths, entries, race_team_mode, active_cp_depth, local_spec_depth)

func _sample_local_rope(climber: Node3D) -> Dictionary:
	var empty := {
		"active": false,
		"claw_pos": Vector3.ZERO,
		"claw_rot": Vector3.ZERO,
		"points": PackedVector3Array(),
	}
	if climber == null or not is_instance_valid(climber) or spectating or local_forfeited or local_conceded or local_finished:
		return empty
	var rope = climber.get("Rope")
	if rope == null or not is_instance_valid(rope):
		return empty
	var claw = rope.get("_claw")
	var active := false
	if climber.has_method("is_rope_active"):
		active = bool(climber.is_rope_active())
	if not active and claw != null and is_instance_valid(claw) and claw is Node3D and claw.visible:
		active = true
	if not active:
		return empty
	var claw_pos := climber.global_position
	var claw_rot := Vector3.ZERO
	if claw != null and is_instance_valid(claw) and claw is Node3D:
		claw_pos = claw.global_position
		claw_rot = claw.global_rotation
	var raw_pts: Array[Vector3] = []
	var edges = rope.get("_climbing_edges")
	if edges is Array:
		for e in edges:
			if e != null and e.has_method("get_global_position"):
				raw_pts.append(e.get_global_position())
	var pts := PackedVector3Array()
	if raw_pts.size() >= 2:
		var max_pts := 12
		if raw_pts.size() <= max_pts:
			for p in raw_pts:
				pts.append(p)
		else:
			# Preserve player anchor, evenly sample intermediate rock-ledge wrap corners, preserve claw tip.
			pts.append(raw_pts[0])
			var inner_slots := max_pts - 2
			for i in inner_slots:
				var idx := 1 + int(round(float(i + 1) * float(raw_pts.size() - 2) / float(inner_slots + 1)))
				idx = clampi(idx, 1, raw_pts.size() - 2)
				pts.append(raw_pts[idx])
			pts.append(raw_pts[raw_pts.size() - 1])
	else:
		pts.append(climber.global_position + Vector3(0.0, 0.9, 0.0))
		pts.append(claw_pos)
	return {
		"active": true,
		"claw_pos": claw_pos,
		"claw_rot": claw_rot,
		"points": pts,
	}

func _sync_and_draw_ghosts(delta: float, climber: Node3D) -> void:
	if practice_run or not net.connected:
		return
	sync_accum += delta
	if sync_accum >= 0.06:
		sync_accum = 0.0
		var pos := Vector3.ZERO
		var yaw := 0.0
		var depth := local_forfeit_depth if local_forfeited else 0.0
		if not spectating and climber and is_instance_valid(climber):
			pos = climber.global_position
			yaw = climber.global_rotation.y
			if not local_forfeited:
				depth = maxf(0.0, -climber.global_position.y)
		var cp_send := local_concede_checkpoint if local_conceded else local_checkpoint_depth
		var rope_info := _sample_local_rope(climber)
		net.send_state(
			pos, yaw, depth, local_finished, local_finish_time, spectating, local_forfeited, cp_send, local_conceded, local_concede_time,
			bool(rope_info["active"]), rope_info["claw_pos"], rope_info["claw_rot"], rope_info["points"]
		)

	var finished_ids: Dictionary = {}
	for row in net.standings:
		finished_ids[int(row["id"])] = true

	for peer_id in net.remote_states.keys():
		var pid := int(peer_id)
		var state: Dictionary = net.remote_states[peer_id]
		var is_peer_hidden := String(state.get("role", "climber")) == "spectator" or bool(state.get("spectating", false)) or bool(state.get("finished", false)) or finished_ids.has(pid) or bool(state.get("forfeited", false)) or bool(state.get("conceded", false)) or bool(net.conceded.has(pid))
		var ghost: Node3D = ghosts.get(pid)
		if is_peer_hidden:
			if ghost and is_instance_valid(ghost):
				ghost.visible = false
			_hide_ghost_rope(pid)
			continue
		var pname := String(state.get("name", "Climber"))
		var pteam := int(state.get("team", 0))
		if ghost == null or not is_instance_valid(ghost):
			ghost = _make_ghost(pid, pname, pteam)
			ghosts[pid] = ghost
			get_tree().current_scene.add_child(ghost)
		ghost.visible = true
		ghost.global_position = ghost.global_position.lerp(state["position"], 0.35)
		ghost.rotation.y = float(state["yaw"])
		var pm := ghost.get_node_or_null("PillMesh")
		if pm is MeshInstance3D and pm.material_override is ShaderMaterial:
			var pcol := _get_player_color(pid)
			(pm.material_override as ShaderMaterial).set_shader_parameter("pill_color", Color(pcol.r, pcol.g, pcol.b, 1.0))
		_update_ghost_label(ghost, pid, pname, float(state.get("depth", 0.0)), bool(state.get("finished", false)), pteam)
		_update_ghost_rope(pid, ghost, state)

func _reset_player_colors(seed_value: int) -> void:
	_player_colors.clear()
	_player_ui_colors.clear()
	_shuffled_palette.clear()
	_shuffled_ui_palette.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = int(seed_value) ^ 0x51A7C01D
	var primary: Array[int] = [0, 1, 2, 3, 4, 5]
	var secondary: Array[int] = [6, 7, 8, 9, 10, 11]
	for arr in [primary, secondary]:
		for i in range(arr.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var tmp: int = arr[i]
			arr[i] = arr[j]
			arr[j] = tmp
	var order: Array[int] = []
	order.append_array(primary)
	order.append_array(secondary)
	for idx in order:
		_shuffled_palette.append(PLAYER_PILL_PALETTE[idx])
		_shuffled_ui_palette.append(PLAYER_UI_PALETTE[idx])
	# Pre-assign in sorted peer_id order (honoring host-authoritative color_idx when present).
	var pids: Array[int] = []
	if net != null:
		var source: Dictionary = net.player_meta if not net.player_meta.is_empty() else net.players
		for k in source.keys():
			pids.append(int(k))
	pids.sort()
	for pid in pids:
		_get_player_color(pid)

func _color_pair_for_index(cidx: int) -> Array[Color]:
	if cidx >= 0 and cidx < PLAYER_PILL_PALETTE.size():
		return [PLAYER_PILL_PALETTE[cidx], PLAYER_UI_PALETTE[cidx]]
	var hue := fposmod(float(cidx) * 0.61803398875 + float(race_seed % 997) / 997.0, 1.0)
	return [Color.from_hsv(hue, 0.96, 0.36), Color.from_hsv(hue, 0.78, 0.96)]

func _get_player_color(peer_id: int) -> Color:
	if _player_colors.has(peer_id):
		return _player_colors[peer_id]
	if _shuffled_palette.is_empty():
		_reset_player_colors(race_seed)
		if _player_colors.has(peer_id):
			return _player_colors[peer_id]
	if net != null and net.player_meta.has(peer_id) and net.player_meta[peer_id] is Dictionary:
		var meta_entry: Dictionary = net.player_meta[peer_id]
		if meta_entry.has("color_idx"):
			var pair := _color_pair_for_index(int(meta_entry["color_idx"]))
			_player_colors[peer_id] = pair[0]
			_player_ui_colors[peer_id] = pair[1]
			return pair[0]
	var idx := _player_colors.size()
	var col: Color
	var ui_col: Color
	if idx < _shuffled_palette.size():
		col = _shuffled_palette[idx]
		ui_col = _shuffled_ui_palette[idx]
	else:
		var fallback := _color_pair_for_index(idx)
		col = fallback[0]
		ui_col = fallback[1]
	_player_colors[peer_id] = col
	_player_ui_colors[peer_id] = ui_col
	return col

func _get_player_ui_color(peer_id: int) -> Color:
	if not _player_ui_colors.has(peer_id):
		_get_player_color(peer_id)
	return _player_ui_colors.get(peer_id, Color(0.92, 0.86, 0.74))

func _get_label3d_color(peer_id: int, team: int) -> Color:
	if race_team_mode:
		return TEAM_LABEL3D_COLORS[team % 2]
	var c := _get_player_color(peer_id)
	return Color(
		minf(0.44, c.r * 1.08 + 0.11),
		minf(0.44, c.g * 1.08 + 0.11),
		minf(0.44, c.b * 1.08 + 0.11),
		1.0
	)

func _get_pill_shader() -> Shader:
	if _pill_shader == null:
		_pill_shader = Shader.new()
		_pill_shader.code = PILL_SHADER_CODE
	return _pill_shader

func _get_rope_shader() -> Shader:
	if _rope_shader == null:
		_rope_shader = Shader.new()
		_rope_shader.code = ROPE_SHADER_CODE
	return _rope_shader

func _get_hook_mesh() -> Mesh:
	if not _hook_mesh_loaded:
		_hook_mesh_loaded = true
		if ResourceLoader.exists("res://scenes/ClimberClaw.tscn"):
			var claw_sc: PackedScene = load("res://scenes/ClimberClaw.tscn")
			if claw_sc:
				var inst := claw_sc.instantiate()
				if inst:
					var hook_parent := inst.get_node_or_null("VisualRoot/Hook2")
					var hook_mi := inst.get_node_or_null("VisualRoot/Hook2/Hook")
					if hook_mi is MeshInstance3D and hook_mi.mesh != null:
						_hook_mesh = hook_mi.mesh
						if hook_parent is Node3D:
							_hook_local_xform = hook_parent.transform
					inst.free()
		if _hook_mesh == null:
			var fallback := SphereMesh.new()
			fallback.radius = 0.22
			fallback.height = 0.44
			_hook_mesh = fallback
			_hook_local_xform = Transform3D.IDENTITY
	return _hook_mesh

func _make_ghost_rope(peer_id: int) -> Dictionary:
	var claw_root := Node3D.new()
	claw_root.name = "GhostClaw_%d" % peer_id
	var hook_mesh_node := MeshInstance3D.new()
	hook_mesh_node.name = "HookMesh"
	hook_mesh_node.mesh = _get_hook_mesh()
	hook_mesh_node.transform = _hook_local_xform.scaled_local(Vector3.ONE * 1.15)
	hook_mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var claw_mat := ShaderMaterial.new()
	claw_mat.shader = _get_pill_shader()
	hook_mesh_node.material_override = claw_mat
	claw_root.add_child(hook_mesh_node)
	claw_root.visible = false

	var im := ImmediateMesh.new()
	var rope_node := MeshInstance3D.new()
	rope_node.name = "GhostRope_%d" % peer_id
	rope_node.mesh = im
	rope_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rope_mat := ShaderMaterial.new()
	rope_mat.shader = _get_rope_shader()
	rope_node.material_override = rope_mat
	rope_node.visible = false

	var scene := get_tree().current_scene
	if scene:
		scene.add_child(claw_root)
		scene.add_child(rope_node)

	return {
		"claw": claw_root,
		"rope": rope_node,
		"mesh": im,
		"claw_mat": claw_mat,
		"rope_mat": rope_mat,
		"was_active": false,
	}

func _hide_ghost_rope(peer_id: int) -> void:
	var entry = ghost_ropes.get(peer_id)
	if entry is Dictionary:
		var claw = entry.get("claw")
		if claw and is_instance_valid(claw):
			claw.visible = false
		var rope = entry.get("rope")
		if rope and is_instance_valid(rope):
			rope.visible = false
		entry["was_active"] = false

func _rebuild_rope_mesh(im: ImmediateMesh, pts: PackedVector3Array, radius: float = 0.045) -> void:
	im.clear_surfaces()
	if pts.size() < 2:
		return
	var has_tris := false
	for i in range(pts.size() - 1):
		var a := pts[i]
		var b := pts[i + 1]
		var diff := b - a
		if diff.length_squared() <= 0.0004:
			continue
		if not has_tris:
			im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
			has_tris = true
		var dir := diff.normalized()
		var ref := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.92 else Vector3.RIGHT
		var side := dir.cross(ref).normalized() * radius
		var up := dir.cross(side).normalized() * radius
		var offs: Array[Vector3] = [side, up, -side, -up]
		for k in 4:
			var o0 := offs[k]
			var o1 := offs[(k + 1) % 4]
			var a0 := a + o0
			var a1 := a + o1
			var b0 := b + o0
			var b1 := b + o1
			im.surface_add_vertex(a0)
			im.surface_add_vertex(b0)
			im.surface_add_vertex(b1)
			im.surface_add_vertex(a0)
			im.surface_add_vertex(b1)
			im.surface_add_vertex(a1)
	if has_tris:
		im.surface_end()

func _update_ghost_rope(pid: int, ghost: Node3D, state: Dictionary) -> void:
	var active := bool(state.get("rope_active", false))
	if not active:
		_hide_ghost_rope(pid)
		return
	var entry = ghost_ropes.get(pid)
	var valid_entry: bool = entry is Dictionary and is_instance_valid(entry.get("claw")) and is_instance_valid(entry.get("rope"))
	if not valid_entry:
		if entry is Dictionary:
			_drop_ghost_rope(pid)
		entry = _make_ghost_rope(pid)
		ghost_ropes[pid] = entry

	var claw: Node3D = entry["claw"]
	var rope_node: MeshInstance3D = entry["rope"]
	var im: ImmediateMesh = entry["mesh"]
	var claw_mat: ShaderMaterial = entry["claw_mat"]
	var rope_mat: ShaderMaterial = entry["rope_mat"]

	var pcol := _get_player_color(pid)
	var hook_col := Color(
		minf(0.46, pcol.r * 1.15 + 0.08),
		minf(0.46, pcol.g * 1.15 + 0.08),
		minf(0.46, pcol.b * 1.15 + 0.08),
		1.0
	)
	var rope_col := Color(
		minf(0.42, pcol.r * 0.78 + 0.05),
		minf(0.42, pcol.g * 0.78 + 0.05),
		minf(0.42, pcol.b * 0.78 + 0.05),
		1.0
	)
	claw_mat.set_shader_parameter("pill_color", hook_col)
	rope_mat.set_shader_parameter("rope_color", rope_col)

	var target_pos: Vector3 = state.get("claw_pos", Vector3.ZERO)
	var target_rot: Vector3 = state.get("claw_rot", Vector3.ZERO)
	var was_active := bool(entry.get("was_active", false))
	if not was_active or claw.global_position.distance_to(target_pos) > 25.0:
		claw.global_position = target_pos
		claw.global_rotation = target_rot
	else:
		claw.global_position = claw.global_position.lerp(target_pos, 0.45)
		var q_cur := Quaternion.from_euler(claw.global_rotation)
		var q_tgt := Quaternion.from_euler(target_rot)
		claw.global_rotation = q_cur.slerp(q_tgt, 0.45).get_euler()

	claw.visible = true
	entry["was_active"] = true

	var draw_pts := PackedVector3Array()
	draw_pts.append(ghost.global_position + Vector3(0.0, 0.9, 0.0))
	var raw_pts = state.get("rope_points", PackedVector3Array())
	if raw_pts is PackedVector3Array and raw_pts.size() > 2:
		for i in range(1, raw_pts.size() - 1):
			draw_pts.append(raw_pts[i])
	draw_pts.append(claw.global_position)

	rope_node.global_transform = Transform3D.IDENTITY
	_rebuild_rope_mesh(im, draw_pts, 0.045)
	rope_node.visible = true

func _make_ghost(peer_id: int, player_name: String, _team: int = 0) -> Node3D:
	var root := Node3D.new()
	var mesh := MeshInstance3D.new()
	mesh.name = "PillMesh"
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.28
	capsule.height = 1.5
	mesh.mesh = capsule
	mesh.position.y = 0.75
	var mat := ShaderMaterial.new()
	mat.shader = _get_pill_shader()
	var base_col := _get_player_color(peer_id)
	mat.set_shader_parameter("pill_color", Color(base_col.r, base_col.g, base_col.b, 1.0))
	mesh.material_override = mat
	root.add_child(mesh)
	var label := Label3D.new()
	label.name = "NameLabel"
	label.text = player_name
	label.position = Vector3(0.0, 2.0, 0.0)
	label.font_size = 36
	label.outline_size = 8
	label.outline_modulate = Color(0.0, 0.0, 0.0, 1.0)
	label.fixed_size = true
	label.no_depth_test = true
	label.render_priority = 10
	label.outline_render_priority = 9
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.visible = show_player_names
	root.add_child(label)
	return root

func _update_ghost_label(ghost: Node3D, peer_id: int, pname: String, depth: float, is_fin: bool, team: int) -> void:
	var lbl := ghost.get_node_or_null("NameLabel")
	if not (lbl is Label3D):
		return
	lbl.visible = show_player_names
	var team_prefix := ("[%s] " % TEAM_NAMES[team % 2]) if race_team_mode else ""
	lbl.modulate = _get_label3d_color(peer_id, team)
	lbl.fixed_size = true
	lbl.no_depth_test = true
	if spectating:
		lbl.pixel_size = 0.00078
		lbl.text = "%s%s\n%s" % [team_prefix, pname, "FINISHED" if is_fin else "%dm" % int(depth)]
	else:
		var dist := 0.0
		if Game.climber and is_instance_valid(Game.climber):
			dist = Game.climber.global_position.distance_to(ghost.global_position)
		var t := clampf((dist - 35.0) / 145.0, 0.0, 1.0)
		lbl.pixel_size = lerpf(0.00095, 0.00068, t)
		lbl.text = "%s%s" % [team_prefix, pname]

func _apply_ghost_name_visibility() -> void:
	for peer_id in ghosts.keys():
		var ghost: Node3D = ghosts.get(peer_id)
		if ghost and is_instance_valid(ghost):
			var lbl := ghost.get_node_or_null("NameLabel")
			if lbl is Label3D:
				lbl.visible = show_player_names

func _drop_ghost_rope(peer_id: int) -> void:
	var entry = ghost_ropes.get(peer_id)
	if entry is Dictionary:
		var claw = entry.get("claw")
		if claw and is_instance_valid(claw):
			claw.queue_free()
		var rope = entry.get("rope")
		if rope and is_instance_valid(rope):
			rope.queue_free()
	ghost_ropes.erase(peer_id)

func _drop_ghost(peer_id: int) -> void:
	var ghost = ghosts.get(peer_id)
	if ghost and is_instance_valid(ghost):
		ghost.queue_free()
	ghosts.erase(peer_id)
	_drop_ghost_rope(peer_id)

func _clear_ghosts() -> void:
	for peer_id in ghosts.keys():
		_drop_ghost(int(peer_id))
	ghosts.clear()
	for peer_id in ghost_ropes.keys().duplicate():
		_drop_ghost_rope(int(peer_id))
	ghost_ropes.clear()

# --- Spectate Mode & Pause Menu Surrender ---

func _enter_spectate_mode(start_pos: Vector3, start_yaw: float = 0.0) -> void:
	var world := get_tree().current_scene
	if world == null or world.name != "AshRaceWorld":
		return
	spectating = true
	showing_results = false
	get_tree().paused = false
	ui.menu_panel.visible = false
	ui.results_box.visible = false

	# Freeze, silence, and park local climber safely above the cavern roof so GameAudio
	# never loops freefall wind and centipedes can never target or bite it.
	var climber = Game.climber
	if climber and is_instance_valid(climber):
		_silence_and_park_climber(climber)
		var cam_node := _find_camera3d(climber)
		if cam_node != null:
			cam_node.current = false
		var hud_node := climber.get_node_or_null("Hud")
		if hud_node is CanvasLayer:
			hud_node.visible = true
			for hc in hud_node.get_children():
				if hc is Control and hc.name != "PauseMenuUi":
					hc.visible = false

	_clear_spectate_camera()
	spectate_camera = Camera3D.new()
	spectate_camera.name = "AshRaceSpectatorCamera"
	spectate_camera.far = 4500.0
	spectate_camera.fov = 80.0
	world.add_child(spectate_camera)
	spectate_camera.global_position = start_pos
	spectate_yaw = start_yaw
	spectate_pitch = -0.35
	spectate_camera.rotation = Vector3(spectate_pitch, spectate_yaw, 0.0)
	spectate_camera.current = true
	var spec_light := OmniLight3D.new()
	spec_light.name = "SpectateFillLight"
	spec_light.light_color = Color(0.92, 0.88, 0.82)
	spec_light.light_energy = 0.25
	spec_light.omni_range = 55.0
	spec_light.omni_attenuation = 0.85
	spec_light.shadow_enabled = false
	spec_light.visibility_changed.connect(func():
		if is_instance_valid(spec_light) and spec_light.is_inside_tree() and not spec_light.visible:
			spec_light.visible = true
	)
	spectate_camera.add_child(spec_light)

	ui.set_spectator_hint(true, "SPECTATE  •  WASD move  •  Shift fast  •  B debug  •  N names  •  M graph  •  Tab board  •  Esc menu")
	ui.hide_pb_upload_prompt()
	ui.hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if Game and Game.has_method("request_unpause_next_frame"):
		Game.request_unpause_next_frame()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_finish_enter_spectate()

func _finish_enter_spectate() -> void:
	# Wait two frames so any Game.request_pause_next_frame() queued on the results screen has flushed.
	await get_tree().process_frame
	if not spectating:
		return
	get_tree().paused = false
	var pause_ui: Node = _get_pause_menu_ui(true)
	if pause_ui and is_instance_valid(pause_ui) and pause_ui.visible:
		if pause_ui.has_method("on_click_resume"):
			pause_ui.on_click_resume()
		else:
			pause_ui.visible = false
	if ui and ui.menu_panel:
		ui.menu_panel.visible = false
		ui.results_box.visible = false
		if not ui.pb_prompt_open():
			ui.hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not ui.pb_prompt_open():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	await get_tree().process_frame
	if not spectating:
		return
	get_tree().paused = false
	if not ui.pb_prompt_open():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _safe_park_position() -> Vector3:
	var world := get_tree().current_scene
	var top_y := 64.0
	if world and world.get("layout") is Dictionary:
		top_y = float(world.layout.get("top_y", 64.0))
	return Vector3(0.0, top_y + 180.0, 0.0)

func _silence_climber_audio() -> void:
	if not Game:
		return
	var ga := Game.get_node_or_null("GameAudio")
	if ga == null:
		return
	for sfx_name in [
		"HighSpeedWindSound",
		"PlayerBit",
		"PlayerDamaged_HIGH_DAMAGE",
		"PlayerDamaged_LETHAL_DAMAGE",
		"PlayerDamaged_SMALL_DAMAGE",
		"Heartbeat",
		"Breathing",
		"BigBreath",
		"SmallBump",
		"RopeWhileActive",
		"RopeMaxTension",
		"RopeSlide",
		"PlayerCrawling",
		"RopeClimpUp",
	]:
		var player := ga.get_node_or_null(sfx_name)
		if (player is AudioStreamPlayer or player is AudioStreamPlayer3D) and player.playing:
			player.stop()

func _silence_and_park_climber(climber: Node3D) -> void:
	if climber == null or not is_instance_valid(climber):
		return
	climber.visible = false
	climber.set_physics_process(false)
	climber.set_process(false)
	climber.set_process_input(false)
	climber.set_process_unhandled_input(false)
	var rope := climber.get_node_or_null("Rope")
	if rope:
		rope.set_physics_process(false)
		rope.set_process(false)
	if climber is CollisionObject3D:
		climber.collision_layer = 0
		climber.collision_mask = 0
	if climber is CharacterBody3D:
		climber.velocity = Vector3.ZERO
	if climber.get("LastVelocity") != null:
		climber.set("LastVelocity", Vector3.ZERO)
	if climber.get("AirVelocity") != null:
		climber.set("AirVelocity", Vector3.ZERO)
	if climber.get("physics_process_velocity_last_frame") != null:
		climber.set("physics_process_velocity_last_frame", Vector3.ZERO)
	if climber.get("additional_velocity_next_frame") != null:
		climber.set("additional_velocity_next_frame", Vector3.ZERO)
	if climber.get("last_y_velocity_on_last_processed_move_result") != null:
		climber.set("last_y_velocity_on_last_processed_move_result", 0.0)
	if climber.get("player_audio_enabled") != null:
		climber.set("player_audio_enabled", false)
	var hmax := float(climber.get("healthMax")) if climber.get("healthMax") != null else 100.0
	climber.health = hmax
	climber.lethalDamageHandled = false
	climber.global_position = _safe_park_position()
	_silence_climber_audio()

func _find_camera3d(root_node: Node) -> Camera3D:
	if root_node is Camera3D:
		return root_node
	for ch in root_node.get_children():
		var found := _find_camera3d(ch)
		if found != null:
			return found
	return null

func _get_pause_menu_ui(allow_scan: bool = false) -> Node:
	if _cached_pause_ui != null and is_instance_valid(_cached_pause_ui) and _cached_pause_ui.is_inside_tree():
		return _cached_pause_ui
	_cached_pause_ui = null
	if Game and Game.climber != null and is_instance_valid(Game.climber):
		var hud_node: Node = Game.climber.get_node_or_null("Hud")
		if hud_node != null:
			var p1: Node = hud_node.get_node_or_null("PauseMenuUi")
			if p1 != null:
				_cached_pause_ui = p1
				return p1
		var p2: Node = Game.climber.get_node_or_null("PauseMenuUi")
		if p2 != null:
			_cached_pause_ui = p2
			return p2
	var cur: Node = get_tree().current_scene
	if cur != null:
		var p3: Node = cur.get_node_or_null("PauseMenuUi")
		if p3 != null:
			_cached_pause_ui = p3
			return p3
	var p4: Node = get_tree().root.get_node_or_null("PauseMenuUi")
	if p4 != null:
		_cached_pause_ui = p4
		return p4
	if allow_scan:
		var found: Node = get_tree().root.find_child("PauseMenuUi", true, false)
		if found != null:
			_cached_pause_ui = found
		return found
	return null

func _open_spectator_pause_menu() -> void:
	var existing: Node = _get_pause_menu_ui(true)
	if existing and is_instance_valid(existing):
		existing.visible = true
	else:
		var packed: PackedScene = load("res://scenes/pause_menu_ui.tscn")
		if packed == null:
			return
		var pm := packed.instantiate()
		var parent: Node = get_tree().current_scene
		if Game.climber and is_instance_valid(Game.climber):
			var hud_node := Game.climber.get_node_or_null("Hud")
			if hud_node:
				parent = hud_node
		if parent:
			parent.add_child(pm)
		_cached_pause_ui = pm
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_ensure_pause_surrender_button()

func _clear_spectate_camera() -> void:
	if spectate_camera and is_instance_valid(spectate_camera):
		spectate_camera.queue_free()
	spectate_camera = null
	ui.set_spectator_hint(false)

func _is_pause_menu_open() -> bool:
	var pause_ui: Node = _get_pause_menu_ui(false)
	return pause_ui != null and is_instance_valid(pause_ui) and pause_ui.visible

func _update_spectator_camera(delta: float) -> void:
	if spectate_camera == null or not is_instance_valid(spectate_camera):
		return
	if get_tree().paused or ui.menu_open() or ui.pb_prompt_open() or _is_pause_menu_open():
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	if Game.climber and is_instance_valid(Game.climber):
		if Game.climber.visible:
			Game.climber.visible = false
		if Game.climber is CharacterBody3D and Game.climber.velocity.length_squared() > 0.0001:
			Game.climber.velocity = Vector3.ZERO
		if Game.climber.get("LastVelocity") != null:
			Game.climber.set("LastVelocity", Vector3.ZERO)
		var park_pos := _safe_park_position()
		if Game.climber.global_position.distance_squared_to(park_pos) > 4.0:
			Game.climber.global_position = park_pos
		var hud_node := Game.climber.get_node_or_null("Hud")
		if hud_node is CanvasLayer:
			for hc in hud_node.get_children():
				if hc is Control and hc.name != "PauseMenuUi" and hc.visible:
					hc.visible = false
	_silence_climber_audio()
	if not spectate_camera.current:
		spectate_camera.current = true
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	spectate_camera.rotation = Vector3(spectate_pitch, spectate_yaw, 0.0)
	var basis := spectate_camera.global_basis
	var move := Vector3.ZERO
	if Input.is_key_pressed(KEY_W):
		move -= basis.z
	if Input.is_key_pressed(KEY_S):
		move += basis.z
	if Input.is_key_pressed(KEY_D):
		move += basis.x
	if Input.is_key_pressed(KEY_A):
		move -= basis.x
	if move.length_squared() > 0.0001:
		var speed := 115.0 if Input.is_key_pressed(KEY_SHIFT) else 36.0
		spectate_camera.global_position += move.normalized() * speed * delta

func _ensure_pause_surrender_button() -> void:
	var pause_ui: Node = _get_pause_menu_ui(get_tree().paused)
	if pause_ui == null or not is_instance_valid(pause_ui) or not pause_ui.visible:
		return
	var can_surrender := race_active and local_role == "climber" and not spectating and not local_finished and not local_forfeited and not local_conceded
	var can_return_lobby := race_active and not practice_run and bool(net.connected)
	var vbox := pause_ui.find_child("VBoxContainer", true, false)
	if vbox == null:
		return
	var resume := vbox.find_child("Resume", true, false)

	var existing_ret := vbox.find_child("AshRaceReturnLobbyButton", true, false)
	if existing_ret is Button and is_instance_valid(existing_ret):
		_return_lobby_button = existing_ret
		_return_lobby_button.visible = can_return_lobby
	elif can_return_lobby:
		var rbtn := Button.new()
		rbtn.name = "AshRaceReturnLobbyButton"
		rbtn.text = "RETURN TO LOBBY"
		if resume is Button:
			rbtn.theme = resume.theme
			var rfsize: int = resume.get_theme_font_size("font_size")
			if rfsize > 0:
				rbtn.add_theme_font_size_override("font_size", rfsize)
		rbtn.pressed.connect(_on_pause_return_to_lobby)
		vbox.add_child(rbtn)
		if resume:
			vbox.move_child(rbtn, mini(vbox.get_child_count() - 1, 2))
		_return_lobby_button = rbtn

	var existing := vbox.find_child("AshRaceSurrenderButton", true, false)
	if existing is Button and is_instance_valid(existing):
		_surrender_button = existing
		_surrender_button.visible = can_surrender
		return
	if not can_surrender:
		return
	var btn := Button.new()
	btn.name = "AshRaceSurrenderButton"
	btn.text = "SURRENDER"
	if resume is Button:
		btn.theme = resume.theme
		var fsize: int = resume.get_theme_font_size("font_size")
		if fsize > 0:
			btn.add_theme_font_size_override("font_size", fsize)
	btn.pressed.connect(_surrender_race)
	vbox.add_child(btn)
	if resume:
		vbox.move_child(btn, mini(vbox.get_child_count() - 1, 2))
	_surrender_button = btn

func _on_pause_return_to_lobby() -> void:
	var pause_ui: Node = _get_pause_menu_ui(true)
	if pause_ui and is_instance_valid(pause_ui):
		if pause_ui.has_method("on_click_resume"):
			pause_ui.on_click_resume()
		else:
			pause_ui.visible = false
	get_tree().paused = false
	_return_to_lobby()

func _surrender_race() -> void:
	if not race_active or local_finished or local_forfeited or local_conceded or spectating:
		return
	var start_pos := Vector3(0.0, 20.0, 0.0)
	var start_yaw := 0.0
	if Game.climber and is_instance_valid(Game.climber):
		start_pos = Game.climber.global_position + Vector3(0.0, 2.0, 0.0)
		start_yaw = Game.climber.global_rotation.y
		local_forfeit_depth = maxf(0.0, -Game.climber.global_position.y)
	local_forfeited = true
	net.report_forfeit(local_forfeit_depth)

	# Close pause menu cleanly before entering free-cam spectate.
	var pause_ui: Node = _get_pause_menu_ui(true)
	if pause_ui and is_instance_valid(pause_ui):
		if pause_ui.has_method("on_click_resume"):
			pause_ui.on_click_resume()
		else:
			pause_ui.visible = false
	get_tree().paused = false
	ui.show_toast("You surrendered the race - now spectating", Color(0.95, 0.72, 0.52, 1.0))
	_enter_spectate_mode(start_pos, start_yaw)

func _on_results_spectate() -> void:
	_log("Results SPECTATE triggered (race_active=%s, showing_results=%s, spectating=%s)" % [str(race_active), str(showing_results), str(spectating)])
	if not race_active:
		return
	var start_pos := Vector3(0.0, -100.0, 0.0)
	var start_yaw := 0.0
	var world := get_tree().current_scene
	if local_conceded and world and world.get("last_checkpoint") != null:
		start_pos = Vector3(world.last_checkpoint) + Vector3(0.0, 5.0, 0.0)
		start_yaw = _spectate_origin_yaw if _has_spectate_origin else 0.0
	elif _has_spectate_origin:
		start_pos = _spectate_origin_pos + Vector3(0.0, 5.0, 0.0)
		start_yaw = _spectate_origin_yaw
	elif Game.climber and is_instance_valid(Game.climber):
		start_pos = Game.climber.global_position + Vector3(0.0, 5.0, 0.0)
		start_yaw = Game.climber.global_rotation.y
	_enter_spectate_mode(start_pos, start_yaw)

# --- Checkpoints, Finishes, & Results ---

func _play_ember_pickup_sound() -> void:
	if Game:
		var pickup_sfx := Game.find_child("HealingPickup", true, false)
		if pickup_sfx is AudioStreamPlayer:
			pickup_sfx.play()
			return
	var sfx_path := "res://sfx/soundsnap/285967-Healing-Spell-Revive-02-16-441.wav"
	if not ResourceLoader.exists(sfx_path):
		return
	if _fallback_ember_sfx == null or not is_instance_valid(_fallback_ember_sfx):
		_fallback_ember_sfx = AudioStreamPlayer.new()
		_fallback_ember_sfx.stream = load(sfx_path)
		add_child(_fallback_ember_sfx)
	_fallback_ember_sfx.play()

func _on_ember_pickup_collected() -> void:
	if not race_active or countdown > 0.0 or local_finished or local_conceded or local_forfeited or spectating:
		return
	_show_ember_heal_toast()

func _show_ember_heal_toast() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_heal_toast_msec < 450:
		return
	_last_heal_toast_msec = now
	if ui and ui.has_method("show_toast"):
		ui.show_toast("A latent ember has rekindled your vitality", Color(1.0, 0.86, 0.56, 1.0))

func _on_checkpoint(stand: Vector3) -> void:
	var new_depth := maxf(0.0, -stand.y)
	if _is_team_rush():
		local_checkpoint_depth = maxf(local_checkpoint_depth, new_depth)
	else:
		local_checkpoint_depth = new_depth
	var climber = Game.climber
	if climber and is_instance_valid(climber):
		if climber.has_method("heal"):
			climber.heal(climber.healthMax)
		climber.health = climber.healthMax
		climber.lethalDamageHandled = false
	_play_ember_pickup_sound()
	if _is_team_rush():
		var world := get_tree().current_scene
		var cp_idx := int(world.checkpoint_reached_index) if (world and world.get("checkpoint_reached_index") != null) else -1
		net.report_team_checkpoint(local_team, cp_idx, stand, local_checkpoint_depth)
		if ui and ui.has_method("show_toast"):
			ui.show_toast("Team checkpoint reached (%dm)" % int(local_checkpoint_depth), Color(0.90, 0.98, 0.96, 1.0))
	elif ui and ui.has_method("show_toast"):
		ui.show_toast("These ashes will remember you", Color(0.90, 0.98, 0.96, 1.0))

func _on_team_checkpoint_advanced(team: int, cp_index: int, stand: Vector3, depth: float, player_name: String) -> void:
	if not race_active or not _is_team_rush():
		return
	if local_role != "climber" or (team % 2) != (local_team % 2):
		return
	var world := get_tree().current_scene
	if world and world.name == "AshRaceWorld" and world.has_method("apply_shared_checkpoint"):
		var applied: Vector3 = world.apply_shared_checkpoint(cp_index, stand, depth)
		local_checkpoint_depth = maxf(local_checkpoint_depth, maxf(depth, maxf(0.0, -applied.y)))
	else:
		local_checkpoint_depth = maxf(local_checkpoint_depth, depth)
	if player_name != net.local_name() and not local_finished and not local_conceded and not local_forfeited:
		_play_ember_pickup_sound()
		if ui and ui.has_method("show_toast"):
			ui.show_toast("%s reached %dm checkpoint (team respawn updated)" % [player_name, int(local_checkpoint_depth)], Color(0.84, 0.96, 0.98, 1.0))

func _on_team_death_recorded(team: int, total_deaths: int, lives_lim: int, victim_name: String) -> void:
	if not race_active or not _is_team_rush():
		return
	if lives_lim <= 0:
		return
	if (team % 2) != (local_team % 2) or victim_name == net.local_name():
		return
	if local_role != "climber" or local_finished or local_conceded or local_forfeited:
		return
	var remaining := maxi(0, lives_lim - total_deaths)
	if remaining > 0:
		ui.show_toast("%s fell - %d/%d team lives left" % [victim_name, remaining, lives_lim], Color(1.0, 0.80, 0.56, 1.0))
	elif total_deaths == lives_lim:
		ui.show_toast("%s fell - 0 team lives left (no respawns remaining!)" % victim_name, Color(1.0, 0.52, 0.46, 1.0))

func _on_team_peer_eliminated(peer_id: int, player_name: String, team: int, checkpoint_depth: float, survival_time: float) -> void:
	if not race_active or not _is_team_rush():
		return
	var my_id := 1 if (practice_run or not net.connected) else multiplayer.get_unique_id()
	if peer_id == my_id and not local_conceded and not local_finished and not local_forfeited:
		respawning = false
		local_checkpoint_depth = maxf(local_checkpoint_depth, checkpoint_depth)
		_on_local_concede(checkpoint_depth, survival_time, true)
	else:
		var time_str: String = ui.format_time(survival_time)
		ui.show_finish_announcement("%s [%s] is out (0 team lives, %dm cp, %s)" % [player_name, TEAM_NAMES[team % 2], int(checkpoint_depth), time_str], Color(1.0, 0.52, 0.46, 1.0))

func _on_team_eliminated(team: int, checkpoint_depth: float, survival_time: float) -> void:
	if not race_active or not _is_team_rush():
		return
	var time_str: String = ui.format_time(survival_time)
	ui.show_finish_announcement("Team %s eliminated at %dm checkpoint (survived %s)" % [TEAM_NAMES[team % 2], int(checkpoint_depth), time_str], Color(1.0, 0.46, 0.42, 1.0))
	if showing_results:
		_refresh_results()

func _on_player_finished_announce(_peer_id: int, player_name: String, place: int, finish_time: float, team: int) -> void:
	if not race_active:
		return
	var time_str: String = ui.format_time(finish_time)
	var place_str: String = ui.ordinal(place)
	var msg: String
	var col := Color(1.0, 0.88, 0.55, 1.0)
	if _is_team_rush():
		col = TEAM_COLORS[team % 2]
		var tinfo: Dictionary = net.team_finished.get(team % 2, {})
		var tplace := int(tinfo.get("place", place))
		if tplace == 1 and String(tinfo.get("name", player_name)) == player_name:
			msg = "Team %s WINS! %s reached the bottom in %s" % [TEAM_NAMES[team % 2], player_name, time_str]
		elif String(tinfo.get("name", player_name)) == player_name:
			msg = "Team %s finished %s! (%s in %s)" % [TEAM_NAMES[team % 2], ui.ordinal(tplace), player_name, time_str]
		else:
			msg = "%s [%s] reached the bottom in %s" % [player_name, TEAM_NAMES[team % 2], time_str]
	elif race_team_mode:
		col = TEAM_COLORS[team % 2]
		var bonus := " (+50 tiebreaker)" if place == 1 else ""
		msg = "%s [%s] finished %s in %s%s" % [player_name, TEAM_NAMES[team % 2], place_str, time_str, bonus]
	else:
		msg = "%s finished %s in %s" % [player_name, place_str, time_str]
	ui.show_finish_announcement(msg, col)

func _on_player_conceded_announce(_peer_id: int, player_name: String, checkpoint_depth: float, survival_time: float, team: int) -> void:
	if not race_active:
		return
	var time_str: String = ui.format_time(survival_time)
	var tag := (" [%s]" % TEAM_NAMES[team % 2]) if race_team_mode else ""
	var msg := "%s%s ran out of lives at %dm checkpoint (survived %s)" % [player_name, tag, int(checkpoint_depth), time_str]
	ui.show_finish_announcement(msg, Color(1.0, 0.48, 0.44, 1.0))

func _set_results_backdrop_camera(pos: Vector3, yaw: float) -> void:
	var world := get_tree().current_scene
	if world == null or world.name != "AshRaceWorld":
		return
	if Game.climber and is_instance_valid(Game.climber):
		var cam_node := _find_camera3d(Game.climber)
		if cam_node != null:
			cam_node.current = false
	_clear_spectate_camera()
	spectate_camera = Camera3D.new()
	spectate_camera.name = "AshRaceSpectatorCamera"
	spectate_camera.far = 4500.0
	spectate_camera.fov = 80.0
	world.add_child(spectate_camera)
	spectate_camera.global_position = pos
	spectate_yaw = yaw
	spectate_pitch = -0.35
	spectate_camera.rotation = Vector3(spectate_pitch, spectate_yaw, 0.0)
	spectate_camera.current = true
	var spec_light := OmniLight3D.new()
	spec_light.name = "SpectateFillLight"
	spec_light.light_color = Color(0.92, 0.88, 0.82)
	spec_light.light_energy = 0.25
	spec_light.omni_range = 55.0
	spec_light.omni_attenuation = 0.85
	spec_light.shadow_enabled = false
	spec_light.visibility_changed.connect(func():
		if is_instance_valid(spec_light) and spec_light.is_inside_tree() and not spec_light.visible:
			spec_light.visible = true
	)
	spectate_camera.add_child(spec_light)

func _on_local_finish() -> void:
	if local_finished or local_conceded or countdown > 0.0 or local_role != "climber" or local_forfeited:
		return
	local_finished = true
	showing_results = false
	local_finish_time = race_time
	var start_pos := Vector3(0.0, -100.0, 0.0)
	var start_yaw := 0.0
	var climber = Game.climber
	if climber and is_instance_valid(climber):
		_spectate_origin_pos = climber.global_position
		_spectate_origin_yaw = climber.global_rotation.y
		_has_spectate_origin = true
		start_pos = _spectate_origin_pos + Vector3(0.0, 5.0, 0.0)
		start_yaw = _spectate_origin_yaw
	_play_ember_pickup_sound()
	if practice_run or not net.connected:
		net.standings = [{"id": 1, "name": net.local_name(), "time": local_finish_time, "team": local_team}]
		_on_player_finished_announce(1, net.local_name(), 1, local_finish_time, local_team)
	else:
		net.report_finish(local_finish_time)
	_enter_spectate_mode(start_pos, start_yaw)
	if not _is_team_rush() and net.steam_available:
		var finished_ch := _match_active_challenge(race_seed, race_difficulty, race_length)
		if not finished_ch.is_empty():
			var score_ms := maxi(1, int(round(local_finish_time * 1000.0)))
			var bname := String(finished_ch["board_name"])
			_pending_pb_upload = {
				"board_name": bname,
				"label": String(finished_ch["label"]),
				"period": String(finished_ch["period"]),
				"score_ms": score_ms,
			}
			_log("Checking current PB for %s (%s) before upload prompt" % [String(finished_ch["label"]), bname])
			net.fetch_user_pb(bname)

func _on_local_concede(override_cp_depth: float = -1.0, override_time: float = -1.0, from_team_rush_elim: bool = false) -> void:
	if local_conceded or local_finished or local_forfeited or local_role != "climber":
		return
	local_conceded = true
	local_concede_time = override_time if override_time >= 0.0 else race_time
	local_concede_checkpoint = override_cp_depth if override_cp_depth >= 0.0 else local_checkpoint_depth
	showing_results = false
	var start_pos := Vector3(0.0, -100.0, 0.0)
	var start_yaw := 0.0
	var climber = Game.climber
	if climber and is_instance_valid(climber):
		_spectate_origin_pos = climber.global_position
		_spectate_origin_yaw = climber.global_rotation.y
		_has_spectate_origin = true
		start_pos = _spectate_origin_pos + Vector3(0.0, 5.0, 0.0)
		start_yaw = _spectate_origin_yaw
		if climber.hud:
			climber.hud.unset_to_black()
	var world := get_tree().current_scene
	if world and world.get("last_checkpoint") != null:
		start_pos = Vector3(world.last_checkpoint) + Vector3(0.0, 5.0, 0.0)
	if not from_team_rush_elim:
		if practice_run or not net.connected:
			net.conceded[1] = {
				"name": net.local_name(),
				"checkpoint_depth": local_concede_checkpoint,
				"time": local_concede_time,
				"team": local_team,
			}
			_on_player_conceded_announce(1, net.local_name(), local_concede_checkpoint, local_concede_time, local_team)
		else:
			net.report_concede(local_concede_checkpoint, local_concede_time)
	_enter_spectate_mode(start_pos, start_yaw)

func _refresh_results() -> void:
	if not race_active or not showing_results:
		return
	var ranking := _compute_live_rankings()
	var racers: Array = ranking["racers"]
	var heading := "OUT OF LIVES" if local_conceded else ("TEAM RUSH RESULTS" if _is_team_rush() else "RACE FINISHED")
	var lines: PackedStringArray = []
	if local_conceded:
		if _is_team_rush():
			lines.append("No team lives remained (0/%d) - eliminated at %dm checkpoint (%s)." % [
				race_lives, int(local_concede_checkpoint), ui.format_time(local_concede_time)
			])
		else:
			lines.append("You ran out of lives (%d/%d) and conceded at the %dm checkpoint (survived %s)." % [
				deaths, race_lives, int(local_concede_checkpoint), ui.format_time(local_concede_time)
			])
	elif local_finished:
		lines.append("You reached the bottom goal in %s!" % ui.format_time(local_finish_time))
	else:
		lines.append("Race standings")
	if _is_team_rush():
		var tr: Dictionary = ranking["team_rush"]
		var ranked_teams: Array = tr.get("ranked", [])
		var tie_surv := bool(tr.get("tie_by_survival", false))
		for ti in ranked_teams.size():
			var tinfo: Dictionary = ranked_teams[ti]
			if int(tinfo["climber_count"]) <= 0:
				continue
			var tstatus := ""
			if bool(tinfo["finished"]):
				tstatus = "FINISHED %s (by %s)" % [ui.format_time(float(tinfo["finish_time"])), String(tinfo["finisher_name"])]
			elif bool(tinfo["eliminated"]):
				var tie_note := " - won on survival time" if (tie_surv and ti == 0) else ""
				tstatus = "OUT @ %dm cp (survived %s)%s" % [int(float(tinfo["checkpoint_depth"])), ui.format_time(float(tinfo["survival_time"])), tie_note]
			else:
				tstatus = "climbing %dm (cp %dm)" % [int(float(tinfo["best_depth"])), int(float(tinfo["checkpoint_depth"]))]
			lines.append("#%d Team %s   %s" % [ti + 1, String(tinfo["name"]), tstatus])
	elif race_mode == 1:
		var ts: Array = ranking["team_scores"]
		lines.append("Team Ember: %d pts  |  Team Ash: %d pts" % [int(ts[0]), int(ts[1])])
	if racers.is_empty():
		lines.append("Waiting for the other climbers...")
	for i in racers.size():
		var r: Dictionary = racers[i]
		var tag := (" [%s]" % TEAM_NAMES[int(r["team"]) % 2]) if race_team_mode else ""
		var status_str := ""
		if bool(r["finished"]):
			status_str = "FINISHED %s" % ui.format_time(float(r["time"]))
		elif bool(r["conceded"]):
			status_str = "OUT @ %dm cp (survived %s)" % [int(float(r["checkpoint_depth"])), ui.format_time(float(r["concede_time"]))]
		elif bool(r["forfeited"]):
			status_str = "FORFEIT (%dm)" % int(float(r["depth"]))
		else:
			status_str = "climbing %dm (cp %dm)" % [int(float(r["depth"])), int(float(r["checkpoint_depth"]))]
		var pts_str := ("  +%d" % int(r["points"])) if race_mode == 1 else ""
		lines.append("%d. %s%s   %s%s" % [i + 1, String(r["name"]), tag, status_str, pts_str])
	var in_lobby := (not practice_run) and bool(net.connected)
	ui.show_results("\n".join(lines), heading, in_lobby)

func _zero_climber_momentum(climber: Node3D) -> void:
	if climber == null or not is_instance_valid(climber):
		return
	if climber is CharacterBody3D:
		climber.velocity = Vector3.ZERO
	if climber.get("LastVelocity") != null:
		climber.set("LastVelocity", Vector3.ZERO)
	if climber.get("AirVelocity") != null:
		climber.set("AirVelocity", Vector3.ZERO)
	if climber.get("physics_process_velocity_last_frame") != null:
		climber.set("physics_process_velocity_last_frame", Vector3.ZERO)
	if climber.get("additional_velocity_next_frame") != null:
		climber.set("additional_velocity_next_frame", Vector3.ZERO)
	if climber.get("last_y_velocity_on_last_processed_move_result") != null:
		climber.set("last_y_velocity_on_last_processed_move_result", 0.0)
	var rope := climber.get_node_or_null("Rope")
	if rope != null:
		for mname in ["detach", "release", "retract", "reset"]:
			if rope.has_method(mname):
				rope.call(mname)
				break

func _respawn() -> void:
	var climber = Game.climber
	var world = get_tree().current_scene
	if respawning or climber == null or world == null or local_finished or local_conceded or spectating or local_forfeited:
		return
	deaths += 1
	if _is_team_rush():
		net.report_team_death(local_team)
		if local_conceded:
			return
	elif race_lives > 0 and deaths >= race_lives:
		_on_local_concede()
		return
	respawning = true
	climber.set_physics_process(false)
	_zero_climber_momentum(climber)
	var pending_dest: Vector3 = world.last_checkpoint if world.get("last_checkpoint") != null else Vector3(0.0, 0.08, 0.0)
	if world.has_method("begin_respawn_centipede_grace"):
		world.begin_respawn_centipede_grace(pending_dest, 11.6, false)
	if climber.hud:
		climber.hud.set_to_black()
	await get_tree().create_timer(1.6).timeout
	if not is_instance_valid(climber) or get_tree().current_scene != world or spectating or local_forfeited or local_conceded or local_finished:
		respawning = false
		return
	climber.health = climber.healthMax
	climber.lethalDamageHandled = false
	_zero_climber_momentum(climber)
	if world.has_method("respawn_pickups"):
		world.respawn_pickups()
	var dest: Vector3 = world.last_checkpoint if world.get("last_checkpoint") != null else Vector3(0.0, 0.08, 0.0)
	if world.has_method("safe_stand_position"):
		dest = world.safe_stand_position(dest, climber)
	if world.has_method("begin_respawn_centipede_grace"):
		world.begin_respawn_centipede_grace(dest, 10.0, true)
	climber.global_position = dest
	if climber.has_method("teleport_to_location"):
		climber.teleport_to_location(dest)
	_zero_climber_momentum(climber)
	climber.set_physics_process(true)
	call_deferred("_zero_climber_momentum", climber)
	if climber.hud:
		climber.hud.unset_to_black()
	respawning = false

func _watch_race_scene() -> void:
	if not race_active:
		return
	var scene := get_tree().current_scene
	if scene == null:
		return
	if scene.name == "AshRaceWorld":
		race_scene_seen = true
		return
	if not race_scene_seen:
		return
	var path := String(scene.scene_file_path)
	if scene.name == "MainMenu" or path.ends_with("MainMenu.tscn") or scene.find_child("MainMenuUI", true, false):
		_end_race_session()
		return
	_begin_local_race(race_seed, race_difficulty, race_mode, race_lives)

func prepare_hot_reload() -> void:
	if net != null and is_instance_valid(net):
		if net.has_method("unbind_steam"):
			net.unbind_steam()
		else:
			net.leave()
	if ui != null and is_instance_valid(ui):
		ui.hide_all()
	_restore_menu_nodes()
	if menu_button != null and is_instance_valid(menu_button):
		menu_button.queue_free()
		menu_button = null
	if challenge_menu_button != null and is_instance_valid(challenge_menu_button):
		challenge_menu_button.queue_free()
		challenge_menu_button = null
	var scene := get_tree().current_scene
	if scene != null:
		var menu_ui := scene.find_child("MainMenuUI", true, false)
		if menu_ui != null:
			var ver_lbl := menu_ui.find_child("Version", true, false)
			if ver_lbl is Label and ver_lbl.has_meta("_ash_race_orig_text"):
				ver_lbl.text = String(ver_lbl.get_meta("_ash_race_orig_text"))
	if load_banner != null and is_instance_valid(load_banner):
		load_banner.queue_free()
		load_banner = null

func _end_race_session() -> void:
	race_active = false
	race_scene_seen = false
	local_finished = false
	local_forfeited = false
	local_conceded = false
	local_concede_time = 0.0
	local_concede_checkpoint = 0.0
	local_checkpoint_depth = 0.0
	spectating = false
	showing_results = false
	_pending_pb_upload.clear()
	_has_spectate_origin = false
	_spectate_origin_pos = Vector3.ZERO
	_spectate_origin_yaw = 0.0
	_cached_pause_ui = null
	_cached_hud_ref = null
	_cached_healed_lbl = null
	_cached_saved_lbl = null
	_cached_upper_right = null
	_cached_sandbox_box = null
	practice_run = false
	menu_button = null
	challenge_menu_button = null
	_clear_spectate_camera()
	_clear_ghosts()
	_player_colors.clear()
	_player_ui_colors.clear()
	_shuffled_palette.clear()
	_shuffled_ui_palette.clear()
	ui.hide_all()
	_restore_menu_nodes()
	if load_banner and is_instance_valid(load_banner):
		load_banner.queue_free()

func _invite_steam_friends() -> void:
	net.open_steam_invite_dialog()

func _disconnect_lobby_in_menu() -> void:
	net.leave()
	ui.set_seed_display(str(custom_seed_value) if has_custom_seed else "", true)
	_refresh_lobby_ui()

func _on_invite_joining() -> void:
	if race_active:
		if not leaving:
			leaving = true
			_reopen_lobby_on_menu = true
			call_deferred("_finish_return_to_lobby")
		return
	var scene := get_tree().current_scene
	if scene != null:
		var menu_ui := scene.find_child("MainMenuUI", true, false)
		if menu_ui != null:
			if not ui.menu_open():
				_open_lobby_menu(menu_ui)
			else:
				_refresh_lobby_ui()
			return
	_reopen_lobby_on_menu = true

func _return_to_lobby() -> void:
	if leaving:
		return
	if practice_run or not net.connected:
		_leave()
		return
	leaving = true
	_reopen_lobby_on_menu = true
	call_deferred("_finish_return_to_lobby")

func _finish_return_to_lobby() -> void:
	get_tree().paused = false
	_end_race_session()
	ui.hide_all()
	if Game:
		Game.active_run = false
		Game.in_main_menu = true
		Game.in_sandbox_mode = false
		if Game.has_method("on_new_loaded_level"):
			Game.on_new_loaded_level()
	var loader := get_node_or_null("/root/SceneLoader")
	if loader and loader.has_method("load_scene"):
		loader.load_scene(_go_to_main_menu)
	else:
		_go_to_main_menu()

func _leave() -> void:
	if leaving:
		return
	leaving = true
	_reopen_lobby_on_menu = false
	call_deferred("_finish_leave")

func _finish_leave() -> void:
	get_tree().paused = false
	_end_race_session()
	net.leave()
	ui.hide_all()
	if Game:
		Game.active_run = false
		Game.in_main_menu = true
		Game.in_sandbox_mode = false
		if Game.has_method("on_new_loaded_level"):
			Game.on_new_loaded_level()
	var loader := get_node_or_null("/root/SceneLoader")
	if loader and loader.has_method("load_scene"):
		loader.load_scene(_go_to_main_menu)
	else:
		_go_to_main_menu()

func _go_to_main_menu() -> void:
	leaving = false
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _close_results() -> void:
	_leave()

func _on_net_error(message: String) -> void:
	_log(message)
	ui.show_menu(message, "Check the code, the host IP, and that every climber is on Ash Race.")

func _new_seed() -> int:
	return randi_range(100000, 99999999)

func _new_code() -> String:
	var code := ""
	for i in 5:
		code += CODE_ALPHABET[randi() % CODE_ALPHABET.length()]
	return code

func _log(message: String) -> void:
	print("[AshRace] %s" % message)
	var path := MOD_DIR + "ash_race.log"
	var file := FileAccess.open(path, FileAccess.READ_WRITE)
	if file == null:
		file = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return
	file.seek_end()
	file.store_line(message)
	file.close()

func _compute_mod_checksum(dir_override: String = "") -> String:
	var base_dir := dir_override if dir_override != "" else MOD_DIR
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	var script_files: Array[String] = [
		"race_blocks.gd",
		"race_gen.gd",
		"race_main.gd",
		"race_net.gd",
		"race_ui.gd",
		"race_world.gd",
	]
	for fname in script_files:
		var p: String = base_dir + fname
		var content := ""
		if FileAccess.file_exists(p):
			content = FileAccess.get_file_as_string(p).replace("\r\n", "\n")
		ctx.update((fname + "\n" + content + "\n").to_utf8_buffer())
	return ctx.finish().hex_encode().substr(0, 8)

func _is_leap_year(year: int) -> bool:
	return (year % 4 == 0 and year % 100 != 0) or (year % 400 == 0)

func _day_of_year(year: int, month: int, day: int) -> int:
	var mdays := [31, 29 if _is_leap_year(year) else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	var doy := day
	for m in range(month - 1):
		doy += int(mdays[m])
	return doy

func _iso_week_key(dt: Dictionary) -> String:
	var year := int(dt.get("year", 2026))
	var month := int(dt.get("month", 1))
	var day := int(dt.get("day", 1))
	# Godot Time weekday: 0=Sunday, 1=Monday .. 6=Saturday -> ISO 1=Monday .. 7=Sunday
	var raw_wd := int(dt.get("weekday", 1))
	var iso_wd := 7 if raw_wd == 0 else raw_wd
	var doy := _day_of_year(year, month, day)
	var week := int(floor(float(doy - iso_wd + 10) / 7.0))
	var iso_year := year
	if week < 1:
		iso_year = year - 1
		var prev_last_doy := 366 if _is_leap_year(iso_year) else 365
		var prev_dec31_wd := ((iso_wd - doy) % 7 + 7) % 7
		if prev_dec31_wd == 0:
			prev_dec31_wd = 7
		week = int(floor(float(prev_last_doy - prev_dec31_wd + 10) / 7.0))
	elif week == 53:
		var this_last_doy := 366 if _is_leap_year(year) else 365
		var dec31_wd := ((iso_wd + (this_last_doy - doy) - 1) % 7) + 1
		if dec31_wd < 4:
			iso_year = year + 1
			week = 1
	return "%04d-W%02d" % [iso_year, week]

func _get_challenge_spec(kind: String, dt_override: Dictionary = {}, period_offset: int = 0) -> Dictionary:
	var dt := dt_override if not dt_override.is_empty() else Time.get_datetime_dict_from_system(true)
	var eff_offset := mini(0, period_offset)
	if eff_offset < 0:
		if kind == "monthly":
			var total_months: int = int(dt.get("year", 2026)) * 12 + (int(dt.get("month", 1)) - 1) + eff_offset
			var ny: int = int(floor(float(total_months) / 12.0))
			var nm: int = ((total_months % 12) + 12) % 12 + 1
			dt = {"year": ny, "month": nm, "day": 1, "weekday": 1}
		else:
			var step_days := 7 if kind == "weekly" else 1
			var base_unix: int = Time.get_unix_time_from_datetime_dict({
				"year": int(dt.get("year", 2026)),
				"month": int(dt.get("month", 1)),
				"day": int(dt.get("day", 1)),
				"hour": 12,
				"minute": 0,
				"second": 0,
			})
			dt = Time.get_datetime_dict_from_unix_time(base_unix + eff_offset * step_days * 86400)
	var year := int(dt.get("year", 2026))
	var month := int(dt.get("month", 1))
	var day := int(dt.get("day", 1))
	var period := ""
	var diff_id := 1
	var len_id := 1
	var label := "Climb of the Day"
	match kind:
		"weekly":
			period = _iso_week_key(dt)
			diff_id = 2
			len_id = 2
			label = "Climb of the Week"
		"monthly":
			period = "%04d-%02d" % [year, month]
			diff_id = 0
			len_id = 0
			label = "Climb of the Month"
		_:
			kind = "daily"
			period = "%04d-%02d-%02d" % [year, month, day]
			diff_id = 1
			len_id = 1
			label = "Climb of the Day"
	var chash := mod_checksum if mod_checksum != "" else "00000000"
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(("ash_race:%s:%s" % [kind, period]).to_utf8_buffer())
	var digest: PackedByteArray = ctx.finish()
	var raw_u32: int = (int(digest[0]) << 24) | (int(digest[1]) << 16) | (int(digest[2]) << 8) | int(digest[3])
	var seed_val: int = (abs(raw_u32) % 9000000) + 100000
	var board_name := "ash_race_%s_%s_%s" % [kind, period, chash]
	return {
		"kind": kind,
		"label": label,
		"period": period,
		"difficulty": diff_id,
		"length": len_id,
		"lives": 0,
		"mode": 0,
		"seed": seed_val,
		"hash": chash,
		"board_name": board_name,
	}

func _match_active_challenge(seed_val: int, diff_val: int, len_val: int, dt_override: Dictionary = {}) -> Dictionary:
	for k in ["daily", "weekly", "monthly"]:
		var spec := _get_challenge_spec(k, dt_override)
		if int(spec["seed"]) == seed_val and int(spec["difficulty"]) == diff_val and int(spec["length"]) == len_val:
			return spec
	return {}

func _apply_challenge_preset(kind: String) -> void:
	if net.connected and not net.is_host:
		_on_net_error("Only the host can select a Climb preset.")
		return
	var spec := _get_challenge_spec(kind)
	race_difficulty = int(spec["difficulty"])
	race_length = int(spec["length"])
	race_seed = int(spec["seed"])
	has_custom_seed = true
	custom_seed_value = race_seed
	ui.set_difficulty(race_difficulty)
	ui.set_length(race_length)
	ui.set_seed_display(str(race_seed), true)
	if net.connected:
		net.set_lobby_rules(race_seed, race_difficulty, net.game_mode, net.lives_limit, race_length)
	_refresh_lobby_ui()

func _open_challenge_menu(host: Node = null) -> void:
	if host == null:
		host = get_tree().current_scene.find_child("MainMenuUI", true, false)
	if host == null:
		host = get_tree().current_scene
	_challenge_offset = 0
	_show_submenu(host)
	ui.show_challenge_menu()
	_refresh_challenge_ui(true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_challenge_tab_selected(kind: String) -> void:
	_challenge_tab = kind
	_challenge_offset = 0
	_refresh_challenge_ui(true)

func _on_challenge_period_step(delta: int) -> void:
	var next_off := mini(0, _challenge_offset + delta)
	if next_off == _challenge_offset:
		return
	_challenge_offset = next_off
	_refresh_challenge_ui(true)

func _on_challenge_scope_selected(scope: String) -> void:
	_challenge_scope = scope
	_refresh_challenge_ui(true)

func _on_challenge_refresh() -> void:
	_refresh_challenge_ui(true)

func _on_challenge_quick_start(kind: String) -> void:
	var spec := _get_challenge_spec(kind, {}, _challenge_offset)
	practice_run = true
	race_difficulty = int(spec["difficulty"])
	race_length = int(spec["length"])
	race_mode = 0
	race_team_mode = false
	race_lives = 0
	race_seed = int(spec["seed"])
	has_custom_seed = true
	custom_seed_value = race_seed
	_begin_local_race(race_seed, race_difficulty, 0, 0, race_length)

func _refresh_challenge_ui(fetch_remote: bool = false) -> void:
	var spec := _get_challenge_spec(_challenge_tab, {}, _challenge_offset)
	var bname := String(spec["board_name"])
	var diff_str: String = gen.difficulty_name(int(spec["difficulty"]))
	var len_m: int = int(gen.length_depth(int(spec["length"])))
	var arch_tag := " (Archived)" if _challenge_offset < 0 else ""
	var meta_text := "%s%s  •  %s %dm  •  Seed %d  •  %s" % [
		String(spec["period"]), arch_tag, diff_str, len_m, int(spec["seed"]), String(spec["hash"])
	]
	if fetch_remote:
		_challenge_status[bname] = "Loading Steam leaderboard..."
		net.fetch_leaderboard(bname, _challenge_scope, _challenge_offset == 0)
	var entries: Array = _challenge_entries.get(bname, [])
	var status_text: String = String(_challenge_status.get(bname, ""))
	ui.update_challenge_menu(_challenge_tab, _challenge_scope, meta_text, status_text, entries, _challenge_offset < 0, _challenge_offset < 0)

func _on_leaderboard_loaded(board_name: String, entries: Array, status_text: String) -> void:
	_challenge_entries[board_name] = entries
	var my_pb := ""
	for e in entries:
		if bool(e.get("local", false)):
			my_pb = "Your PB: #%d — %s" % [int(e.get("rank", 0)), ui.format_time(float(int(e.get("score_ms", 0))) / 1000.0)]
			break
	if my_pb != "":
		_challenge_status[board_name] = my_pb
	elif status_text != "":
		_challenge_status[board_name] = status_text
	else:
		_challenge_status[board_name] = "%d climbers ranked" % entries.size()
	if ui.challenge_menu_open():
		var cur_spec := _get_challenge_spec(_challenge_tab, {}, _challenge_offset)
		if String(cur_spec["board_name"]) == board_name:
			_refresh_challenge_ui(false)

func _on_leaderboard_user_pb_loaded(board_name: String, has_pb: bool, pb_ms: int, _global_rank: int) -> void:
	if _pending_pb_upload.is_empty() or String(_pending_pb_upload.get("board_name", "")) != board_name:
		return
	var new_ms: int = int(_pending_pb_upload.get("score_ms", 0))
	if has_pb and pb_ms > 0 and new_ms >= pb_ms:
		_log("Did not beat existing PB (%dms vs %dms) for %s; skipping upload prompt" % [new_ms, pb_ms, board_name])
		_pending_pb_upload.clear()
		return
	var ch_label: String = String(_pending_pb_upload.get("label", "Climb Challenge"))
	var ch_period: String = String(_pending_pb_upload.get("period", ""))
	var new_str: String = ui.format_time(float(new_ms) / 1000.0)
	var prev_line := ("Previous PB: %s" % ui.format_time(float(pb_ms) / 1000.0)) if (has_pb and pb_ms > 0) else "No previous PB recorded"
	var body_txt := "%s (%s)\nNew time: %s\n%s\n\nWould you like to upload your new personal best to the leaderboards?" % [ch_label, ch_period, new_str, prev_line]
	if Game:
		Game.in_main_menu = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ui.show_pb_upload_prompt("NEW PERSONAL BEST!", body_txt)

func _on_pb_upload_confirmed() -> void:
	ui.hide_pb_upload_prompt()
	if Game:
		Game.in_main_menu = false
	if not _is_pause_menu_open():
		get_tree().paused = false
	if not _pending_pb_upload.is_empty():
		var bname: String = String(_pending_pb_upload.get("board_name", ""))
		var score_ms: int = int(_pending_pb_upload.get("score_ms", 0))
		var ch_label: String = String(_pending_pb_upload.get("label", "Leaderboard"))
		_pending_pb_upload.clear()
		_log("Player confirmed upload of %s time %dms to %s" % [ch_label, score_ms, bname])
		net.submit_leaderboard_score(bname, score_ms)
	if spectating and not get_tree().paused and not _is_pause_menu_open():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif showing_results:
		ui.call_deferred("focus_results_default")

func _on_pb_upload_declined() -> void:
	ui.hide_pb_upload_prompt()
	if Game:
		Game.in_main_menu = false
	if not _is_pause_menu_open():
		get_tree().paused = false
	if not _pending_pb_upload.is_empty():
		_log("Player declined leaderboard upload for %s" % String(_pending_pb_upload.get("board_name", "")))
		_pending_pb_upload.clear()
	if spectating and not get_tree().paused and not _is_pause_menu_open():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif showing_results:
		ui.call_deferred("focus_results_default")

func _on_leaderboard_submitted(board_name: String, success: bool, score_ms: int, global_rank: int, score_changed: bool) -> void:
	var label := "Leaderboard"
	for k in ["daily", "weekly", "monthly"]:
		var sp := _get_challenge_spec(k)
		if String(sp["board_name"]) == board_name:
			label = String(sp["label"])
			break
	if success:
		var msg := ""
		if score_changed and global_rank > 0:
			msg = "%s NEW PB! Rank #%d (%s)" % [label, global_rank, ui.format_time(float(score_ms) / 1000.0)]
		elif global_rank > 0:
			msg = "%s submitted — Best Rank #%d" % [label, global_rank]
		else:
			msg = "%s time submitted!" % label
		_log(msg)
		ui.show_toast(msg, Color(1.0, 0.90, 0.48, 1.0))
	else:
		_log("Could not upload %s score to Steam (%s)" % [label, board_name])
