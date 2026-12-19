extends Node3D

signal finished
signal fell_out

var layout: Dictionary = {}
var checkpoints: Array[Vector3] = []
var last_checkpoint: Vector3 = Vector3(0.0, 1.4, 0.0)
var _finish_armed := false

func build(p_layout: Dictionary) -> void:
	layout = p_layout
	name = "AshRaceWorld"
	checkpoints.clear()

	_add_environment()
	_add_shaft()
	for ledge in layout["ledges"]:
		_add_ledge(ledge)
	_add_finish()
	_add_catch_floor()

	var climber_scene: PackedScene = load("res://scenes/climber.tscn")
	var climber: Node3D = climber_scene.instantiate()
	climber.name = "Climber"
	add_child(climber)
	climber.global_position = layout["spawn"]

	if layout["centipede"]:
		var bug_scene: PackedScene = load("res://scenes/centipede.tscn")
		var bug: Node3D = bug_scene.instantiate()
		bug.name = "RaceCentipede"
		add_child(bug)
		bug.global_position = Vector3(layout["shaft_radius"] - 3.0, 2.2, 0.0)

func arm_finish() -> void:
	_finish_armed = true

func _add_environment() -> void:
	var env_scene: PackedScene = load("res://scenes/world_environment.tscn")
	var env: Node = env_scene.instantiate()
	add_child(env)
	if env is WorldEnvironment and env.environment:
		env.environment.fog_density = float(layout["fog"])
		env.environment.background_color = Color(0.02, 0.018, 0.016)
		env.environment.ambient_light_energy = 0.22

	var sun := DirectionalLight3D.new()
	sun.light_energy = float(layout["light"]) * 0.35
	sun.light_color = Color(0.72, 0.66, 0.58)
	sun.rotation_degrees = Vector3(-70.0, 30.0, 0.0)
	add_child(sun)

func _add_shaft() -> void:
	var radius: float = layout["shaft_radius"]
	var top: float = layout["top_y"]
	var bottom: float = layout["bottom_y"]
	var height: float = top - bottom
	var mid_y: float = (top + bottom) * 0.5
	var segments := 18
	for i in segments:
		var angle := TAU * float(i) / float(segments)
		var wall := _static_box(
			Vector3(cos(angle) * (radius + 0.6), mid_y, sin(angle) * (radius + 0.6)),
			Vector3(2.2, height, TAU * radius / float(segments) + 0.4),
			angle,
			Color(0.16, 0.14, 0.13)
		)
		wall.name = "Wall%d" % i

func _add_ledge(ledge: Dictionary) -> void:
	var color := Color(0.28, 0.24, 0.2)
	if ledge.get("beam", false):
		color = Color(0.22, 0.18, 0.14)
	elif ledge.get("start", false):
		color = Color(0.32, 0.27, 0.22)
	elif ledge.get("finish", false):
		color = Color(0.38, 0.22, 0.14)
	var body := _static_box(ledge["position"], ledge["size"], float(ledge["yaw"]), color)
	if ledge.get("checkpoint", false) or ledge.get("start", false):
		var stand: Vector3 = ledge["position"] + Vector3(0.0, float(ledge["size"].y) * 0.5 + 1.2, 0.0)
		checkpoints.append(stand)
		if ledge.get("start", false):
			last_checkpoint = stand
	if not ledge.get("beam", false) and not ledge.get("start", false):
		var lamp := OmniLight3D.new()
		lamp.light_color = Color(1.0, 0.72, 0.42)
		lamp.light_energy = float(layout["light"])
		lamp.omni_range = 11.0
		lamp.position = ledge["position"] + Vector3(0.0, 1.4, 0.0)
		add_child(lamp)

func _add_finish() -> void:
	var area := Area3D.new()
	area.name = "FinishGate"
	area.collision_layer = 0
	area.collision_mask = 4
	area.monitoring = true
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(8.0, 3.0, 8.0)
	shape.shape = box
	area.add_child(shape)
	area.position = Vector3(0.0, float(layout["finish_y"]) + 1.6, 0.0)
	area.body_entered.connect(_on_finish_body)
	add_child(area)

	var beacon := OmniLight3D.new()
	beacon.light_color = Color(1.0, 0.45, 0.2)
	beacon.light_energy = 3.2
	beacon.omni_range = 16.0
	beacon.position = Vector3(0.0, float(layout["finish_y"]) + 2.4, 0.0)
	add_child(beacon)

func _add_catch_floor() -> void:
	_static_box(
		Vector3(0.0, float(layout["bottom_y"]) + 0.4, 0.0),
		Vector3(float(layout["shaft_radius"]) * 2.2, 0.8, float(layout["shaft_radius"]) * 2.2),
		0.0,
		Color(0.08, 0.07, 0.06)
	)
	var kill := Area3D.new()
	kill.collision_layer = 0
	kill.collision_mask = 4
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(float(layout["shaft_radius"]) * 2.4, 2.0, float(layout["shaft_radius"]) * 2.4)
	shape.shape = box
	kill.add_child(shape)
	kill.position = Vector3(0.0, float(layout["bottom_y"]) + 1.6, 0.0)
	kill.body_entered.connect(_on_catch_body)
	add_child(kill)

func note_checkpoint(player_position: Vector3) -> void:
	var best := last_checkpoint
	var best_drop := 9999.0
	for point in checkpoints:
		if point.y <= player_position.y + 1.5 and player_position.y - point.y < best_drop and player_position.distance_to(point) < 8.0:
			best = point
			best_drop = player_position.y - point.y
	last_checkpoint = best

func _on_finish_body(body: Node3D) -> void:
	if _finish_armed and body == Game.climber:
		finished.emit()

func _on_catch_body(body: Node3D) -> void:
	if body == Game.climber:
		fell_out.emit()

func _static_box(pos: Vector3, size: Vector3, yaw: float, color: Color) -> StaticBody3D:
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

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.92
	mesh_instance.material_override = mat
	body.add_child(mesh_instance)

	add_child(body)
	return body
