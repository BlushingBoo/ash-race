extends Node3D

signal finished
signal fell_out
signal checkpoint_reached(stand: Vector3)

var layout: Dictionary = {}
var checkpoints: Array[Vector3] = []
var last_checkpoint: Vector3 = Vector3(0.0, 1.6, 0.0)
var _finish_armed := false
var _centipede: Node3D
var _centipede_last: Vector3 = Vector3.ZERO
var _centipede_still := 0.0

func build(p_layout: Dictionary) -> void:
	layout = p_layout
	name = "AshRaceWorld"
	checkpoints.clear()
	for point in layout["checkpoints"]:
		checkpoints.append(point)
	checkpoints.append(layout["spawn"])

	_add_environment()
	_add_collision_shell()
	for piece in layout["pieces"]:
		_spawn_piece(piece)
	for landing in layout["landings"]:
		_add_landing_collider(landing)
	for pickup_position in layout["pickups"]:
		_spawn_scene("res://Treasure_Pickup.tscn", pickup_position, 0.0, 1.0)
	for stand in layout["checkpoints"]:
		_add_checkpoint_area(stand)
	_add_finish()
	_add_catch_floor()

	var climber_scene: PackedScene = load("res://scenes/climber.tscn")
	var climber: Node3D = climber_scene.instantiate()
	climber.name = "Climber"
	add_child(climber)
	climber.position = layout["spawn"]

	if layout["centipede"]:
		var bug_scene: PackedScene = load("res://scenes/centipede.tscn")
		_centipede = bug_scene.instantiate()
		_centipede.name = "RaceCentipede"
		add_child(_centipede)
		_centipede.position = layout["centipede_spawn"]
		_centipede_last = _centipede.position

func arm_finish() -> void:
	_finish_armed = true

func _physics_process(delta: float) -> void:
	if _centipede == null or not is_instance_valid(_centipede) or Game.climber == null:
		return
	var moved := _centipede.global_position.distance_to(_centipede_last)
	_centipede_last = _centipede.global_position
	if moved < 0.04:
		_centipede_still += delta
	else:
		_centipede_still = 0.0
	if _centipede_still < 1.2:
		return
	_chase_player(delta)

func _chase_player(delta: float) -> void:
	var player: Vector3 = Game.climber.global_position
	var radius: float = float(layout["shaft_radius"]) - 2.5
	var flat := Vector3(player.x, 0.0, player.z)
	if flat.length() < 1.0:
		flat = Vector3(radius, 0.0, 0.0)
	else:
		flat = flat.normalized() * radius
	var target := Vector3(flat.x, player.y + 3.5, flat.z)
	var speed := 7.0
	if Game.active_balance_settings:
		speed = float(Game.active_balance_settings.centipede_movement_speed_close)
	var offset := target - _centipede.global_position
	if offset.length() < 0.2:
		return
	_centipede.global_position += offset.normalized() * speed * delta
	if _centipede.global_position.distance_to(player) > 0.2:
		_centipede.look_at(player, Vector3.UP)

func _add_environment() -> void:
	var env_scene: PackedScene = load("res://scenes/world_environment.tscn")
	var env: Node = env_scene.instantiate()
	add_child(env)
	if env is WorldEnvironment and env.environment:
		env.environment.fog_density = float(layout["fog"])
		env.environment.background_color = Color(0.015, 0.013, 0.012)
		env.environment.ambient_light_energy = 0.2

	var sun := DirectionalLight3D.new()
	sun.light_energy = 0.35
	sun.light_color = Color(0.7, 0.64, 0.55)
	sun.rotation_degrees = Vector3(-65.0, 25.0, 0.0)
	add_child(sun)

func _add_collision_shell() -> void:
	var radius: float = layout["shaft_radius"]
	var top: float = layout["top_y"]
	var bottom: float = layout["bottom_y"]
	var height: float = top - bottom
	var mid_y: float = (top + bottom) * 0.5
	for i in 16:
		var angle := TAU * float(i) / 16.0
		_hidden_box(
			Vector3(cos(angle) * (radius + 2.4), mid_y, sin(angle) * (radius + 2.4)),
			Vector3(3.0, height, TAU * radius / 16.0 + 1.2),
			angle
		)

func _add_landing_collider(landing: Dictionary) -> void:
	var size := Vector3(7.5, 0.45, 7.5)
	if landing.get("start", false) or landing.get("finish", false):
		size = Vector3(11.0, 0.5, 11.0)
	_hidden_box(landing["position"], size, float(landing["yaw"]))

func _spawn_piece(piece: Dictionary) -> void:
	_spawn_scene(String(piece["path"]), piece["position"], float(piece["yaw"]), float(piece["scale"]))

func _spawn_scene(path: String, pos: Vector3, yaw: float, scale: float) -> void:
	if not ResourceLoader.exists(path):
		return
	var packed: PackedScene = load(path)
	if packed == null:
		return
	var node: Node3D = packed.instantiate()
	add_child(node)
	node.position = pos
	node.rotation.y = yaw
	node.scale = Vector3.ONE * scale

func _add_checkpoint_area(stand: Vector3) -> void:
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 4
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 3.2
	shape.shape = sphere
	area.add_child(shape)
	area.position = stand
	area.body_entered.connect(func(body: Node3D):
		if body == Game.climber:
			last_checkpoint = stand
			checkpoint_reached.emit(stand)
	)
	add_child(area)

func _add_finish() -> void:
	var area := Area3D.new()
	area.name = "FinishGate"
	area.collision_layer = 0
	area.collision_mask = 4
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(9.0, 3.2, 9.0)
	shape.shape = box
	area.add_child(shape)
	area.position = Vector3(0.0, float(layout["finish_y"]) + 1.7, 0.0)
	area.body_entered.connect(_on_finish_body)
	add_child(area)

func _add_catch_floor() -> void:
	_hidden_box(
		Vector3(0.0, float(layout["bottom_y"]) + 0.4, 0.0),
		Vector3(float(layout["shaft_radius"]) * 2.4, 0.8, float(layout["shaft_radius"]) * 2.4),
		0.0
	)
	var kill := Area3D.new()
	kill.collision_layer = 0
	kill.collision_mask = 4
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(float(layout["shaft_radius"]) * 2.6, 2.0, float(layout["shaft_radius"]) * 2.6)
	shape.shape = box
	kill.add_child(shape)
	kill.position = Vector3(0.0, float(layout["bottom_y"]) + 1.8, 0.0)
	kill.body_entered.connect(_on_catch_body)
	add_child(kill)

func note_checkpoint(player_position: Vector3) -> void:
	for point in checkpoints:
		if player_position.distance_to(point) < 4.0 and point.y <= player_position.y + 2.0:
			last_checkpoint = point

func _on_finish_body(body: Node3D) -> void:
	if _finish_armed and body == Game.climber:
		finished.emit()

func _on_catch_body(body: Node3D) -> void:
	if body == Game.climber:
		fell_out.emit()

func _hidden_box(pos: Vector3, size: Vector3, yaw: float) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 1
	body.position = pos
	body.rotation.y = yaw
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	add_child(body)
