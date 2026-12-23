extends Node

signal lobby_updated
signal invite_joining
signal race_started(seed_value: int, difficulty: int, game_mode: int, lives_limit: int, length_id: int)
signal standings_updated
signal player_finished(peer_id: int, player_name: String, place: int, finish_time: float, team: int)
signal player_conceded(peer_id: int, player_name: String, checkpoint_depth: float, survival_time: float, team: int)
signal team_checkpoint_advanced(team: int, cp_index: int, stand: Vector3, depth: float, player_name: String)
signal team_death_recorded(team: int, total_deaths: int, lives_limit: int, victim_name: String)
signal team_peer_eliminated(peer_id: int, player_name: String, team: int, checkpoint_depth: float, survival_time: float)
signal team_eliminated(team: int, checkpoint_depth: float, survival_time: float)
signal net_error(message: String)
signal peer_left(peer_id: int)
signal leaderboard_loaded(board_name: String, entries: Array, status_text: String)
signal leaderboard_user_pb_loaded(board_name: String, has_pb: bool, pb_ms: int, global_rank: int)
signal leaderboard_submitted(board_name: String, success: bool, score_ms: int, global_rank: int, score_changed: bool)

const DEFAULT_PORT := 24567
const MAX_PLAYERS := 12
const MODE_FFA := 0
const MODE_TEAMS := 1
const MODE_TEAM_RUSH := 2

var steam: Object = null
var steam_available := false
var using_steam := false
var lobby_id: int = 0
var lobby_code: String = ""
var is_host := false
var connected := false
var seed_value: int = 1
var difficulty: int = 1
var length_id: int = 1             # cave length preset, independent of climbing difficulty
var game_mode: int = MODE_FFA      # 0 = Free-For-All, 1 = Teams, 2 = Team Rush
var lives_limit: int = 0           # 0 = unlimited, 1..99 = out-of-lives elimination
var local_role: String = "climber" # "climber" or "spectator"
var local_team: int = 0            # 0 = Team Ember, 1 = Team Ash

var players: Dictionary = {}       # peer_id -> display name (kept for compatibility)
var player_meta: Dictionary = {}   # peer_id -> {"name": String, "role": String, "team": int}
var remote_states: Dictionary = {} # peer_id -> latest state dict
var standings: Array = []          # [{"id", "name", "time", "team"}]
var forfeited: Dictionary = {}     # peer_id -> float (depth at manual surrender)
var conceded: Dictionary = {}      # peer_id -> {"name", "checkpoint_depth", "time", "team"}
var team_checkpoints: Dictionary = {} # team -> {"index": int, "stand": Vector3, "depth": float, "by": String}
var team_deaths: Dictionary = {0: 0, 1: 0} # team -> shared deaths used in Team Rush
var team_conceded: Dictionary = {} # team -> {"checkpoint_depth": float, "time": float}
var team_finished: Dictionary = {} # team -> {"id": int, "name": String, "time": float, "place": int}
var mod_checksum: String = ""
var status: String = "Offline"

func is_team_mode() -> bool:
	return game_mode != MODE_FFA

func is_team_rush() -> bool:
	return game_mode == MODE_TEAM_RUSH

var _pending_code: String = ""
var _searching := false
var _announced_finishers: Dictionary = {}
var _announced_conceders: Dictionary = {}
var _host_race_time: float = 0.0
var _lb_handles: Dictionary = {}
var _lb_handle_to_name: Dictionary = {}
var _lb_queue: Array = []
var _lb_active: Dictionary = {}

func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func bind_steam(steam_api: Object) -> void:
	steam = steam_api
	steam_available = steam != null
	using_steam = steam_available
	if not steam_available:
		return
	if steam.has_signal("lobby_created") and not steam.lobby_created.is_connected(_on_lobby_created):
		steam.lobby_created.connect(_on_lobby_created)
	if steam.has_signal("lobby_joined") and not steam.lobby_joined.is_connected(_on_lobby_joined):
		steam.lobby_joined.connect(_on_lobby_joined)
	if steam.has_signal("lobby_match_list") and not steam.lobby_match_list.is_connected(_on_lobby_match_list):
		steam.lobby_match_list.connect(_on_lobby_match_list)
	if steam.has_signal("join_requested") and not steam.join_requested.is_connected(_on_join_requested):
		steam.join_requested.connect(_on_join_requested)
	if steam.has_signal("leaderboard_find_result") and not steam.leaderboard_find_result.is_connected(_on_leaderboard_find_result):
		steam.leaderboard_find_result.connect(_on_leaderboard_find_result)
	if steam.has_signal("leaderboard_scores_downloaded") and not steam.leaderboard_scores_downloaded.is_connected(_on_leaderboard_scores_downloaded):
		steam.leaderboard_scores_downloaded.connect(_on_leaderboard_scores_downloaded)
	if steam.has_signal("leaderboard_score_uploaded") and not steam.leaderboard_score_uploaded.is_connected(_on_leaderboard_score_uploaded):
		steam.leaderboard_score_uploaded.connect(_on_leaderboard_score_uploaded)
	_check_cmdline_lobby_invite()

func unbind_steam() -> void:
	leave()
	if steam == null:
		return
	if steam.has_signal("lobby_created") and steam.lobby_created.is_connected(_on_lobby_created):
		steam.lobby_created.disconnect(_on_lobby_created)
	if steam.has_signal("lobby_joined") and steam.lobby_joined.is_connected(_on_lobby_joined):
		steam.lobby_joined.disconnect(_on_lobby_joined)
	if steam.has_signal("lobby_match_list") and steam.lobby_match_list.is_connected(_on_lobby_match_list):
		steam.lobby_match_list.disconnect(_on_lobby_match_list)
	if steam.has_signal("join_requested") and steam.join_requested.is_connected(_on_join_requested):
		steam.join_requested.disconnect(_on_join_requested)
	if steam.has_signal("leaderboard_find_result") and steam.leaderboard_find_result.is_connected(_on_leaderboard_find_result):
		steam.leaderboard_find_result.disconnect(_on_leaderboard_find_result)
	if steam.has_signal("leaderboard_scores_downloaded") and steam.leaderboard_scores_downloaded.is_connected(_on_leaderboard_scores_downloaded):
		steam.leaderboard_scores_downloaded.disconnect(_on_leaderboard_scores_downloaded)
	if steam.has_signal("leaderboard_score_uploaded") and steam.leaderboard_score_uploaded.is_connected(_on_leaderboard_score_uploaded):
		steam.leaderboard_score_uploaded.disconnect(_on_leaderboard_score_uploaded)
	steam = null
	steam_available = false

