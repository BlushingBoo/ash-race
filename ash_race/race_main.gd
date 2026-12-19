extends Node

const MOD_DIR := "user://ash_race/"
const CODE_ALPHABET := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"

var gen
var net
var ui
var world_script

var menu_button: Button
var pause_button: Button
var leave_banner: CanvasLayer
var menu_host: Node
var hidden_menu_nodes: Array[CanvasItem] = []
var load_banner: CanvasLayer
var leaving := false
var mod_ready := false
var race_active := false
var race_scene_seen := false
var practice_run := false
var race_seed := 1
var race_difficulty := 1
var race_time := 0.0
var countdown := 0.0
var local_finished := false
var local_finish_time := 0.0
var deaths := 0
var respawning := false
var sync_accum := 0.0
var ghosts: Dictionary = {}
var log_lines: PackedStringArray = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var gen_script = load(MOD_DIR + "race_gen.gd")
	world_script = load(MOD_DIR + "race_world.gd")
	var net_script = load(MOD_DIR + "race_net.gd")
	var ui_script = load(MOD_DIR + "race_ui.gd")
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
	net.race_started.connect(_on_race_started)
	net.standings_updated.connect(_refresh_results)
	net.net_error.connect(_on_net_error)
	net.peer_left.connect(_drop_ghost)
	mod_ready = true
	_log("Ash Race loaded for Idols of Ash %s" % ProjectSettings.get_setting("application/config/version"))
	_show_banner("Ash Race loaded. Open it from the pause menu or the main menu.")
	call_deferred("_bind_steam_when_ready")

func _connect_ui() -> void:
	ui.host_steam.connect(_host_steam)
	ui.join_steam.connect(_join_steam)
	ui.host_direct.connect(_host_direct)
	ui.join_direct.connect(_join_direct)
	ui.practice.connect(_start_practice)
	ui.reroll.connect(_reroll)
	ui.cycle_difficulty.connect(_cycle_difficulty)
	ui.start_race.connect(_start_lobby_race)
	ui.leave_lobby.connect(_leave)
	ui.close_results.connect(_close_results)
	ui.back_requested.connect(_close_submenu)

func _bind_steam_when_ready() -> void:
	for i in 90:
		if Game and Game.steam_api:
			net.bind_steam(Game.steam_api)
			_log("Steam networking ready")
			return
		await get_tree().process_frame
	_log("Steam is not active. Direct lobbies are still available.")

func _process(delta: float) -> void:
	if not mod_ready:
		return
	net.pump()
	_ensure_menu_button()
	_ensure_pause_button()
	_watch_race_scene()
	if ui.menu_open() and not race_active:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if local_finished:
		_release_menu_input()
	if not race_active:
		return
	_update_race(delta)

func _ensure_menu_button() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var menu_ui := scene.find_child("MainMenuUI", true, false)
	if menu_ui == null:
		return
	if race_active:
		_end_race_session()
	var existing := menu_ui.find_child("AshRaceButton", true, false)
	if existing is Button and is_instance_valid(existing):
		menu_button = existing
		if menu_button.get_parent() != menu_ui:
			menu_button.reparent(menu_ui)
	else:
		menu_button = Button.new()
		menu_button.name = "AshRaceButton"
		menu_button.text = "ASH RACE"
		menu_button.focus_mode = Control.FOCUS_ALL
		menu_button.mouse_filter = Control.MOUSE_FILTER_STOP
		var begin := menu_ui.find_child("Begin", true, false)
		if begin is Button:
			menu_button.theme = begin.theme
			var font_size: int = begin.get_theme_font_size("font_size")
			if font_size > 0:
				menu_button.add_theme_font_size_override("font_size", font_size)
		menu_button.pressed.connect(_open_lobby_menu)
		menu_ui.add_child(menu_button)
		_log("Added Ash Race to the main menu")
	var quit_button := menu_ui.find_child("Quit", true, false)
	menu_button.set_anchors_preset(Control.PRESET_TOP_LEFT)
	menu_button.size = Vector2(156, 28)
	if quit_button is Control:
		var quit_rect: Rect2 = quit_button.get_global_rect()
		menu_button.global_position = Vector2(quit_rect.position.x + quit_rect.size.x * 0.5 - 78.0, quit_rect.end.y + 8.0)
	else:
		var view := menu_ui.get_viewport().get_visible_rect().size
		menu_button.position = Vector2(view.x * 0.5 - 78.0, view.y * 0.5 + 150.0)
	var list := menu_ui.find_child("MainList", true, false)
	var list_visible := false
	if list is CanvasItem:
		list_visible = list.visible
	menu_button.visible = list_visible and not ui.menu_open()

