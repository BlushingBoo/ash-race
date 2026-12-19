extends RefCounted

const ROCKS := ["res://Art/Rock_01.glb", "res://Art/Rock_02.glb"]
const WALL := "res://Art/BlockoutMeshes/Wall.glb"
const KILN := "res://Art/Ancient_Kiln.glb"
const LIGHT := "res://Art/Pyrelight.tscn"

const WALL_WIDTH := 32.14
const WALL_HEIGHT := 15.98

# Ash is the base race. Cinder is the long descent the user asked for.
const DIFFICULTIES := {
	0: {"name": "Cinder", "depth": 5200.0, "step": 11.0, "radius": 170.0, "shelf": 11.0, "heals": 14, "centipede": false, "fog": 0.0024},
	1: {"name": "Ash", "depth": 2500.0, "step": 10.5, "radius": 150.0, "shelf": 9.5, "heals": 8, "centipede": true, "fog": 0.0032},
	2: {"name": "Nightmare", "depth": 3000.0, "step": 9.5, "radius": 140.0, "shelf": 8.0, "heals": 6, "centipede": true, "fog": 0.004},
}

func difficulty_name(difficulty: int) -> String:
	var spec: Dictionary = DIFFICULTIES.get(difficulty, DIFFICULTIES[1])
	return String(spec["name"])

func generate(seed_value: int, difficulty: int) -> Dictionary:
	var spec: Dictionary = DIFFICULTIES.get(difficulty, DIFFICULTIES[1])
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value

	var radius: float = spec["radius"]
	var depth: float = spec["depth"]
	var pieces: Array = []
	var pickups: Array = []
	var checkpoints: Array = []
	var angle := rng.randf() * TAU
	var y := 0.0
	var shelf_radius := radius - 22.0

	# Open start pad. Nothing else is allowed near the spawn.
	pieces.append(_piece(ROCKS[0], Vector3(0.0, -3.2, 0.0), Vector3.ZERO, 4.2))
	pieces.append(_piece(LIGHT, Vector3(0.0, 7.0, 0.0), Vector3.ZERO, 1.4))
	var bridge_steps := int(ceil(shelf_radius / 12.0))
	for b in bridge_steps:
		var t := float(b + 1) / float(bridge_steps)
		pieces.append(_piece(
			ROCKS[b % ROCKS.size()],
			Vector3(cos(angle) * shelf_radius * t, -2.2 - t * 2.0, sin(angle) * shelf_radius * t),
			Vector3(0.0, angle, 0.0),
			2.4
		))

	var stage := 0
	while y > -depth:
		stage += 1
		y -= float(spec["step"]) + rng.randf_range(-0.8, 0.8)
		angle += rng.randf_range(0.06, 0.11)
		var pos := Vector3(cos(angle) * shelf_radius, y, sin(angle) * shelf_radius)
		_add_shelf(pieces, rng, pos, angle, float(spec["shelf"]))

		# A hook rock between shelves keeps the drop catchable.
		var mid_angle := angle - 0.18
		pieces.append(_piece(
			ROCKS[stage % ROCKS.size()],
			Vector3(cos(mid_angle) * (shelf_radius - 4.0), y + float(spec["step"]) * 0.45, sin(mid_angle) * (shelf_radius - 4.0)),
			Vector3(rng.randf_range(-0.15, 0.15), mid_angle, 0.0),
			rng.randf_range(1.6, 2.2)
		))

		if stage % 8 == 0:
			checkpoints.append(pos + Vector3(0.0, 3.4, 0.0))
			pieces.append(_piece(KILN, pos + Vector3(0.0, 0.4, 0.0), Vector3(0.0, angle, 0.0), 1.2))

		if pickups.size() < int(spec["heals"]) and stage % 7 == 0:
			pickups.append(pos + Vector3(0.0, 2.6, 0.0))

		if stage % 3 == 0:
			pieces.append(_piece(LIGHT, pos + Vector3(0.0, 6.5, 0.0), Vector3.ZERO, 1.3))

	var finish_y := -depth - 16.0
	pieces.append(_piece(ROCKS[1], Vector3(0.0, finish_y - 3.0, 0.0), Vector3.ZERO, 6.0))
	pieces.append(_piece(LIGHT, Vector3(0.0, finish_y + 8.0, 0.0), Vector3.ZERO, 1.8))

	_add_cave(pieces, rng, radius, 28.0, finish_y - 30.0)

	return {
		"seed": seed_value,
		"difficulty": difficulty,
		"name": spec["name"],
		"shaft_radius": radius,
		"top_y": 28.0,
		"bottom_y": finish_y - 30.0,
		"finish_y": finish_y,
		"finish_position": Vector3(0.0, finish_y + 5.0, 0.0),
		"fog": spec["fog"],
		"centipede": spec["centipede"],
		"pieces": pieces,
		"pickups": pickups,
		"checkpoints": checkpoints,
		"spawn": Vector3(0.0, 6.5, 0.0),
		"centipede_spawn": Vector3(shelf_radius, 10.0, 8.0),
	}