func pump() -> void:
	if steam_available and steam and steam.has_method("run_callbacks"):
		steam.run_callbacks()

func _check_cmdline_lobby_invite() -> void:
	var args: PackedStringArray = OS.get_cmdline_args()
	for i in range(args.size() - 1):
		if args[i] == "+connect_lobby":
			var target_id := int(args[i + 1])
			if target_id > 0:
				call_deferred("join_steam_lobby_id", target_id)
			return

func _update_steam_rich_presence(active: bool) -> void:
	if not steam_available or steam == null:
		return
	if active and lobby_id != 0:
		if steam.has_method("setLobbyJoinable"):
			steam.setLobbyJoinable(lobby_id, true)
		if steam.has_method("setRichPresence"):
			steam.setRichPresence("connect", "+connect_lobby %d" % lobby_id)
			steam.setRichPresence("status", "Ash Race Lobby (%s)" % (lobby_code if lobby_code != "" else "Steam"))
	else:
		if steam.has_method("clearRichPresence"):
			steam.clearRichPresence()

func open_steam_invite_dialog() -> void:
	if not steam_available or steam == null or lobby_id == 0:
		net_error.emit("Open or join a Steam lobby first to invite friends.")
		return
	if steam.has_method("activateGameOverlayInviteDialog"):
		steam.activateGameOverlayInviteDialog(lobby_id)
	else:
		net_error.emit("Steam invite overlay is unavailable. Share lobby code %s instead." % lobby_code)

func _reset_lobby_state() -> void:
	players.clear()
	player_meta.clear()
	remote_states.clear()
	standings.clear()
	forfeited.clear()
	conceded.clear()
	team_checkpoints.clear()
	team_deaths = {0: 0, 1: 0}
	team_conceded.clear()
	team_finished.clear()
	_announced_finishers.clear()
	_announced_conceders.clear()

func join_steam_lobby_id(target_lobby_id: int) -> void:
	if not steam_available or steam == null:
		net_error.emit("Steam is not available to join that invite.")
		return
	if target_lobby_id <= 0:
		return
	if target_lobby_id == lobby_id and connected:
		invite_joining.emit()
		lobby_updated.emit()
		return
	if lobby_id != 0 and lobby_id != target_lobby_id:
		steam.leaveLobby(lobby_id)
	lobby_id = 0
	_close_peer()
	_reset_lobby_state()
	using_steam = true
	is_host = false
	connected = false
	_searching = false
	lobby_code = ""
	status = "Joining Steam invite..."
	invite_joining.emit()
	steam.joinLobby(target_lobby_id)
	lobby_updated.emit()

func _on_join_requested(target_lobby_id: int, _friend_steam_id: int) -> void:
	join_steam_lobby_id(target_lobby_id)

func set_local_profile(role: String, team: int) -> void:
	local_role = "spectator" if role == "spectator" else "climber"
	local_team = 1 if team == 1 else 0
	if connected:
		var my_id := multiplayer.get_unique_id()
		player_meta[my_id] = {"name": _local_name(), "role": local_role, "team": local_team}
		players[my_id] = _local_name()
		if is_host:
			rpc_roster.rpc(players, player_meta, seed_value, difficulty, game_mode, lives_limit, length_id)
		else:
			rpc_set_profile.rpc_id(1, local_role, local_team)
	lobby_updated.emit()

func host_steam_lobby(code: String, p_seed: int, p_difficulty: int, p_game_mode: int = MODE_FFA, p_lives: int = 0, p_length: int = 1) -> void:
	if not steam_available:
		net_error.emit("Steam is not available. Host a direct lobby instead.")
		return
	if lobby_id != 0:
		steam.leaveLobby(lobby_id)
		lobby_id = 0
	_close_peer()
	_reset_lobby_state()
	using_steam = true
	connected = false
	lobby_code = code
	seed_value = p_seed
	difficulty = p_difficulty
	length_id = _valid_length(p_length)
	game_mode = clampi(p_game_mode, MODE_FFA, MODE_TEAM_RUSH)
	lives_limit = clampi(p_lives, 0, 99)
	is_host = true
	status = "Creating Steam lobby %s" % code
	steam.createLobby(steam.LOBBY_TYPE_PUBLIC, MAX_PLAYERS)
	lobby_updated.emit()

func join_steam_lobby(code: String) -> void:
	if not steam_available:
		net_error.emit("Steam is not available. Join with the host IP instead.")
		return
	if lobby_id != 0:
		steam.leaveLobby(lobby_id)
		lobby_id = 0
	_close_peer()
	_reset_lobby_state()
	using_steam = true
	connected = false
	_pending_code = code.to_upper()
	_searching = true
	is_host = false
	status = "Looking for lobby %s" % _pending_code
	steam.addRequestLobbyListStringFilter("ash_code", _pending_code, 0)
	steam.requestLobbyList()
	lobby_updated.emit()

func host_direct(port: int = DEFAULT_PORT) -> void:
	if lobby_id != 0 and steam:
		steam.leaveLobby(lobby_id)
		lobby_id = 0
	_update_steam_rich_presence(false)
	_close_peer()
	_reset_lobby_state()
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(port, MAX_PLAYERS)
	if err != OK:
		net_error.emit("Could not host on port %d." % port)
		return
	multiplayer.multiplayer_peer = peer
	is_host = true
	connected = true
	using_steam = false
	lobby_code = "DIRECT"
	status = "Direct lobby open on port %d" % port
	_register_self()
	lobby_updated.emit()

func join_direct(address: String, port: int = DEFAULT_PORT) -> void:
	if lobby_id != 0 and steam:
		steam.leaveLobby(lobby_id)
		lobby_id = 0
	_update_steam_rich_presence(false)
	_close_peer()
	_reset_lobby_state()
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(address, port)
	if err != OK:
		net_error.emit("Could not reach %s:%d." % [address, port])
		return
	multiplayer.multiplayer_peer = peer
	is_host = false
	using_steam = false
	status = "Connecting to %s:%d" % [address, port]
	lobby_updated.emit()

func leave() -> void:
	if lobby_id != 0 and steam:
		steam.leaveLobby(lobby_id)
	lobby_id = 0
	lobby_code = ""
	_update_steam_rich_presence(false)
	_close_peer()
	_reset_lobby_state()
	connected = false
	is_host = false
	status = "Offline"
	lobby_updated.emit()