func _ensure_pause_button() -> void:
	if ui and ui.menu_open():
		return
	var resume := get_tree().root.find_child("Resume", true, false)
	if resume == null or resume.get_parent() == null:
		pause_button = null
		return
	var box := resume.get_parent()
	var existing := box.find_child("AshRacePauseButton", false, false)
	if race_active:
		if existing:
			existing.queue_free()
		pause_button = null
		if leave_banner and is_instance_valid(leave_banner):
			leave_banner.queue_free()
			leave_banner = null
		return
	if existing is Button:
		pause_button = existing
		pause_button.text = "ASH RACE"
		return
	pause_button = Button.new()
	pause_button.name = "AshRacePauseButton"
	pause_button.text = "ASH RACE"
	if resume is Button:
		pause_button.theme = resume.theme
		pause_button.add_theme_font_size_override("font_size", 20)
	pause_button.pressed.connect(_open_from_pause)
	box.add_child(pause_button)
	if resume:
		box.move_child(pause_button, resume.get_index() + 1)
	_log("Added Ash Race to the pause menu")

func _find_pause_menu() -> Node:
	var pause := get_tree().root.find_child("PauseMenuUi", true, false)
	if pause:
		return pause
	var resume := get_tree().root.find_child("Resume", true, false)
	if resume and resume.get_parent() and resume.get_parent().get_parent():
		return resume.get_parent().get_parent()
	return null

func _open_from_pause() -> void:
	var pause := _find_pause_menu()
	if pause == null:
		return
	_open_lobby_menu(pause)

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
	ui.show_menu("Ash Race", "Opening the lobby.")
	_refresh_lobby_ui()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _show_submenu(host: Node) -> void:
	_restore_menu_nodes()
	menu_host = host
	ui.attach_menu(ui.hud_root)
	ui.visible = true
	if host.name == "MainMenuUI" or host.find_child("MainList", true, false):
		var list := host.find_child("MainList", true, false)
		if list is CanvasItem:
			list.visible = false
			hidden_menu_nodes.append(list)
	elif host.find_child("VBoxContainer", true, false):
		var box := host.find_child("VBoxContainer", true, false)
		if box is CanvasItem:
			box.visible = false
			hidden_menu_nodes.append(box)
	ui.menu_panel.set_anchors_preset(Control.PRESET_CENTER)
	ui.menu_panel.offset_left = -150
	ui.menu_panel.offset_top = -150
	ui.menu_panel.offset_right = 150
	ui.menu_panel.offset_bottom = 150

func _close_submenu() -> void:
	ui.hide_all()
	_restore_menu_nodes()
	_ensure_menu_button()

func _restore_menu_nodes() -> void:
	for node in hidden_menu_nodes:
		if is_instance_valid(node):
			node.visible = true
	hidden_menu_nodes.clear()

func _release_menu_input() -> void:
	Game.request_pause_next_frame()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if ui.menu_panel.get_parent() != ui.hud_root:
		ui.attach_menu(ui.hud_root)
		ui.menu_panel.set_anchors_preset(Control.PRESET_CENTER)
		ui.menu_panel.offset_left = -160
		ui.menu_panel.offset_top = -120
		ui.menu_panel.offset_right = 160
		ui.menu_panel.offset_bottom = 120

func _refresh_lobby_ui() -> void:
	if race_active or not ui.menu_open():
		return
	var lines: PackedStringArray = []
	lines.append("Difficulty: %s" % gen.difficulty_name(race_difficulty if not net.connected else net.difficulty))
	lines.append("Seed: %d" % (race_seed if not net.connected else net.seed_value))
	if net.lobby_code != "":
		lines.append("Code: %s" % net.lobby_code)
	if net.players.is_empty():
		lines.append("No lobby yet. Host, join, or practice.")
	else:
		lines.append("Climbers:")
		for peer_id in net.players.keys():
			lines.append("  %s" % String(net.players[peer_id]))
	lines.append("Steam lobbies use a 5-letter code. Direct lobbies use the host IP and port 24567.")
	ui.show_menu(net.status, "\n".join(lines))

func _host_steam(difficulty: int) -> void:
	race_difficulty = difficulty
	race_seed = _new_seed()
	net.host_steam_lobby(_new_code(), race_seed, race_difficulty)

func _join_steam(code: String) -> void:
	if code.length() != 5:
		_on_net_error("Enter the 5-letter lobby code.")
		return
	net.join_steam_lobby(code)

func _host_direct() -> void:
	race_seed = _new_seed()
	net.seed_value = race_seed
	net.difficulty = race_difficulty
	net.host_direct()
	_refresh_lobby_ui()

func _join_direct(address: String) -> void:
	if address == "":
		_on_net_error("Enter the host IP address.")
		return
	net.join_direct(address)

