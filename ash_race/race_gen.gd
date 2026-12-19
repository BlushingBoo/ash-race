extends RefCounted

const ROCKS := ["res://Art/Rock_01.glb", "res://Art/Rock_02.glb"]
const STONES := [
	"res://Art/Stone_01.glb", "res://Art/Stone_02.glb", "res://Art/Stone_03.glb",
	"res://Art/Stone_04.glb", "res://Art/Stone_05.glb", "res://Art/Stone_06.glb",
]
const WALL := "res://Art/BlockoutMeshes/Wall.glb"
const KILN := "res://Art/Ancient_Kiln.glb"
const LIGHT := "res://Art/Pyrelight.tscn"

const WALL_WIDTH := 32.14
const WALL_HEIGHT := 15.98

const DIFFICULTIES := {
	0: {"name": "Cinder", "stages": 18, "drop": 16.0, "radius": 160.0, "depth_pad": 40.0, "heals": 6, "centipede": false, "fog": 0.004},
	1: {"name": "Ash", "stages": 28, "drop": 18.0, "radius": 190.0, "depth_pad": 50.0, "heals": 5, "centipede": true, "fog": 0.006},
	2: {"name": "Nightmare", "stages": 38, "drop": 20.0, "radius": 220.0, "depth_pad": 60.0, "heals": 3, "centipede": true, "fog": 0.008},
}

func difficulty_name(difficulty: int) -> String:
	var spec: Dictionary = DIFFICULTIES.get(difficulty, DIFFICULTIES[1])
	return String(spec["name"])

func generate(seed_value: int, difficulty: int) -> Dictionary:
	var spec: Dictionary = DIFFICULTIES.get(difficulty, DIFFICULTIES[1])
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value

	var radius: float = spec["radius"]
	var pieces: Array = []
	var pickups: Array = []
	var checkpoints: Array = []
	var angle := rng.randf() * TAU
	var y := 0.0

	_add_shelf(pieces, rng, Vector3(0.0, 0.0, 0.0), 0.0, 7.5)

	for i in int(spec["stages"]):
		y -= float(spec["drop"]) + rng.randf_range(-2.0, 2.0)
		angle += rng.randf_range(-0.55, 0.55)
		var shelf_radius := radius - 28.0
		var pos := Vector3(cos(angle) * shelf_radius, y, sin(angle) * shelf_radius)
		_add_shelf(pieces, rng, pos, angle, 5.5 if difficulty < 2 else 4.4)

		if i % 4 == 3:
			checkpoints.append(pos + Vector3(0.0, 3.0, 0.0))
			pieces.append(_piece(KILN, pos + Vector3(cos(angle + 0.5) * 6.0, 0.2, sin(angle + 0.5) * 6.0), Vector3(0, angle, 0), 1.4))

		if pickups.size() < int(spec["heals"]) and i % 3 == 1:
			pickups.append(pos + Vector3(0.0, 2.2, 0.0))

		if i % 2 == 0:
			pieces.append(_piece(LIGHT, pos + Vector3(0.0, 8.0, 0.0), Vector3.ZERO, 1.6))

	var finish_y := y - 22.0
	_add_shelf(pieces, rng, Vector3(0.0, finish_y, 0.0), 0.0, 9.0)
	pieces.append(_piece(LIGHT, Vector3(0.0, finish_y + 10.0, 0.0), Vector3.ZERO, 2.0))

	var top_y := 36.0
	var bottom_y := finish_y - float(spec["depth_pad"])
	_add_cave(pieces, rng, radius, top_y, bottom_y)

	return {
		"seed": seed_value,
		"difficulty": difficulty,
		"name": spec["name"],
		"shaft_radius": radius,
		"top_y": top_y,
		"bottom_y": bottom_y,
		"finish_y": finish_y,
		"finish_position": Vector3(0.0, finish_y + 4.0, 0.0),
		"fog": spec["fog"],
		"centipede": spec["centipede"],
		"pieces": pieces,
		"pickups": pickups,
		"checkpoints": checkpoints,
		"spawn": Vector3(0.0, 12.0, 0.0),
		"centipede_spawn": Vector3(radius - 36.0, 16.0, 0.0),
	}

func _add_shelf(pieces: Array, rng: RandomNumberGenerator, center: Vector3, yaw: float, spread: float) -> void:
	for i in 5:
		var local := yaw + TAU * float(i) / 5.0
		var path: String = ROCKS[rng.randi() % ROCKS.size()]
		pieces.append(_piece(
			path,
			center + Vector3(cos(local) * spread, -1.2, sin(local) * spread),
			Vector3(0.0, local, 0.0),
			rng.randf_range(2.2, 2.8)
		))
	pieces.append(_piece(ROCKS[0], center + Vector3(0.0, -1.6, 0.0), Vector3(0.0, yaw, 0.0), 3.2))

func _add_cave(pieces: Array, rng: RandomNumberGenerator, radius: float, top_y: float, bottom_y: float) -> void:
	var wall_scale := 2.4
	var wall_width := WALL_WIDTH * wall_scale
	var wall_height := WALL_HEIGHT * wall_scale
	var wall_radius := radius + 8.0
	var segments := int(ceil(TAU * wall_radius / (wall_width * 0.72)))
	var ring_y := top_y
	while ring_y > bottom_y:
		for s in segments:
			var wall_angle := TAU * float(s) / float(segments)
			pieces.append(_piece(
				WALL,
				Vector3(cos(wall_angle) * wall_radius, ring_y - wall_height, sin(wall_angle) * wall_radius),
				Vector3(0.0, wall_angle + PI * 0.5, 0.0),
				wall_scale
			))
			if s % 2 == 0:
				var rock_angle := wall_angle + 0.08
				pieces.append(_piece(
					ROCKS[s % ROCKS.size()],
					Vector3(cos(rock_angle) * (radius - 2.0), ring_y - wall_height * 0.55, sin(rock_angle) * (radius - 2.0)),
					Vector3(rng.randf_range(-0.2, 0.2), rock_angle, rng.randf_range(-0.15, 0.15)),
					rng.randf_range(5.5, 7.5)
				))
		ring_y -= wall_height * 0.78

	var roof_rings := 4
	for ring in roof_rings:
		var roof_radius := radius * (0.2 + 0.22 * ring)
		var roof_count := 8 + ring * 4
		for s in roof_count:
			var roof_angle := TAU * float(s) / float(roof_count)
			pieces.append(_piece(
				ROCKS[s % ROCKS.size()],
				Vector3(cos(roof_angle) * roof_radius, top_y - 4.0, sin(roof_angle) * roof_radius),
				Vector3(PI, roof_angle, 0.0),
				6.5
			))

	var floor_rings := 5
	for ring in floor_rings:
		var floor_radius := radius * (0.15 + 0.18 * ring)
		var floor_count := 6 + ring * 4
		for s in floor_count:
			var floor_angle := TAU * float(s) / float(floor_count)
			pieces.append(_piece(
				ROCKS[(s + 1) % ROCKS.size()],
				Vector3(cos(floor_angle) * floor_radius, bottom_y, sin(floor_angle) * floor_radius),
				Vector3(0.0, floor_angle, 0.0),
				7.0
			))

func _piece(path: String, position: Vector3, rotation: Vector3, scale: float) -> Dictionary:
	return {"path": path, "position": position, "rotation": rotation, "scale": scale}