func set_lobby_rules(p_seed: int, p_difficulty: int, p_game_mode: int = game_mode, p_lives: int = lives_limit, p_length: int = -1) -> void:
	if not is_host:
		return
	seed_value = p_seed
	difficulty = p_difficulty
	game_mode = clampi(p_game_mode, MODE_FFA, MODE_TEAM_RUSH)
	lives_limit = clampi(p_lives, 0, 99)
	if p_length >= 0:
		length_id = _valid_length(p_length)
	if lobby_id != 0 and steam:
		_write_lobby_rules()
	if connected:
		rpc_rules.rpc(seed_value, difficulty, game_mode, lives_limit, length_id)
	lobby_updated.emit()

func start_race() -> void:
	if not is_host or not connected:
		return
	standings.clear()
	forfeited.clear()
	conceded.clear()
	team_checkpoints.clear()
	team_deaths = {0: 0, 1: 0}
	team_conceded.clear()
	team_finished.clear()
	remote_states.clear()
	_announced_finishers.clear()
	_announced_conceders.clear()
	_host_race_time = 0.0
	_assign_authoritative_color_indices()
	rpc_begin_race.rpc(seed_value, difficulty, game_mode, lives_limit, player_meta, length_id)

func _assign_authoritative_color_indices() -> void:
	# Shuffle the 6 maximally distinct primary hues first, then the 6 secondary hues,
	# and stamp each player's unique color_idx directly in player_meta so host and all
	# clients are guaranteed identical, non-colliding pill & graph colors.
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

	var pids: Array[int] = []
	for k in player_meta.keys():
		pids.append(int(k))
	pids.sort()
	for i in pids.size():
		var pid := pids[i]
		var entry: Dictionary = player_meta.get(pid, {})
		entry["color_idx"] = order[i] if i < order.size() else i
		player_meta[pid] = entry

func set_host_race_time(t: float) -> void:
	_host_race_time = maxf(0.0, t)

func send_state(position: Vector3, yaw: float, depth: float, finished: bool, finish_time: float, is_spectating: bool = false, is_forfeited: bool = false, checkpoint_depth: float = 0.0, is_conceded: bool = false, concede_time: float = 0.0, rope_active: bool = false, claw_pos: Vector3 = Vector3.ZERO, claw_rot: Vector3 = Vector3.ZERO, rope_points: PackedVector3Array = PackedVector3Array()) -> void:
	if not connected:
		return
	if is_host or multiplayer.get_unique_id() == 1:
		for raw_pid in multiplayer.get_peers():
			var target_id := int(raw_pid)
			if target_id == 1:
				continue
			rpc_relay_state.rpc_id(target_id, 1, position, yaw, depth, finished, finish_time, is_spectating, is_forfeited, checkpoint_depth, is_conceded, concede_time, rope_active, claw_pos, claw_rot, rope_points)
	else:
		rpc_state.rpc_id(1, position, yaw, depth, finished, finish_time, is_spectating, is_forfeited, checkpoint_depth, is_conceded, concede_time, rope_active, claw_pos, claw_rot, rope_points)

func report_finish(finish_time: float) -> void:
	if not connected:
		return
	if is_host or multiplayer.get_unique_id() == 1:
		_record_finish(multiplayer.get_unique_id(), _local_name(), finish_time)
	else:
		rpc_finish.rpc_id(1, finish_time)

func report_forfeit(depth: float) -> void:
	var my_id := multiplayer.get_unique_id() if connected else 1
	forfeited[my_id] = depth
	if not connected:
		standings_updated.emit()
		return
	if is_host or my_id == 1:
		rpc_forfeits.rpc(forfeited)
		if is_team_rush():
			var m := get_peer_meta(my_id)
			_check_team_rush_all_out(int(m.get("team", 0)) % 2, maxf(0.0, _host_race_time))
		standings_updated.emit()
	else:
		rpc_forfeit.rpc_id(1, depth)

func report_concede(checkpoint_depth: float, survival_time: float) -> void:
	var my_id := multiplayer.get_unique_id() if connected else 1
	if not connected:
		_record_concede(my_id, _local_name(), checkpoint_depth, survival_time)
		return
	if is_host or my_id == 1:
		_record_concede(my_id, _local_name(), checkpoint_depth, survival_time)
	else:
		rpc_concede.rpc_id(1, checkpoint_depth, survival_time)

func report_team_checkpoint(team: int, cp_index: int, stand: Vector3, depth: float) -> void:
	var t := 1 if team == 1 else 0
	if not connected:
		_record_team_checkpoint(t, cp_index, stand, depth, _local_name())
		return
	if is_host or multiplayer.get_unique_id() == 1:
		_record_team_checkpoint(t, cp_index, stand, depth, _local_name())
	else:
		rpc_team_checkpoint.rpc_id(1, t, cp_index, stand, depth)

func report_team_death(team: int) -> void:
	var t := 1 if team == 1 else 0
	var my_id := multiplayer.get_unique_id() if connected else 1
	if not connected:
		_record_team_death(my_id, t, _local_name())
		return
	if is_host or my_id == 1:
		_record_team_death(my_id, t, _local_name())
	else:
		rpc_team_death.rpc_id(1, t)

func local_name() -> String:
	return _local_name()

func get_peer_meta(peer_id: int) -> Dictionary:
	if player_meta.has(peer_id):
		return player_meta[peer_id]
	return {
		"name": String(players.get(peer_id, "Climber")),
		"role": "climber",
		"team": 0,
	}

func _register_self() -> void:
	var my_id := multiplayer.get_unique_id()
	players[my_id] = _local_name()
	player_meta[my_id] = {"name": _local_name(), "role": local_role, "team": local_team}
	lobby_updated.emit()

func _local_name() -> String:
	if Game and Game.steam_name and String(Game.steam_name) != "":
		return String(Game.steam_name)
	return "Climber"

func _close_peer() -> void:
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null

func _on_lobby_created(result: int, new_lobby_id: int) -> void:
	if result != 1:
		net_error.emit("Steam could not create the lobby.")
		return
	lobby_id = new_lobby_id
	steam.setLobbyData(lobby_id, "ash_code", lobby_code)
	_write_lobby_rules()
	steam.setLobbyData(lobby_id, "name", "Ash Race")
	_update_steam_rich_presence(true)
	var peer = ClassDB.instantiate("SteamMultiplayerPeer")
	var err: int = peer.create_host(0)
	if err != OK:
		net_error.emit("Steam lobby opened, but the host connection failed.")
		return
	multiplayer.multiplayer_peer = peer
	connected = true
	status = "Hosting %s" % lobby_code
	_register_self()
	lobby_updated.emit()