func _cycle_difficulty() -> void:
	if net.connected and not net.is_host:
		_on_net_error("Only the host can change the difficulty.")
		return
	race_difficulty = (race_difficulty + 1) % 3
	ui.set_difficulty(race_difficulty)
	if net.connected:
		net.set_lobby_rules(net.seed_value, race_difficulty)
	_refresh_lobby_ui()

func _reroll() -> void:
	if net.connected and not net.is_host:
		_on_net_error("Only the host can reroll the seed.")
		return
	race_seed = _new_seed()
	if net.connected:
		net.set_lobby_rules(race_seed, net.difficulty)
	_refresh_lobby_ui()

func _start_practice(difficulty: int) -> void:
	practice_run = true
	race_difficulty = difficulty
	race_seed = _new_seed()
	_begin_local_race(race_seed, race_difficulty)

func _start_lobby_race() -> void:
	if not net.connected:
		_on_net_error("Host or join a lobby first.")
		return
	if not net.is_host:
		_on_net_error("Only the host can start the race.")
		return
	practice_run = false
	net.start_race()

func _on_race_started(seed_value: int, difficulty: int) -> void:
	practice_run = false
	_begin_local_race(seed_value, difficulty)

func _begin_local_race(seed_value: int, difficulty: int) -> void:
	race_seed = seed_value
	race_difficulty = difficulty
	race_active = true
	race_scene_seen = false
	local_finished = false
	local_finish_time = 0.0
	deaths = 0
	race_time = 0.0
	countdown = 3.0
	_clear_ghosts()
	_apply_balance(difficulty)
	var layout: Dictionary = gen.generate(seed_value, difficulty)
	var world: Node3D = world_script.new()
	world.build(layout)
	world.finished.connect(_on_local_finish)
	world.fell_out.connect(_respawn)
	world.checkpoint_reached.connect(_on_checkpoint)
	get_tree().change_scene_to_node(world)
	ui.hide_all()
	_restore_menu_nodes()
	Game.request_hide_mouse_next_frame()
	_log("Race start seed %d difficulty %s" % [seed_value, gen.difficulty_name(difficulty)])

func _apply_balance(difficulty: int) -> void:
	var source = Game.normal_balance_settings
	if difficulty >= 2:
		source = Game.nightmare_balance_settings
	var balance = source.duplicate()
	balance.disable_centipedes = difficulty == 0
	balance.additional_centipedes = 0
	Game.active_balance_settings = balance
	Game.active_sandbox_map_data = SandboxMapData.new().setup("ASH RACE", "res://scenes/FogLands.tscn", SandboxData.EDifficultyLevel.Normal)
	Game.in_sandbox_mode = true
	Game.in_foglands_scene = false
	Game.in_main_menu = false
	Game.active_run = true
	Game.active_run_time = 0.0
	Game.on_new_loaded_level()

func _update_race(delta: float) -> void:
	var climber = Game.climber
	if climber == null or not is_instance_valid(climber):
		return
	climber.prevent_player_death = true
	if climber.health <= 0.0 or climber.lethalDamageHandled:
		_respawn()
		return
	if respawning:
		return
	var world = get_tree().current_scene
	if world == null or world.name != "AshRaceWorld":
		return
	if countdown > 0.0:
		countdown -= delta
		climber.global_position = world.layout["spawn"]
		climber.velocity = Vector3.ZERO
		ui.show_hud(_hud_text("Hold  %0.1f" % max(countdown, 0.0)))
		if countdown <= 0.0 and world.has_method("arm_finish"):
			world.arm_finish()
		return

	if not local_finished:
		race_time += delta
	if respawning:
		return
	if climber.health <= 0.0 or climber.lethalDamageHandled:
		_respawn()
	if world and world.has_method("note_checkpoint"):
		world.note_checkpoint(climber.global_position)

	_sync_and_draw_ghosts(delta, climber)
	if local_finished:
		_refresh_results()
		_release_menu_input()
		return
	ui.show_hud(_hud_text(""))

func _hud_text(prefix: String) -> String:
	var climber = Game.climber
	var depth := 0.0
	if climber:
		depth = max(0.0, -climber.global_position.y)
	var place := _local_place()
	var line := "ASH RACE  %s  seed %d\n%0.2fs   depth %dm   place %s   falls %d" % [
		gen.difficulty_name(race_difficulty), race_seed, race_time, int(depth), place, deaths
	]
	if prefix != "":
		line += "\n" + prefix
	if local_finished:
		line += "\nFinished in %0.2fs" % local_finish_time
	return line

func _local_place() -> String:
	if net.standings.is_empty():
		return "-"
	var my_id := 1 if practice_run or not net.connected else multiplayer.get_unique_id()
	for i in net.standings.size():
		if int(net.standings[i]["id"]) == my_id:
			return str(i + 1)
	return str(net.standings.size() + 1)