func _add_shelf(pieces: Array, rng: RandomNumberGenerator, center: Vector3, yaw: float, spread: float) -> void:
	pieces.append(_piece(
		ROCKS[rng.randi() % ROCKS.size()],
		center + Vector3(0.0, -2.4, 0.0),
		Vector3(0.0, yaw, 0.0),
		rng.randf_range(2.6, 3.1)
	))
	for i in 3:
		var local := yaw + TAU * float(i) / 3.0 + rng.randf_range(-0.2, 0.2)
		pieces.append(_piece(
			ROCKS[(i + 1) % ROCKS.size()],
			center + Vector3(cos(local) * spread, -2.8, sin(local) * spread),
			Vector3(rng.randf_range(-0.08, 0.08), local, rng.randf_range(-0.08, 0.08)),
			rng.randf_range(1.8, 2.4)
		))

func _add_cave(pieces: Array, rng: RandomNumberGenerator, radius: float, top_y: float, bottom_y: float) -> void:
	var wall_scale := 2.8
	var wall_width := WALL_WIDTH * wall_scale
	var wall_height := WALL_HEIGHT * wall_scale
	var wall_radius := radius + 6.0
	var segments := int(ceil(TAU * wall_radius / (wall_width * 0.62)))
	var ring := 0
	var ring_y := top_y
	while ring_y > bottom_y:
		var phase := float(ring) * 0.17
		for s in segments:
			var wall_angle := TAU * float(s) / float(segments) + phase
			pieces.append(_piece(
				WALL,
				Vector3(cos(wall_angle) * wall_radius, ring_y - wall_height, sin(wall_angle) * wall_radius),
				Vector3(0.0, wall_angle + PI * 0.5, 0.0),
				wall_scale
			))
			# Inner rock skin breaks up the repeated wall slabs and seals leftover gaps.
			var skin_angle := wall_angle + rng.randf_range(-0.05, 0.05)
			var skin_radius := radius - rng.randf_range(1.0, 6.0)
			pieces.append(_piece(
				ROCKS[(s + ring) % ROCKS.size()],
				Vector3(cos(skin_angle) * skin_radius, ring_y - wall_height * rng.randf_range(0.35, 0.7), sin(skin_angle) * skin_radius),
				Vector3(rng.randf_range(-0.25, 0.25), skin_angle + rng.randf_range(-0.4, 0.4), rng.randf_range(-0.2, 0.2)),
				rng.randf_range(4.2, 6.4)
			))
		ring += 1
		ring_y -= wall_height * 0.72

	for ring_i in 5:
		var roof_radius := radius * (0.12 + 0.18 * ring_i)
		var roof_count := 7 + ring_i * 3
		for s in roof_count:
			var roof_angle := TAU * float(s) / float(roof_count) + float(ring_i) * 0.2
			pieces.append(_piece(
				ROCKS[s % ROCKS.size()],
				Vector3(cos(roof_angle) * roof_radius, top_y - 2.0, sin(roof_angle) * roof_radius),
				Vector3(PI, roof_angle, 0.0),
				rng.randf_range(5.5, 7.0)
			))

	for ring_i in 6:
		var floor_radius := radius * (0.1 + 0.15 * ring_i)
		var floor_count := 6 + ring_i * 3
		for s in floor_count:
			var floor_angle := TAU * float(s) / float(floor_count)
			pieces.append(_piece(
				ROCKS[(s + 1) % ROCKS.size()],
				Vector3(cos(floor_angle) * floor_radius, bottom_y, sin(floor_angle) * floor_radius),
				Vector3(0.0, floor_angle, 0.0),
				rng.randf_range(6.0, 7.5)
			))

func _piece(path: String, position: Vector3, rotation: Vector3, scale: float) -> Dictionary:
	return {"path": path, "position": position, "rotation": rotation, "scale": scale}