func _on_lobby_joined(joined_id: int, _permissions: int, _locked: bool, response: int) -> void:
	if response != 1:
		net_error.emit("Could not join that Steam lobby.")
		return
	lobby_id = joined_id
	using_steam = true
	lobby_code = String(steam.getLobbyData(lobby_id, "ash_code"))
	var lobby_seed := int(steam.getLobbyData(lobby_id, "seed"))
	if lobby_seed > 0:
		seed_value = lobby_seed
	var lobby_diff_str := String(steam.getLobbyData(lobby_id, "difficulty"))
	if lobby_diff_str != "":
		difficulty = int(lobby_diff_str)
	var lobby_len_str := String(steam.getLobbyData(lobby_id, "length"))
	length_id = _valid_length(int(lobby_len_str) if lobby_len_str != "" else difficulty)
	game_mode = clampi(int(String(steam.getLobbyData(lobby_id, "team_mode"))), MODE_FFA, MODE_TEAM_RUSH)
	lives_limit = clampi(int(steam.getLobbyData(lobby_id, "lives")), 0, 99)
	_update_steam_rich_presence(true)
	if steam.getLobbyOwner(lobby_id) == steam.getSteamID():
		return
	var host_hash := String(steam.getLobbyData(lobby_id, "mod_hash"))
	if mod_checksum != "" and host_hash != "" and host_hash != mod_checksum:
		var mismatch_msg := "Version mismatch: host is on build %s, you are on build %s." % [host_hash, mod_checksum]
		leave()
		status = "Version mismatch"
		net_error.emit(mismatch_msg)
		return
	is_host = false
	var peer = ClassDB.instantiate("SteamMultiplayerPeer")
	var err: int = peer.create_client(steam.getLobbyOwner(lobby_id), 0)
	if err != OK:
		net_error.emit("Joined the lobby, but could not connect to the host.")
		return
	multiplayer.multiplayer_peer = peer
	status = "Joining %s" % (lobby_code if lobby_code != "" else "Steam lobby")
	lobby_updated.emit()

func _on_lobby_match_list(lobbies: Array) -> void:
	if not _searching:
		return
	_searching = false
	if lobbies.is_empty():
		net_error.emit("No open lobby uses code %s." % _pending_code)
		status = "Offline"
		lobby_updated.emit()
		return
	steam.joinLobby(int(lobbies[0]))

func _on_peer_connected(peer_id: int) -> void:
	if is_host:
		rpc_welcome.rpc_id(peer_id, seed_value, difficulty, game_mode, lives_limit, players, player_meta, length_id)
	lobby_updated.emit()

func _on_peer_disconnected(peer_id: int) -> void:
	var old_meta := get_peer_meta(peer_id)
	var old_team := int(old_meta.get("team", 0)) % 2
	players.erase(peer_id)
	player_meta.erase(peer_id)
	remote_states.erase(peer_id)
	forfeited.erase(peer_id)
	conceded.erase(peer_id)
	peer_left.emit(peer_id)
	if is_host and is_team_rush():
		_check_team_rush_all_out(old_team, maxf(0.0, _host_race_time))
	lobby_updated.emit()

func _on_connected_to_server() -> void:
	connected = true
	status = "Connected"
	_register_self()
	rpc_hello.rpc_id(1, _local_name(), local_role, local_team, mod_checksum)
	lobby_updated.emit()

func _on_connection_failed() -> void:
	connected = false
	status = "Connection failed"
	net_error.emit("The host did not accept the connection.")
	lobby_updated.emit()

func _on_server_disconnected() -> void:
	connected = false
	status = "Host left"
	net_error.emit("The host closed the lobby.")
	lobby_updated.emit()

func _record_finish(peer_id: int, player_name: String, finish_time: float) -> void:
	for row in standings:
		if int(row["id"]) == peer_id:
			return
	var meta := get_peer_meta(peer_id)
	if String(meta.get("role", "climber")) == "spectator":
		return
	var pteam := int(meta.get("team", 0)) % 2
	if forfeited.has(peer_id) or conceded.has(peer_id):
		return
	if is_team_rush() and team_conceded.has(pteam):
		return
	# Use the host's authoritative monotonic clock in multiplayer and preserve strict arrival order
	# so a player who paused or loaded slower can never jump ahead of someone who finished earlier.
	var official_time := finish_time
	if connected and (is_host or multiplayer.get_unique_id() == 1) and _host_race_time > 0.0:
		official_time = _host_race_time
	if not standings.is_empty():
		var prev_time := float(standings[standings.size() - 1]["time"])
		if official_time <= prev_time:
			official_time = prev_time + 0.001
	standings.append({
		"id": peer_id,
		"name": player_name,
		"time": official_time,
		"team": pteam,
	})
	if is_team_rush() and not team_finished.has(pteam):
		team_finished[pteam] = {
			"id": peer_id,
			"name": player_name,
			"time": official_time,
			"place": team_finished.size() + 1,
		}
		if connected:
			rpc_sync_team_finished.rpc(team_finished)
	if connected:
		rpc_standings.rpc(standings)
	else:
		_emit_new_finishers(standings)
		standings_updated.emit()

func _record_team_checkpoint(team: int, cp_index: int, stand: Vector3, depth: float, player_name: String) -> void:
	if not is_team_rush():
		return
	var t := 1 if team == 1 else 0
	if team_conceded.has(t) or team_finished.has(t):
		return
	var cur_d := float(team_checkpoints.get(t, {}).get("depth", 0.0))
	if depth <= cur_d + 0.5:
		return
	if connected:
		rpc_sync_team_checkpoint.rpc(t, cp_index, stand, depth, player_name)
	else:
		team_checkpoints[t] = {
			"index": cp_index,
			"stand": stand,
			"depth": depth,
			"by": player_name,
		}
		team_checkpoint_advanced.emit(t, cp_index, stand, depth, player_name)
		standings_updated.emit()

