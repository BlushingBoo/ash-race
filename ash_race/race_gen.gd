extends RefCounted

const ROCKS := ["res://Art/Rock_01.glb", "res://Art/Rock_02.glb"]
const SPIKE_STONES := [
	"res://Art/Stone_01.glb",
	"res://Art/Stone_02.glb",
	"res://Art/Stone_06.glb",
]
const ARCHES := [
	"res://Art/BlockoutMeshes/Arch.glb",
	"res://Art/BlockoutMeshes/Arch2.glb",
	"res://Art/BlockoutMeshes/Arch3.glb",
]
const RAMPS := [
	"res://Art/BlockoutMeshes/Ramp1.glb",
	"res://Art/BlockoutMeshes/Ramp3.glb",
	"res://Art/BlockoutMeshes/Ramp5.glb",
]
const ROOTS := "res://Art/Roots.glb"
const BEAM := "res://Art/Stone_06.glb"
const WALL := "res://Art/BlockoutMeshes/Wall.glb"
const KILN := "res://Art/Ancient_Kiln.glb"
const LIGHT := "res://Art/Pyrelight.tscn"

const WALL_WIDTH := 32.14
const WALL_HEIGHT := 15.98

const DIFFICULTIES := {
	0: {"name": "Cinder", "depth": 5200.0, "band": 18.0, "radius": 170.0, "heals": 14, "centipede": false, "fog": 0.0024},
	1: {"name": "Ash", "depth": 2500.0, "band": 16.0, "radius": 155.0, "heals": 8, "centipede": true, "fog": 0.0032},
	2: {"name": "Nightmare", "depth": 3000.0, "band": 15.0, "radius": 145.0, "heals": 6, "centipede": true, "fog": 0.004},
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
	var band: float = spec["band"]
	var pieces: Array = []
	var pickups: Array = []
	var checkpoints: Array = []
	var centipede_spawns: Array = []

	_add_landing(pieces, Vector3.ZERO, 0.0, 1.7)

	var y := 0.0
	var band_index := 0
	var last_checkpoint_depth := 0.0
	var next_centipede_depth := 500.0
	while y > -depth:
		band_index += 1
		y -= band + rng.randf_range(-1.2, 1.2)
		var depth_now := -y
		var path_count := 3
		var band_points: Array[Vector3] = []
		for path_i in path_count:
			var path_angle := rng.randf() * TAU
			var path_radius := rng.randf_range(18.0, radius * 0.78)
			if path_i == 0:
				path_radius = rng.randf_range(radius * 0.62, radius * 0.82)
			elif path_i == 1:
				path_radius = rng.randf_range(16.0, radius * 0.34)
			var point := Vector3(cos(path_angle) * path_radius, y + rng.randf_range(-1.5, 1.5), sin(path_angle) * path_radius)
			band_points.append(point)
			_add_landing(pieces, point, path_angle, rng.randf_range(1.15, 1.55))
			_add_detail(pieces, rng, point, path_angle, band_index + path_i)

		# Sideways links between the paths in this band.
		for link_i in band_points.size():
			var from_point: Vector3 = band_points[link_i]
			var to_point: Vector3 = band_points[(link_i + 1) % band_points.size()]
			var mid := (from_point + to_point) * 0.5
			var yaw := atan2(to_point.z - from_point.z, to_point.x - from_point.x)
			pieces.append(_piece(BEAM, mid + Vector3(0.0, 0.4, 0.0), Vector3(0.0, yaw, 0.0), 0.72))
			_add_landing(pieces, mid + Vector3(0.0, 0.3, 0.0), yaw, 0.85)

		# Offset shelves close most of a straight drop. The open side rotates each band.
		var open_angle := float(band_index) * 0.9
		var shelf_y := y - band * 0.35
		if band_index % 2 == 0:
			var shelf_radius := 16.0
			while shelf_radius < radius * 0.9:
				var shelf_steps: int = maxi(6, int(round(TAU * shelf_radius / 16.0)))
				for shelf_i in shelf_steps:
					var shelf_angle := TAU * float(shelf_i) / float(shelf_steps) + open_angle
					var delta_angle: float = abs(wrapf(shelf_angle - open_angle, -PI, PI))
					if delta_angle < 0.3:
						continue
					var shelf := Vector3(cos(shelf_angle) * shelf_radius, shelf_y, sin(shelf_angle) * shelf_radius)
					_add_rock(pieces, shelf + Vector3(0.0, -1.6, 0.0), shelf_angle, 4.8)
				shelf_radius += 22.0
			_add_rock(pieces, Vector3(cos(open_angle + PI) * 6.0, shelf_y, sin(open_angle + PI) * 6.0), open_angle, 4.4)

		if depth_now - last_checkpoint_depth >= 360.0:
			var checkpoint: Vector3 = band_points[0] + Vector3(0.0, 1.4, 0.0)
			checkpoints.append(checkpoint)
			pieces.append(_piece(KILN, band_points[0] + Vector3(2.4, 0.2, 0.0), Vector3.ZERO, 0.85))
			pieces.append(_piece(LIGHT, checkpoint + Vector3(0.0, 1.1, 0.0), Vector3.ZERO, 1.2))
			last_checkpoint_depth = depth_now

		if pickups.size() < int(spec["heals"]) and band_index % 4 == 0:
			pickups.append(band_points[1] + Vector3(0.0, 1.6, 0.0))

		if bool(spec["centipede"]) and depth_now >= next_centipede_depth:
			centipede_spawns.append(band_points[0] + Vector3(0.0, 1.5, 0.0))
			next_centipede_depth += 1000.0

	var finish_y := -depth - 16.0
	_add_landing(pieces, Vector3(0.0, finish_y, 0.0), 0.0, 1.6)
	_add_cave(pieces, rng, radius, 24.0, finish_y - 28.0)

	return {
		"seed": seed_value,
		"difficulty": difficulty,
		"name": spec["name"],
		"shaft_radius": radius,
		"top_y": 24.0,
		"bottom_y": finish_y - 28.0,
		"finish_y": finish_y,
		"finish_position": Vector3(0.0, finish_y + 3.0, 0.0),
		"fog": spec["fog"],
		"centipede": spec["centipede"],
		"centipede_spawns": centipede_spawns,
		"pieces": pieces,
		"pickups": pickups,
		"checkpoints": checkpoints,
		"spawn": Vector3(0.0, 0.08, 0.0),
	}

func _add_landing(pieces: Array, center: Vector3, yaw: float, scale: float) -> void:
	pieces.append(_piece(
		"res://Art/Stone_03.glb",
		center + Vector3(0.0, -0.9 * scale, 0.0),
		Vector3(0.0, yaw, 0.0),
		scale
	))
	pieces.append(_piece(
		"res://Art/Stone_03.glb",
		center + Vector3(cos(yaw) * 3.2 * scale, -0.65 * scale, sin(yaw) * 3.2 * scale),
		Vector3(0.0, yaw + 0.5, 0.0),
		scale * 0.7
	))

func _add_rock(pieces: Array, center: Vector3, yaw: float, scale: float) -> void:
	pieces.append(_piece(ROCKS[0], center, Vector3(0.0, yaw, 0.06), scale))

func _add_detail(pieces: Array, rng: RandomNumberGenerator, center: Vector3, yaw: float, stage: int) -> void:
	pieces.append(_piece(
		RAMPS[stage % RAMPS.size()],
		center + Vector3(cos(yaw + 0.8) * 4.2, -0.5, sin(yaw + 0.8) * 4.2),
		Vector3(0.0, yaw, 0.0),
		rng.randf_range(1.4, 2.0)
	))
	pieces.append(_piece(
		SPIKE_STONES[stage % SPIKE_STONES.size()],
		center + Vector3(cos(yaw - 1.0) * 5.0, 0.6, sin(yaw - 1.0) * 5.0),
		Vector3(0.5, yaw, 0.15),
		rng.randf_range(0.5, 0.8)
	))
	if stage % 2 == 0:
		pieces.append(_piece(
			ROOTS,
			center + Vector3(cos(yaw + 2.0) * 6.5, 2.4, sin(yaw + 2.0) * 6.5),
			Vector3(0.25, yaw, 0.1),
			rng.randf_range(0.3, 0.45)
		))

func _add_cave(pieces: Array, rng: RandomNumberGenerator, radius: float, top_y: float, bottom_y: float) -> void:
	var rock_scale := 5.2
	var rock_span := 40.0
	var shell_radius := radius + 10.0
	var rock_count := int(ceil(TAU * shell_radius / rock_span))
	var ring_y := top_y
	var ring := 0
	while ring_y > bottom_y:
		var phase := float(ring) * 0.13
		for s in rock_count:
			var rock_angle := TAU * float(s) / float(rock_count) + phase
			pieces.append(_piece(
				ROCKS[0],
				Vector3(cos(rock_angle) * shell_radius, ring_y - 7.0, sin(rock_angle) * shell_radius),
				Vector3(rng.randf_range(-0.2, 0.2), rock_angle, rng.randf_range(-0.15, 0.15)),
				rock_scale + rng.randf_range(-0.2, 0.3)
			))
			# Ledges on the inner face make the outer wall part of the route.
			if ring % 2 == 0 and s % 3 == 0:
				var ledge_radius := radius * 0.8
				_add_landing(
					pieces,
					Vector3(cos(rock_angle) * ledge_radius, ring_y - 10.0, sin(rock_angle) * ledge_radius),
					rock_angle,
					1.05
				)
		ring += 1
		ring_y -= 22.0

	var wall_scale := 2.3
	var wall_width := WALL_WIDTH * wall_scale
	var wall_height := WALL_HEIGHT * wall_scale
	var wall_radius := radius + 30.0
	var segments := int(ceil(TAU * wall_radius / (wall_width * 0.85)))
	var wall_y := top_y + 6.0
	while wall_y > bottom_y - 6.0:
		for s in segments:
			var wall_angle := TAU * float(s) / float(segments)
			pieces.append(_piece(
				WALL,
				Vector3(cos(wall_angle) * wall_radius, wall_y - wall_height, sin(wall_angle) * wall_radius),
				Vector3(0.0, wall_angle + PI * 0.5, 0.0),
				wall_scale
			))
		wall_y -= wall_height * 0.82

	for ring_i in 5:
		var roof_radius := radius * (0.3 + 0.15 * ring_i)
		var roof_count := 9 + ring_i * 3
		for s in roof_count:
			var roof_angle := TAU * float(s) / float(roof_count)
			pieces.append(_piece(
				ROCKS[0],
				Vector3(cos(roof_angle) * roof_radius, top_y + 1.0, sin(roof_angle) * roof_radius),
				Vector3(PI, roof_angle, 0.0),
				rng.randf_range(3.4, 4.4)
			))

	for ring_i in 6:
		var floor_radius := radius * (0.08 + 0.14 * ring_i)
		var floor_count := 7 + ring_i * 3
		for s in floor_count:
			var floor_angle := TAU * float(s) / float(floor_count)
			pieces.append(_piece(
				ROCKS[0],
				Vector3(cos(floor_angle) * floor_radius, bottom_y, sin(floor_angle) * floor_radius),
				Vector3.ZERO,
				rng.randf_range(3.6, 4.6)
			))

func _piece(path: String, position: Vector3, rotation: Vector3, scale: float) -> Dictionary:
	return {"path": path, "position": position, "rotation": rotation, "scale": scale}
