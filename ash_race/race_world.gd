extends Node3D

signal finished
signal fell_out
signal checkpoint_reached(stand: Vector3)

var layout: Dictionary = {}
var checkpoints: Array[Vector3] = []
var _checkpoint_entries: Array[Dictionary] = []
var _triggered_checkpoints: Dictionary = {}
var last_checkpoint: Vector3 = Vector3(0.0, 0.08, 0.0)
var _finish_armed := false
var _centipedes: Array[Node3D] = []
var _packed_cache: Dictionary = {}

func build(p_layout: Dictionary) -> void:
	layout = p_layout
	name = "AshRaceWorld"
	checkpoints.clear()
	_checkpoint_entries.clear()
	_triggered_checkpoints.clear()
	for entry in layout["checkpoints"]:
		var stand_pos: Vector3 = entry["stand"] if entry is Dictionary else entry
		var kiln_pos: Vector3 = entry["kiln"] if entry is Dictionary else stand_pos
		checkpoints.append(stand_pos)
		_checkpoint_entries.append({"stand": stand_pos, "kiln": kiln_pos})

	_add_environment()
	_add_closed_collision()
	for piece in layout["pieces"]:
		_spawn_piece(piece)
	for pickup_position in layout["pickups"]:
		_spawn_pickup(pickup_position)
	for idx in _checkpoint_entries.size():
		_add_checkpoint_area(idx, _checkpoint_entries[idx])
	_add_finish()
	_add_catch_floor()

	var climber: Node3D = load("res://scenes/climber.tscn").instantiate()
	climber.name = "Climber"
	add_child(climber)
	climber.position = layout["spawn"]
	last_checkpoint = layout["spawn"]

	if layout["centipede"]:
		for spawn in layout["centipede_spawns"]:
			var centipede: Node3D = load("res://scenes/centipede.tscn").instantiate()
			centipede.name = "RaceCentipede"
			add_child(centipede)
			centipede.position = spawn
			centipede.set_meta("race_spawn", spawn)
			_centipedes.append(centipede)

func _ready() -> void:
	var climber := get_node_or_null("Climber")
	if climber:
		_lift_clear_of_geometry(climber)

func arm_finish() -> void:
	_finish_armed = true

func _physics_process(delta: float) -> void:
	if Game.climber == null:
		return
	_pin_centipedes()
	for centipede in _centipedes:
		if centipede == null or not is_instance_valid(centipede):
			continue
		if centipede.global_position.distance_to(Game.climber.global_position) > 120.0:
			continue
		_chase_player(centipede, delta)

func _pin_centipedes() -> void:
	var spawn: Vector3 = layout.get("spawn", Vector3.ZERO)
	for centipede in _centipedes:
		if centipede == null or not is_instance_valid(centipede):
			continue
		var home: Vector3 = centipede.get_meta("race_spawn", centipede.global_position)
		var near_start := centipede.global_position.y > -420.0 or centipede.global_position.distance_to(spawn) < 90.0
		var bound_radius: float = float(layout.get("max_radius", float(layout["shaft_radius"]) + 12.0))
		var left_cave := Vector2(centipede.global_position.x, centipede.global_position.z).length() > bound_radius + 8.0
		if near_start or left_cave:
			centipede.global_position = home
	if Game.centipedes == null:
		return
	for registered in Game.centipedes:
		if registered == null or not is_instance_valid(registered):
			continue
		if registered.global_position.distance_to(spawn) < 90.0 and _centipedes.size() > 0:
			registered.global_position = _centipedes[0].get_meta("race_spawn", _centipedes[0].global_position)

func _chase_player(centipede: Node3D, delta: float) -> void:
	var player: Vector3 = Game.climber.global_position
	var radius: float = float(layout["shaft_radius"]) - 4.0
	var flat := Vector3(player.x, 0.0, player.z)
	if flat.length() < 1.0:
		flat = Vector3(radius, 0.0, 0.0)
	else:
		flat = flat.normalized() * min(flat.length() + 2.0, radius)
	var target := Vector3(flat.x, player.y + 4.0, flat.z)
	var speed := 7.0
	if Game.active_balance_settings:
		speed = float(Game.active_balance_settings.centipede_movement_speed_close)
	var offset := target - centipede.global_position
	if offset.length() < 0.2:
		return
	centipede.global_position += offset.normalized() * speed * delta