func _check_team_rush_all_out(team: int, official_time: float) -> void:
	if not is_team_rush():
		return
	var t := 1 if team == 1 else 0
	if team_conceded.has(t) or team_finished.has(t):
		return
	var total_climbers := 0
	var out_climbers := 0
	for raw_pid in player_meta.keys():
		var pid := int(raw_pid)
		var m: Dictionary = get_peer_meta(pid)
		if String(m.get("role", "climber")) == "spectator":
			continue
		if (int(m.get("team", 0)) % 2) != t:
			continue
		total_climbers += 1
		if conceded.has(pid) or forfeited.has(pid):
			out_climbers += 1
	if total_climbers > 0 and out_climbers >= total_climbers:
		var cp_depth := float(team_checkpoints.get(t, {}).get("depth", 0.0))
		team_conceded[t] = {
			"checkpoint_depth": cp_depth,
			"time": maxf(0.0, official_time),
		}
		if connected:
			rpc_sync_team_conceded.rpc(team_conceded, t, cp_depth, maxf(0.0, official_time))
		else:
			team_eliminated.emit(t, cp_depth, maxf(0.0, official_time))
			standings_updated.emit()

func _record_team_death(peer_id: int, team: int, victim_name: String) -> void:
	if not is_team_rush():
		return
	var t := 1 if team == 1 else 0
	if team_conceded.has(t) or team_finished.has(t):
		return
	if conceded.has(peer_id) or forfeited.has(peer_id):
		return
	for row in standings:
		if int(row["id"]) == peer_id:
			return
	var new_deaths := int(team_deaths.get(t, 0)) + 1
	team_deaths[t] = new_deaths
	if connected:
		rpc_sync_team_deaths.rpc(team_deaths, t, victim_name)
	else:
		team_death_recorded.emit(t, new_deaths, lives_limit, victim_name)
		standings_updated.emit()

	# Once shared team lives reach 0 (deaths >= lives_limit), no respawn is given to the
	# dying player, while surviving teammates keep climbing until the last player dies.
	if lives_limit > 0 and new_deaths >= lives_limit:
		var official_time := maxf(0.0, _host_race_time)
		var cp_depth := float(team_checkpoints.get(t, {}).get("depth", 0.0))
		conceded[peer_id] = {
			"name": victim_name,
			"checkpoint_depth": cp_depth,
			"time": official_time,
			"team": t,
		}
		_announced_conceders[peer_id] = true
		if connected:
			rpc_concedes.rpc(conceded)
			rpc_sync_team_peer_eliminated.rpc(peer_id, victim_name, t, cp_depth, official_time)
		else:
			team_peer_eliminated.emit(peer_id, victim_name, t, cp_depth, official_time)
			standings_updated.emit()
		_check_team_rush_all_out(t, official_time)

func _record_concede(peer_id: int, player_name: String, checkpoint_depth: float, survival_time: float) -> void:
	if conceded.has(peer_id) or forfeited.has(peer_id):
		return
	for row in standings:
		if int(row["id"]) == peer_id:
			return
	var meta := get_peer_meta(peer_id)
	if String(meta.get("role", "climber")) == "spectator":
		return
	var official_time := survival_time
	if connected and (is_host or multiplayer.get_unique_id() == 1) and _host_race_time > 0.0:
		official_time = _host_race_time
	conceded[peer_id] = {
		"name": player_name,
		"checkpoint_depth": maxf(0.0, checkpoint_depth),
		"time": maxf(0.0, official_time),
		"team": int(meta.get("team", 0)),
	}
	if connected:
		rpc_concedes.rpc(conceded)
	else:
		_emit_new_conceders(conceded)
		standings_updated.emit()

func _emit_new_finishers(rows: Array) -> void:
	for i in rows.size():
		var row: Dictionary = rows[i]
		var pid := int(row["id"])
		if not _announced_finishers.has(pid):
			_announced_finishers[pid] = true
			player_finished.emit(pid, String(row["name"]), i + 1, float(row["time"]), int(row.get("team", 0)))

func _emit_new_conceders(rows: Dictionary) -> void:
	for raw_pid in rows.keys():
		var pid := int(raw_pid)
		if not _announced_conceders.has(pid):
			_announced_conceders[pid] = true
			var entry: Dictionary = rows[raw_pid]
			player_conceded.emit(
				pid,
				String(entry.get("name", players.get(pid, "Climber"))),
				float(entry.get("checkpoint_depth", 0.0)),
				float(entry.get("time", 0.0)),
				int(entry.get("team", 0))
			)

@rpc("any_peer", "reliable")
func rpc_hello(player_name: String, role: String, team: int, client_hash: String = "") -> void:
	if not is_host:
		return
	var peer_id := multiplayer.get_remote_sender_id()
	if mod_checksum != "" and client_hash != mod_checksum:
		var shown_client := client_hash if client_hash != "" else "unknown"
		var msg := "Version mismatch: host is on build %s, you are on build %s." % [mod_checksum, shown_client]
		rpc_reject.rpc_id(peer_id, msg)
		var rejected_id := peer_id
		get_tree().create_timer(0.15).timeout.connect(func():
			if is_host and multiplayer.multiplayer_peer != null:
				multiplayer.multiplayer_peer.disconnect_peer(rejected_id)
		)
		net_error.emit("Rejected peer %d: %s" % [peer_id, msg])
		return
	var clean_name := player_name.substr(0, 24)
	var clean_role := "spectator" if role == "spectator" else "climber"
	var clean_team := 1 if team == 1 else 0
	players[peer_id] = clean_name
	player_meta[peer_id] = {"name": clean_name, "role": clean_role, "team": clean_team}
	rpc_roster.rpc(players, player_meta, seed_value, difficulty, game_mode, lives_limit, length_id)
	lobby_updated.emit()

@rpc("authority", "reliable")
func rpc_reject(reason: String) -> void:
	connected = false
	leave()
	status = "Version mismatch"
	net_error.emit(reason)

@rpc("any_peer", "reliable")
func rpc_set_profile(role: String, team: int) -> void:
	if not is_host:
		return
	var peer_id := multiplayer.get_remote_sender_id()
	var pname := String(players.get(peer_id, "Climber"))
	player_meta[peer_id] = {
		"name": pname,
		"role": "spectator" if role == "spectator" else "climber",
		"team": 1 if team == 1 else 0,
	}
	rpc_roster.rpc(players, player_meta, seed_value, difficulty, game_mode, lives_limit, length_id)
	lobby_updated.emit()

@rpc("authority", "reliable")
func rpc_welcome(p_seed: int, p_difficulty: int, p_game_mode: int, p_lives: int, roster: Dictionary, meta: Dictionary, p_length: int = 1) -> void:
	seed_value = p_seed
	difficulty = p_difficulty
	length_id = _valid_length(p_length)
	game_mode = clampi(p_game_mode, MODE_FFA, MODE_TEAM_RUSH)
	lives_limit = clampi(p_lives, 0, 99)
	players = roster
	player_meta = meta
	var my_id := multiplayer.get_unique_id()
	players[my_id] = _local_name()
	player_meta[my_id] = {"name": _local_name(), "role": local_role, "team": local_team}
	lobby_updated.emit()

