extends Node

signal lobby_updated
signal race_started(seed_value: int, difficulty: int)
signal standings_updated
signal net_error(message: String)
signal peer_left(peer_id: int)

const DEFAULT_PORT := 24567
const MAX_PLAYERS := 6

var steam: Object = null
var using_steam := false
var lobby_id: int = 0
var lobby_code: String = ""
var is_host := false
var connected := false
var seed_value: int = 1
var difficulty: int = 1
var players: Dictionary = {}
var remote_states: Dictionary = {}
var standings: Array = []
var status: String = "Offline"

var _pending_code: String = ""
var _searching := false

func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func bind_steam(steam_api: Object) -> void:
	steam = steam_api
	using_steam = steam != null
	if not using_steam:
		return
	if not steam.lobby_created.is_connected(_on_lobby_created):
		steam.lobby_created.connect(_on_lobby_created)
	if not steam.lobby_joined.is_connected(_on_lobby_joined):
		steam.lobby_joined.connect(_on_lobby_joined)
	if not steam.lobby_match_list.is_connected(_on_lobby_match_list):
		steam.lobby_match_list.connect(_on_lobby_match_list)

func pump() -> void:
	if using_steam and steam and steam.has_method("run_callbacks"):
		steam.run_callbacks()

func host_steam_lobby(code: String, p_seed: int, p_difficulty: int) -> void:
	if not using_steam:
		net_error.emit("Steam is not available. Host a direct lobby instead.")
		return
	lobby_code = code
	seed_value = p_seed
	difficulty = p_difficulty
	is_host = true
	status = "Creating Steam lobby %s" % code
	steam.createLobby(steam.LOBBY_TYPE_PUBLIC, MAX_PLAYERS)
	lobby_updated.emit()

func join_steam_lobby(code: String) -> void:
	if not using_steam:
		net_error.emit("Steam is not available. Join with the host IP instead.")
		return
	_pending_code = code.to_upper()
	_searching = true
	is_host = false
	status = "Looking for lobby %s" % _pending_code
	steam.addRequestLobbyListStringFilter("ash_code", _pending_code, 0)
	steam.requestLobbyList()
	lobby_updated.emit()

func host_direct(port: int = DEFAULT_PORT) -> void:
	_close_peer()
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
	_close_peer()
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
	_close_peer()
	players.clear()
	remote_states.clear()
	standings.clear()
	connected = false
	is_host = false
	status = "Offline"
	lobby_updated.emit()

func set_lobby_rules(p_seed: int, p_difficulty: int) -> void:
	if not is_host:
		return
	seed_value = p_seed
	difficulty = p_difficulty
	if lobby_id != 0 and steam:
		steam.setLobbyData(lobby_id, "seed", str(seed_value))
		steam.setLobbyData(lobby_id, "difficulty", str(difficulty))
	if connected:
		rpc_rules.rpc(seed_value, difficulty)
	lobby_updated.emit()

func start_race() -> void:
	if not is_host or not connected:
		return
	standings.clear()
	rpc_begin_race.rpc(seed_value, difficulty)

func send_state(position: Vector3, yaw: float, depth: float, finished: bool, finish_time: float) -> void:
	if not connected:
		return
	rpc_state.rpc(position, yaw, depth, finished, finish_time)

func report_finish(finish_time: float) -> void:
	if not connected:
		return
	if is_host:
		_record_finish(multiplayer.get_unique_id(), _local_name(), finish_time)
	else:
		rpc_finish.rpc_id(1, finish_time)

func local_name() -> String:
	return _local_name()

func _register_self() -> void:
	players[multiplayer.get_unique_id()] = _local_name()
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
	steam.setLobbyData(lobby_id, "seed", str(seed_value))
	steam.setLobbyData(lobby_id, "difficulty", str(difficulty))
	steam.setLobbyData(lobby_id, "name", "Ash Race")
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
	lobby_code = String(steam.getLobbyData(lobby_id, "ash_code"))
	seed_value = int(steam.getLobbyData(lobby_id, "seed"))
	difficulty = int(steam.getLobbyData(lobby_id, "difficulty"))
	if steam.getLobbyOwner(lobby_id) == steam.getSteamID():
		return
	var peer = ClassDB.instantiate("SteamMultiplayerPeer")
	var err: int = peer.create_client(steam.getLobbyOwner(lobby_id), 0)
	if err != OK:
		net_error.emit("Joined the lobby, but could not connect to the host.")
		return
	multiplayer.multiplayer_peer = peer
	status = "Joining %s" % lobby_code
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
		rpc_welcome.rpc_id(peer_id, seed_value, difficulty, players)
	lobby_updated.emit()

func _on_peer_disconnected(peer_id: int) -> void:
	players.erase(peer_id)
	remote_states.erase(peer_id)
	peer_left.emit(peer_id)
	lobby_updated.emit()

func _on_connected_to_server() -> void:
	connected = true
	status = "Connected"
	_register_self()
	rpc_hello.rpc_id(1, _local_name())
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
	standings.append({"id": peer_id, "name": player_name, "time": finish_time})
	standings.sort_custom(func(a, b): return float(a["time"]) < float(b["time"]))
	rpc_standings.rpc(standings)
	standings_updated.emit()

@rpc("any_peer", "reliable")
func rpc_hello(player_name: String) -> void:
	if not is_host:
		return
	var peer_id := multiplayer.get_remote_sender_id()
	players[peer_id] = player_name.substr(0, 24)
	rpc_roster.rpc(players, seed_value, difficulty)
	lobby_updated.emit()

@rpc("authority", "reliable")
func rpc_welcome(p_seed: int, p_difficulty: int, roster: Dictionary) -> void:
	seed_value = p_seed
	difficulty = p_difficulty
	players = roster
	players[multiplayer.get_unique_id()] = _local_name()
	lobby_updated.emit()

@rpc("authority", "reliable", "call_local")
func rpc_roster(roster: Dictionary, p_seed: int, p_difficulty: int) -> void:
	players = roster
	seed_value = p_seed
	difficulty = p_difficulty
	lobby_updated.emit()

@rpc("authority", "reliable", "call_local")
func rpc_rules(p_seed: int, p_difficulty: int) -> void:
	seed_value = p_seed
	difficulty = p_difficulty
	lobby_updated.emit()

@rpc("authority", "reliable", "call_local")
func rpc_begin_race(p_seed: int, p_difficulty: int) -> void:
	seed_value = p_seed
	difficulty = p_difficulty
	standings.clear()
	race_started.emit(seed_value, difficulty)

@rpc("any_peer", "unreliable")
func rpc_state(position: Vector3, yaw: float, depth: float, finished: bool, finish_time: float) -> void:
	var peer_id := multiplayer.get_remote_sender_id()
	if peer_id == 0:
		return
	remote_states[peer_id] = {
		"position": position,
		"yaw": yaw,
		"depth": depth,
		"finished": finished,
		"time": finish_time,
		"name": String(players.get(peer_id, "Climber")),
	}

@rpc("any_peer", "reliable")
func rpc_finish(finish_time: float) -> void:
	if not is_host:
		return
	var peer_id := multiplayer.get_remote_sender_id()
	_record_finish(peer_id, String(players.get(peer_id, "Climber")), finish_time)

@rpc("authority", "reliable", "call_local")
func rpc_standings(rows: Array) -> void:
	standings = rows
	standings_updated.emit()