func _add_environment() -> void:
	var env: Node = load("res://scenes/world_environment.tscn").instantiate()
	add_child(env)
	if env is WorldEnvironment and env.environment:
		env.environment.fog_density = float(layout["fog"])
		env.environment.background_color = Color(0.01, 0.009, 0.008)
		env.environment.ambient_light_energy = 0.42

	var sun := DirectionalLight3D.new()
	sun.light_energy = 0.32
	sun.light_color = Color(0.62, 0.56, 0.48)
	sun.rotation_degrees = Vector3(-80.0, 20.0, 0.0)
	add_child(sun)

func _add_closed_collision() -> void:
	var radius: float = float(layout.get("max_radius", float(layout["shaft_radius"]) + 12.0))
	var top: float = layout["top_y"]
	var bottom: float = layout["bottom_y"]
	var height: float = top - bottom + 8.0
	var mid_y: float = (top + bottom) * 0.5
	for i in 24:
		var angle := TAU * float(i) / 24.0
		_box(
			Vector3(cos(angle) * (radius + 10.0), mid_y, sin(angle) * (radius + 10.0)),
			Vector3(8.0, height, TAU * (radius + 10.0) / 24.0 + 6.0),
			Vector3(0.0, -angle, 0.0)
		)
	_box(Vector3(0.0, top + 2.0, 0.0), Vector3(radius * 2.5, 4.0, radius * 2.5), Vector3.ZERO)
	_box(Vector3(0.0, bottom - 2.0, 0.0), Vector3(radius * 2.5, 4.0, radius * 2.5), Vector3.ZERO)

func _add_landing(landing: Dictionary) -> void:
	_box(landing["position"], landing["size"], Vector3(0.0, float(landing["yaw"]), 0.0))

func _load_packed(path: String) -> PackedScene:
	if _packed_cache.has(path):
		return _packed_cache[path]
	if not ResourceLoader.exists(path):
		_packed_cache[path] = null
		return null
	var packed: PackedScene = load(path)
	_packed_cache[path] = packed
	return packed

func _spawn_piece(piece: Dictionary) -> void:
	var path := String(piece["path"])
	if piece.has("transform"):
		_spawn_transform(path, piece["transform"])
		return
	var s = piece["scale"]
	var scale_vec: Vector3 = s if s is Vector3 else Vector3.ONE * float(s)
	_spawn_scene(path, piece["position"], piece["rotation"], scale_vec)

func _spawn_pickup(pos: Vector3) -> void:
	var packed := _load_packed("res://Treasure_Pickup.tscn")
	if packed == null:
		return
	var pickup: Node3D = packed.instantiate()
	add_child(pickup)
	pickup.position = pos

func _spawn_transform(path: String, xform: Transform3D) -> void:
	var packed := _load_packed(path)
	if packed == null:
		return
	var node: Node3D = packed.instantiate()
	add_child(node)
	node.transform = xform
	_set_piece_collision(node)

func _spawn_scene(path: String, pos: Vector3, rot: Vector3, scale_val) -> void:
	var packed := _load_packed(path)
	if packed == null:
		return
	var node: Node3D = packed.instantiate()
	add_child(node)
	node.position = pos
	node.rotation = rot
	node.scale = scale_val if scale_val is Vector3 else Vector3.ONE * float(scale_val)
	_set_piece_collision(node)

func _set_piece_collision(node: Node) -> void:
	if node is CollisionObject3D:
		node.collision_layer = 1
		node.collision_mask = 1
	for child in node.get_children():
		_set_piece_collision(child)