@rpc("authority", "reliable", "call_local")
func rpc_roster(roster: Dictionary, meta: Dictionary, p_seed: int, p_difficulty: int, p_game_mode: int, p_lives: int, p_length: int = 1) -> void:
	var clean_players: Dictionary = {}
	for k in roster.keys():
		clean_players[int(k)] = String(roster[k])
	var clean_meta: Dictionary = {}
	for k in meta.keys():
		clean_meta[int(k)] = meta[k]
	for old_pid in remote_states.keys().duplicate():
		if not clean_players.has(int(old_pid)):
			remote_states.erase(old_pid)
			peer_left.emit(int(old_pid))
	players = clean_players
	player_meta = clean_meta
	seed_value = p_seed
	difficulty = p_difficulty
	length_id = _valid_length(p_length)
	game_mode = clampi(p_game_mode, MODE_FFA, MODE_TEAM_RUSH)
	lives_limit = clampi(p_lives, 0, 99)
	lobby_updated.emit()

@rpc("authority", "reliable", "call_local")
func rpc_rules(p_seed: int, p_difficulty: int, p_game_mode: int, p_lives: int, p_length: int = 1) -> void:
	seed_value = p_seed
	difficulty = p_difficulty
	length_id = _valid_length(p_length)
	game_mode = clampi(p_game_mode, MODE_FFA, MODE_TEAM_RUSH)
	lives_limit = clampi(p_lives, 0, 99)
	lobby_updated.emit()

@rpc("authority", "reliable", "call_local")
func rpc_begin_race(p_seed: int, p_difficulty: int, p_game_mode: int, p_lives: int, meta: Dictionary, p_length: int = 1) -> void:
	seed_value = p_seed
	difficulty = p_difficulty
	length_id = _valid_length(p_length)
	game_mode = clampi(p_game_mode, MODE_FFA, MODE_TEAM_RUSH)
	lives_limit = clampi(p_lives, 0, 99)
	if not meta.is_empty():
		var clean_meta: Dictionary = {}
		var clean_players: Dictionary = {}
		for k in meta.keys():
			var pid := int(k)
			clean_meta[pid] = meta[k]
			if meta[k] is Dictionary:
				clean_players[pid] = String(meta[k].get("name", players.get(pid, "Climber")))
		player_meta = clean_meta
		players = clean_players
	standings.clear()
	forfeited.clear()
	conceded.clear()
	team_checkpoints.clear()
	team_deaths = {0: 0, 1: 0}
	team_conceded.clear()
	team_finished.clear()
	remote_states.clear()
	_announced_finishers.clear()
	_announced_conceders.clear()
	race_started.emit(seed_value, difficulty, game_mode, lives_limit, length_id)

func _valid_length(v: int) -> int:
	return v if v == 0 or v == 1 or v == 2 else 1

func _write_lobby_rules() -> void:
	if lobby_id == 0 or steam == null:
		return
	steam.setLobbyData(lobby_id, "seed", str(seed_value))
	steam.setLobbyData(lobby_id, "difficulty", str(difficulty))
	steam.setLobbyData(lobby_id, "length", str(length_id))
	steam.setLobbyData(lobby_id, "team_mode", str(game_mode))
	steam.setLobbyData(lobby_id, "lives", str(lives_limit))
	if mod_checksum != "":
		steam.setLobbyData(lobby_id, "mod_hash", mod_checksum)

func _store_remote_state(peer_id: int, position: Vector3, yaw: float, depth: float, finished: bool, finish_time: float, is_spectating: bool, is_forfeited: bool, checkpoint_depth: float, is_conceded: bool, concede_time: float, rope_active: bool = false, claw_pos: Vector3 = Vector3.ZERO, claw_rot: Vector3 = Vector3.ZERO, rope_points: PackedVector3Array = PackedVector3Array()) -> void:
	var meta := get_peer_meta(peer_id)
	remote_states[peer_id] = {
		"position": position,
		"yaw": yaw,
		"depth": depth,
		"checkpoint_depth": checkpoint_depth,
		"finished": finished,
		"time": finish_time,
		"name": String(meta.get("name", players.get(peer_id, "Climber"))),
		"role": String(meta.get("role", "climber")),
		"team": int(meta.get("team", 0)),
		"spectating": is_spectating,
		"forfeited": is_forfeited,
		"conceded": is_conceded,
		"concede_time": concede_time,
		"rope_active": rope_active,
		"claw_pos": claw_pos,
		"claw_rot": claw_rot,
		"rope_points": rope_points,
	}

@rpc("any_peer", "unreliable")
func rpc_state(position: Vector3, yaw: float, depth: float, finished: bool, finish_time: float, is_spectating: bool, is_forfeited: bool, checkpoint_depth: float = 0.0, is_conceded: bool = false, concede_time: float = 0.0, rope_active: bool = false, claw_pos: Vector3 = Vector3.ZERO, claw_rot: Vector3 = Vector3.ZERO, rope_points: PackedVector3Array = PackedVector3Array()) -> void:
	var peer_id := multiplayer.get_remote_sender_id()
	if peer_id == 0:
		return
	_store_remote_state(peer_id, position, yaw, depth, finished, finish_time, is_spectating, is_forfeited, checkpoint_depth, is_conceded, concede_time, rope_active, claw_pos, claw_rot, rope_points)
	# Star topology (SteamMultiplayerPeer & ENet): clients only connect to host (peer 1),
	# so the host explicitly relays each client's state to every other connected client.
	if is_host or multiplayer.get_unique_id() == 1:
		for raw_pid in multiplayer.get_peers():
			var target_id := int(raw_pid)
			if target_id == 1 or target_id == peer_id:
				continue
			rpc_relay_state.rpc_id(target_id, peer_id, position, yaw, depth, finished, finish_time, is_spectating, is_forfeited, checkpoint_depth, is_conceded, concede_time, rope_active, claw_pos, claw_rot, rope_points)

