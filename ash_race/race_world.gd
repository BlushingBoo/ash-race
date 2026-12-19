extends Node3D

signal finished
signal fell_out
signal checkpoint_reached(stand: Vector3)

var layout: Dictionary = {}
var checkpoints: Array[Vector3] = []
var last_checkpoint: Vector3 = Vector3(0.0, 0.08, 0.0)
var _finish_armed := false
var _centipedes: Array[Node3D] = []
var _packed_cache: Dictionary = {}

func build(p_layout: Dictionary) -> void:
	layout = p_layout
	name = "AshRaceWorld"
	checkpoints.clear()
	for point in layout["checkpoints"]:
		checkpoints.append(point)
	checkpoints.append(layout["spawn"])

	_add_environment()
	_add_closed_collision()
	for piece in layout["pieces"]:
		_spawn_piece(piece)
	for pickup_position in layout["pickups"]:
		_spawn_pickup(pickup_position)
	for stand in layout["checkpoints"]:
		_add_checkpoint_area(stand)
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

func _add_checkpoint_area(stand: Vector3) -> void:
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 4
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 3.6
	shape.shape = sphere
	area.add_child(shape)
	area.position = stand
	area.body_entered.connect(func(body: Node3D):
		if body == Game.climber and body.global_position.distance_to(stand) < 4.2:
			last_checkpoint = stand
			checkpoint_reached.emit(stand)
	)
	add_child(area)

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

func _lift_clear_of_geometry(climber: Node3D) -> void:
	if climber == null or not is_instance_valid(climber):
		return
	if not is_inside_tree():
		return
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_instance_valid(climber) or not is_inside_tree():
		return
	var space := get_world_3d().direct_space_state
	if space == null:
		return
	var shape := CapsuleShape3D.new()
	shape.radius = 0.54
	shape.height = 1.68
	for i in 24:
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = shape
		query.transform = Transform3D(Basis.IDENTITY, climber.global_position)
		query.collision_mask = 1
		if climber is CollisionObject3D:
			query.exclude = [climber.get_rid()]
		if space.intersect_shape(query, 1).is_empty():
			layout["spawn"] = climber.global_position
			last_checkpoint = climber.global_position
			return
		climber.global_position.y += 0.45
	layout["spawn"] = climber.global_position
	last_checkpoint = climber.global_position

func note_checkpoint(player_position: Vector3) -> void:
	for point in checkpoints:
		if player_position.distance_to(point) < 4.0 and abs(player_position.y - point.y) < 2.4:
			if point.y < last_checkpoint.y - 0.5:
				last_checkpoint = point
				checkpoint_reached.emit(point)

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