func _add_checkpoint_area(idx: int, entry: Dictionary) -> void:
	var kiln_pos: Vector3 = entry["kiln"]
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 4
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 6.5
	shape.shape = sphere
	area.add_child(shape)
	area.position = kiln_pos + Vector3(0.0, 1.8, 0.0)
	area.body_entered.connect(func(body: Node3D):
		if body == Game.climber:
			_trigger_checkpoint(idx)
	)
	add_child(area)

	# Campaign-matched kiln glow lighting the kiln base and surrounding cyan flowers.
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.20, 0.65, 0.56)
	glow.light_energy = 3.6
	glow.omni_range = 14.0
	glow.position = kiln_pos + Vector3(0.0, 3.45, 0.0)
	add_child(glow)

	var pool := SpotLight3D.new()
	pool.light_color = Color(0.53, 1.0, 0.87)
	pool.light_energy = 24.0
	pool.spot_range = 6.2
	pool.spot_angle = 62.0
	pool.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	pool.position = kiln_pos + Vector3(0.0, 2.35, 0.0)
	add_child(pool)

func _trigger_checkpoint(idx: int) -> void:
	if _triggered_checkpoints.has(idx):
		return
	if idx < 0 or idx >= _checkpoint_entries.size():
		return
	_triggered_checkpoints[idx] = true
	var stand: Vector3 = _checkpoint_entries[idx]["stand"]
	last_checkpoint = stand
	checkpoint_reached.emit(stand)

func _add_finish() -> void:
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 4
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(28.0, 8.0, 28.0)
	shape.shape = box
	area.add_child(shape)
	area.position = layout["finish_position"]
	area.body_entered.connect(func(body: Node3D):
		if _finish_armed and body == Game.climber:
			finished.emit()
	)
	add_child(area)
	var beacon := OmniLight3D.new()
	beacon.light_color = Color(1.0, 0.62, 0.28)
	beacon.light_energy = 2.8
	beacon.omni_range = 48.0
	beacon.position = layout["finish_position"] + Vector3(0.0, 4.0, 0.0)
	add_child(beacon)

func _add_catch_floor() -> void:
	var kill := Area3D.new()
	kill.collision_layer = 0
	kill.collision_mask = 4
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	var catch_r: float = float(layout.get("max_radius", float(layout["shaft_radius"]) + 12.0))
	box.size = Vector3(catch_r * 2.4, 2.4, catch_r * 2.4)
	shape.shape = box
	kill.add_child(shape)
	kill.position = Vector3(0.0, float(layout["bottom_y"]) - 10.0, 0.0)
	kill.body_entered.connect(func(body: Node3D):
		if body == Game.climber:
			fell_out.emit()
	)
	add_child(kill)

func safe_stand_position(pos: Vector3, climber: Node3D = null) -> Vector3:
	if not is_inside_tree():
		return pos
	var space := get_world_3d().direct_space_state
	if space == null:
		return pos
	var shape := CapsuleShape3D.new()
	shape.radius = 0.54
	shape.height = 1.68
	var test := pos
	for i in 24:
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = shape
		query.transform = Transform3D(Basis.IDENTITY, test)
		query.collision_mask = 1
		if climber is CollisionObject3D:
			query.exclude = [climber.get_rid()]
		if space.intersect_shape(query, 1).is_empty():
			return test
		test.y += 0.45
	return test

func _lift_clear_of_geometry(climber: Node3D) -> void:
	if climber == null or not is_instance_valid(climber):
		return
	if not is_inside_tree():
		return
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_instance_valid(climber) or not is_inside_tree():
		return
	var cleared := safe_stand_position(climber.global_position, climber)
	climber.global_position = cleared
	layout["spawn"] = cleared
	last_checkpoint = cleared

func note_checkpoint(player_position: Vector3) -> void:
	for idx in _checkpoint_entries.size():
		if _triggered_checkpoints.has(idx):
			continue
		var kiln_pos: Vector3 = _checkpoint_entries[idx]["kiln"]
		if player_position.distance_to(kiln_pos + Vector3(0.0, 1.5, 0.0)) < 6.5 and absf(player_position.y - kiln_pos.y) < 4.5:
			_trigger_checkpoint(idx)

func _box(pos: Vector3, size: Vector3, rot: Vector3) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 1
	body.position = pos
	body.rotation = rot
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	add_child(body)