@rpc("authority", "unreliable")
func rpc_relay_state(peer_id: int, position: Vector3, yaw: float, depth: float, finished: bool, finish_time: float, is_spectating: bool, is_forfeited: bool, checkpoint_depth: float = 0.0, is_conceded: bool = false, concede_time: float = 0.0, rope_active: bool = false, claw_pos: Vector3 = Vector3.ZERO, claw_rot: Vector3 = Vector3.ZERO, rope_points: PackedVector3Array = PackedVector3Array()) -> void:
	if peer_id == 0 or peer_id == multiplayer.get_unique_id():
		return
	_store_remote_state(peer_id, position, yaw, depth, finished, finish_time, is_spectating, is_forfeited, checkpoint_depth, is_conceded, concede_time, rope_active, claw_pos, claw_rot, rope_points)

@rpc("any_peer", "reliable")
func rpc_finish(finish_time: float) -> void:
	if not is_host:
		return
	var peer_id := multiplayer.get_remote_sender_id()
	_record_finish(peer_id, String(players.get(peer_id, "Climber")), finish_time)

@rpc("authority", "reliable", "call_local")
func rpc_standings(rows: Array) -> void:
	standings = rows
	_emit_new_finishers(rows)
	standings_updated.emit()

@rpc("any_peer", "reliable")
func rpc_forfeit(depth: float) -> void:
	if not is_host:
		return
	var peer_id := multiplayer.get_remote_sender_id()
	forfeited[peer_id] = depth
	rpc_forfeits.rpc(forfeited)
	if is_team_rush():
		var m := get_peer_meta(peer_id)
		_check_team_rush_all_out(int(m.get("team", 0)) % 2, maxf(0.0, _host_race_time))

@rpc("authority", "reliable", "call_local")
func rpc_forfeits(rows: Dictionary) -> void:
	forfeited = rows
	standings_updated.emit()

@rpc("any_peer", "reliable")
func rpc_concede(checkpoint_depth: float, survival_time: float) -> void:
	if not is_host:
		return
	var peer_id := multiplayer.get_remote_sender_id()
	_record_concede(peer_id, String(players.get(peer_id, "Climber")), checkpoint_depth, survival_time)

@rpc("authority", "reliable", "call_local")
func rpc_concedes(rows: Dictionary) -> void:
	conceded = rows
	if not is_team_rush():
		_emit_new_conceders(rows)
	standings_updated.emit()

@rpc("any_peer", "reliable")
func rpc_team_checkpoint(team: int, cp_index: int, stand: Vector3, depth: float) -> void:
	if not is_host:
		return
	var peer_id := multiplayer.get_remote_sender_id()
	var meta := get_peer_meta(peer_id)
	var auth_team := int(meta.get("team", team)) % 2
	_record_team_checkpoint(auth_team, cp_index, stand, depth, String(meta.get("name", players.get(peer_id, "Climber"))))

@rpc("authority", "reliable", "call_local")
func rpc_sync_team_checkpoint(team: int, cp_index: int, stand: Vector3, depth: float, player_name: String) -> void:
	var t := 1 if team == 1 else 0
	var cur_d := float(team_checkpoints.get(t, {}).get("depth", 0.0))
	if depth <= cur_d + 0.5:
		return
	team_checkpoints[t] = {
		"index": cp_index,
		"stand": stand,
		"depth": depth,
		"by": player_name,
	}
	team_checkpoint_advanced.emit(t, cp_index, stand, depth, player_name)
	standings_updated.emit()

@rpc("any_peer", "reliable")
func rpc_team_death(team: int) -> void:
	if not is_host:
		return
	var peer_id := multiplayer.get_remote_sender_id()
	var meta := get_peer_meta(peer_id)
	var auth_team := int(meta.get("team", team)) % 2
	_record_team_death(peer_id, auth_team, String(meta.get("name", players.get(peer_id, "Climber"))))

@rpc("authority", "reliable", "call_local")
func rpc_sync_team_deaths(deaths_map: Dictionary, team: int, victim_name: String) -> void:
	var clean_map: Dictionary = {}
	for k in deaths_map.keys():
		clean_map[int(k)] = int(deaths_map[k])
	team_deaths = clean_map
	team_death_recorded.emit(1 if team == 1 else 0, int(team_deaths.get(1 if team == 1 else 0, 0)), lives_limit, victim_name)
	standings_updated.emit()

@rpc("authority", "reliable", "call_local")
func rpc_sync_team_peer_eliminated(peer_id: int, player_name: String, team: int, checkpoint_depth: float, survival_time: float) -> void:
	team_peer_eliminated.emit(peer_id, player_name, 1 if team == 1 else 0, checkpoint_depth, survival_time)
	standings_updated.emit()

@rpc("authority", "reliable", "call_local")
func rpc_sync_team_conceded(conceded_map: Dictionary, team: int, checkpoint_depth: float, survival_time: float) -> void:
	var clean_map: Dictionary = {}
	for k in conceded_map.keys():
		clean_map[int(k)] = conceded_map[k]
	team_conceded = clean_map
	team_eliminated.emit(1 if team == 1 else 0, checkpoint_depth, survival_time)
	standings_updated.emit()

@rpc("authority", "reliable", "call_local")
func rpc_sync_team_finished(finished_map: Dictionary) -> void:
	var clean_map: Dictionary = {}
	for k in finished_map.keys():
		clean_map[int(k)] = finished_map[k]
	team_finished = clean_map
	standings_updated.emit()

func _steam_const(prop_name: String, fallback: int) -> int:
	if steam != null:
		var val = steam.get(prop_name)
		if val is int:
			return int(val)
	return fallback

func _local_steam_id() -> int:
	if steam_available and steam != null and steam.has_method("getSteamID"):
		return int(steam.getSteamID())
	return 0

func fetch_leaderboard(board_name: String, scope: String = "global", allow_create: bool = true) -> void:
	if not steam_available or steam == null or not steam.has_method("findOrCreateLeaderboard") or not steam.has_method("downloadLeaderboardEntries"):
		leaderboard_loaded.emit(board_name, [], "Steam is offline — Quick Start still works locally.")
		return
	# Drop older queued downloads so rapid tab switching stays snappy.
	var kept: Array = []
	for item in _lb_queue:
		if String(item.get("action", "")) != "download":
			kept.append(item)
	_lb_queue = kept
	_lb_queue.append({
		"action": "download",
		"board": board_name,
		"scope": scope,
		"allow_create": allow_create,
	})
	_pump_leaderboard_queue()

func fetch_user_pb(board_name: String) -> void:
	if not steam_available or steam == null or not steam.has_method("findOrCreateLeaderboard") or not steam.has_method("downloadLeaderboardEntries"):
		return
	_lb_queue.append({
		"action": "user_pb",
		"board": board_name,
		"allow_create": true,
	})
	_pump_leaderboard_queue()