func _sync_and_draw_ghosts(delta: float, climber: Node3D) -> void:
	if practice_run or not net.connected:
		return
	sync_accum += delta
	if sync_accum >= 0.08:
		sync_accum = 0.0
		net.send_state(climber.global_position, climber.global_rotation.y, -climber.global_position.y, local_finished, local_finish_time)
	for peer_id in net.remote_states.keys():
		var state: Dictionary = net.remote_states[peer_id]
		var ghost: Node3D = ghosts.get(peer_id)
		if ghost == null or not is_instance_valid(ghost):
			ghost = _make_ghost(String(state.get("name", "Climber")))
			ghosts[peer_id] = ghost
			get_tree().current_scene.add_child(ghost)
		ghost.global_position = ghost.global_position.lerp(state["position"], 0.35)
		ghost.rotation.y = float(state["yaw"])

func _make_ghost(player_name: String) -> Node3D:
	var root := Node3D.new()
	var mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.28
	capsule.height = 1.5
	mesh.mesh = capsule
	mesh.position.y = 0.75
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.75, 0.55, 0.32, 0.85)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material_override = mat
	root.add_child(mesh)
	var label := Label3D.new()
	label.text = player_name
	label.position = Vector3(0.0, 1.8, 0.0)
	label.font_size = 28
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	root.add_child(label)
	return root

func _drop_ghost(peer_id: int) -> void:
	var ghost = ghosts.get(peer_id)
	if ghost and is_instance_valid(ghost):
		ghost.queue_free()
	ghosts.erase(peer_id)

func _clear_ghosts() -> void:
	for peer_id in ghosts.keys():
		_drop_ghost(int(peer_id))
	ghosts.clear()

func _on_checkpoint(_stand: Vector3) -> void:
	var climber = Game.climber
	if climber and is_instance_valid(climber):
		if climber.has_method("heal"):
			climber.heal(climber.healthMax)
		climber.health = climber.healthMax
		climber.lethalDamageHandled = false
	var messages := get_node_or_null("/root/OnscreenMessage")
	if messages and messages.has_method("display"):
		messages.display("These ashes will remember you")

func _on_local_finish() -> void:
	if local_finished or countdown > 0.0:
		return
	local_finished = true
	local_finish_time = race_time
	if practice_run or not net.connected:
		net.standings = [{"id": 1, "name": net.local_name(), "time": local_finish_time}]
	else:
		net.report_finish(local_finish_time)
	_refresh_results()

func _refresh_results() -> void:
	if not race_active or not local_finished:
		return
	var lines: PackedStringArray = ["Race results"]
	if net.standings.is_empty():
		lines.append("Waiting for the other climbers...")
	for i in net.standings.size():
		var row: Dictionary = net.standings[i]
		lines.append("%d. %s   %0.2fs" % [i + 1, String(row["name"]), float(row["time"])])
	ui.show_results("\n".join(lines))

func _respawn() -> void:
	var climber = Game.climber
	var world = get_tree().current_scene
	if respawning or climber == null or world == null or local_finished:
		return
	respawning = true
	deaths += 1
	climber.velocity = Vector3.ZERO
	if climber.hud:
		climber.hud.set_to_black()
	await get_tree().create_timer(1.6).timeout
	if not is_instance_valid(climber) or get_tree().current_scene != world:
		respawning = false
		return
	climber.health = climber.healthMax
	climber.lethalDamageHandled = false
	climber.velocity = Vector3.ZERO
	var dest: Vector3 = world.last_checkpoint if world.get("last_checkpoint") != null else Vector3(0.0, 0.08, 0.0)
	if world.has_method("safe_stand_position"):
		dest = world.safe_stand_position(dest, climber)
	climber.global_position = dest
	if climber.has_method("teleport_to_location"):
		climber.teleport_to_location(dest)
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
	_begin_local_race(race_seed, race_difficulty)

func _end_race_session() -> void:
	race_active = false
	race_scene_seen = false
	local_finished = false
	practice_run = false
	menu_button = null
	ui.hide_all()
	_restore_menu_nodes()
	if load_banner and is_instance_valid(load_banner):
		load_banner.queue_free()

func _leave() -> void:
	if leaving:
		return
	leaving = true
	call_deferred("_finish_leave")

func _finish_leave() -> void:
	get_tree().paused = false
	_end_race_session()
	net.leave()
	ui.hide_all()
	if leave_banner and is_instance_valid(leave_banner):
		leave_banner.queue_free()
		leave_banner = null
	if pause_button and is_instance_valid(pause_button):
		pause_button.queue_free()
		pause_button = null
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