func submit_leaderboard_score(board_name: String, score_ms: int) -> void:
	if not steam_available or steam == null or not steam.has_method("findOrCreateLeaderboard") or not steam.has_method("uploadLeaderboardScore"):
		leaderboard_submitted.emit(board_name, false, score_ms, 0, false)
		return
	_lb_queue.append({
		"action": "upload",
		"board": board_name,
		"score_ms": maxi(1, score_ms),
	})
	_pump_leaderboard_queue()

func _pump_leaderboard_queue() -> void:
	if not _lb_active.is_empty() or _lb_queue.is_empty():
		return
	_lb_active = _lb_queue.pop_front()
	var board_name: String = String(_lb_active.get("board", ""))
	if _lb_handles.has(board_name):
		_execute_active_leaderboard_op(int(_lb_handles[board_name]))
		return
	var allow_create: bool = bool(_lb_active.get("allow_create", true))
	if not allow_create and steam.has_method("findLeaderboard"):
		steam.findLeaderboard(board_name)
		return
	var sort_asc := _steam_const("LEADERBOARD_SORT_METHOD_ASCENDING", 1)
	var disp_ms := _steam_const("LEADERBOARD_DISPLAY_TYPE_TIME_MILLISECONDS", 3)
	steam.findOrCreateLeaderboard(board_name, sort_asc, disp_ms)

func _execute_active_leaderboard_op(handle: int) -> void:
	var action: String = String(_lb_active.get("action", ""))
	if action == "upload":
		var score_ms: int = int(_lb_active.get("score_ms", 1))
		steam.uploadLeaderboardScore(score_ms, true, PackedInt32Array(), handle)
	elif action == "user_pb":
		var req_around := _steam_const("LEADERBOARD_DATA_REQUEST_GLOBAL_AROUND_USER", 1)
		steam.downloadLeaderboardEntries(0, 0, req_around, handle)
	elif action == "download":
		var scope: String = String(_lb_active.get("scope", "global"))
		var req_type := _steam_const("LEADERBOARD_DATA_REQUEST_GLOBAL", 0)
		var start_idx := 1
		var end_idx := 20
		if scope == "friends":
			req_type = _steam_const("LEADERBOARD_DATA_REQUEST_FRIENDS", 2)
		elif scope == "around":
			req_type = _steam_const("LEADERBOARD_DATA_REQUEST_GLOBAL_AROUND_USER", 1)
			start_idx = -6
			end_idx = 6
		steam.downloadLeaderboardEntries(start_idx, end_idx, req_type, handle)
	else:
		_lb_active = {}
		_pump_leaderboard_queue()

func _on_leaderboard_find_result(handle: int, found: int) -> void:
	if _lb_active.is_empty():
		return
	var board_name: String = String(_lb_active.get("board", ""))
	var action: String = String(_lb_active.get("action", ""))
	if found != 1 or handle == 0:
		var failed_score_ms := int(_lb_active.get("score_ms", 0))
		var was_allow_create: bool = bool(_lb_active.get("allow_create", true))
		_lb_active = {}
		if action == "upload":
			leaderboard_submitted.emit(board_name, false, failed_score_ms, 0, false)
		elif action == "user_pb":
			leaderboard_user_pb_loaded.emit(board_name, false, 0, 0)
		else:
			var empty_msg := "Steam leaderboard unavailable for this build." if was_allow_create else "No leaderboard recorded for this period."
			leaderboard_loaded.emit(board_name, [], empty_msg)
		_pump_leaderboard_queue()
		return
	_lb_handles[board_name] = handle
	_lb_handle_to_name[handle] = board_name
	_execute_active_leaderboard_op(handle)

func _on_leaderboard_scores_downloaded(_message: String, handle: int, result: Array) -> void:
	var board_name: String = String(_lb_handle_to_name.get(handle, _lb_active.get("board", "")))
	var active_action: String = String(_lb_active.get("action", ""))
	var my_sid := _local_steam_id()
	if active_action == "user_pb":
		_lb_active = {}
		var has_pb := false
		var pb_ms := 0
		var pb_rank := 0
		for raw in result:
			if not (raw is Dictionary):
				continue
			var sid: int = int(raw.get("steam_id", 0))
			if my_sid == 0 or sid == my_sid:
				has_pb = true
				pb_ms = int(raw.get("score", 0))
				pb_rank = int(raw.get("global_rank", 0))
				break
		leaderboard_user_pb_loaded.emit(board_name, has_pb, pb_ms, pb_rank)
		_pump_leaderboard_queue()
		return
	var entries: Array = []
	for raw in result:
		if not (raw is Dictionary):
			continue
		var sid: int = int(raw.get("steam_id", 0))
		var rank: int = int(raw.get("global_rank", 0))
		var score_ms: int = int(raw.get("score", 0))
		var pname := ""
		if sid == my_sid and my_sid != 0:
			pname = local_name()
		elif sid != 0 and steam != null and steam.has_method("getFriendPersonaName"):
			pname = String(steam.getFriendPersonaName(sid))
			if (pname == "" or pname == "[unknown]") and steam.has_method("requestUserInformation"):
				steam.requestUserInformation(sid, true)
		if pname == "" or pname == "[unknown]":
			pname = "Climber #%d" % (sid % 10000) if sid != 0 else "Climber"
		entries.append({
			"rank": rank,
			"steam_id": sid,
			"name": pname,
			"score_ms": score_ms,
			"local": (my_sid != 0 and sid == my_sid),
		})
	var status_msg := "" if not entries.is_empty() else "No times recorded yet — be the first!"
	if String(_lb_active.get("action", "")) == "download":
		_lb_active = {}
	leaderboard_loaded.emit(board_name, entries, status_msg)
	_pump_leaderboard_queue()

func _on_leaderboard_score_uploaded(success: int, handle: int, this_score: Dictionary) -> void:
	var board_name: String = String(_lb_handle_to_name.get(handle, _lb_active.get("board", "")))
	var score_ms: int = int(this_score.get("score", _lb_active.get("score_ms", 0)))
	var rank: int = int(this_score.get("global_rank", 0))
	var changed: bool = bool(this_score.get("score_changed", false))
	if String(_lb_active.get("action", "")) == "upload":
		_lb_active = {}
	leaderboard_submitted.emit(board_name, success == 1, score_ms, rank, changed)
	_pump_leaderboard_queue()
