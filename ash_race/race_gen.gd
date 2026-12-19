extends RefCounted

const ROCKS := ["res://Art/Rock_01.glb", "res://Art/Rock_02.glb"]
const MASSES := ["res://Art/Stone_07.glb", "res://Art/Stone_08.glb", "res://Art/Stone_09.glb", "res://Art/Rock_02.glb"]
const SPIKES := ["res://Art/Stone_01.glb", "res://Art/Stone_02.glb", "res://Art/Stone_04.glb"]
const SLABS := ["res://Art/Stone_03.glb", "res://Art/Stone_05.glb", "res://Art/Stone_10.glb"]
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

# Stone_06 is pivoted near one end. Shift it so the long axis sits on the cave.
const BEAM_CENTER_SHIFT := 5.6

const DIFFICULTIES := {
	0: {"name": "Cinder", "depth": 5200.0, "band": 32.0, "radius": 168.0, "shell": 40.0, "heals_every": 150.0, "centipede": false, "fog": 0.0024},
	1: {"name": "Ash", "depth": 2500.0, "band": 20.0, "radius": 152.0, "shell": 26.0, "heals_every": 130.0, "centipede": true, "fog": 0.0032},
	2: {"name": "Nightmare", "depth": 3000.0, "band": 22.0, "radius": 146.0, "shell": 28.0, "heals_every": 140.0, "centipede": true, "fog": 0.004},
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
	var ledges: Array[Vector3] = []

	var spawn := _add_shelf(pieces, rng, 0.35, 0.0, radius, 1.15)
	ledges.append(spawn)

	var y := 0.0
	var band_index := 0
	var last_checkpoint_depth := 0.0
	var last_heal_depth := 0.0
	var next_centipede_depth := 500.0
	var route_angle := 0.35
	while y > -depth:
		band_index += 1
		y -= band + rng.randf_range(-2.4, 2.4)
		var depth_now := -y
		route_angle += rng.randf_range(0.55, 1.15)

		var route := _add_route(pieces, rng, route_angle, y, radius, band_index)
		ledges.append(route)
		var side_angle := route_angle + rng.randf_range(1.7, 2.6)
		var side := _add_route(pieces, rng, side_angle, y - rng.randf_range(2.0, 7.0), radius, band_index + 3)
		ledges.append(side)
		if band_index % 2 == 0:
			var third := _add_route(pieces, rng, route_angle + PI, y - rng.randf_range(1.0, 5.0), radius, band_index + 5)
			ledges.append(third)

		if band_index % 3 == 0:
			_add_span(pieces, rng, route_angle + rng.randf_range(-0.4, 0.4), y - band * 0.4, radius)

		if depth_now - last_checkpoint_depth >= rng.randf_range(320.0, 460.0):
			var checkpoint := _add_checkpoint(pieces, rng, route_angle + 0.4, y - 2.0, radius)
			checkpoints.append(checkpoint)
			ledges.append(checkpoint)
			last_checkpoint_depth = depth_now

		if depth_now - last_heal_depth >= float(spec["heals_every"]):
			pickups.append(route + Vector3(0.0, 1.35, 0.0))
			last_heal_depth = depth_now

		if bool(spec["centipede"]) and depth_now >= next_centipede_depth:
			centipede_spawns.append(side + Vector3(0.0, 1.6, 0.0))
			next_centipede_depth += 1000.0

	var finish_y := -depth - 18.0
	var finish := _add_shelf(pieces, rng, route_angle, finish_y, radius, 1.25)
	_add_cave_shell(pieces, rng, radius, 28.0, finish_y - 36.0, float(spec["shell"]))

	return {
		"seed": seed_value,
		"difficulty": difficulty,
		"name": spec["name"],
		"shaft_radius": radius,
		"top_y": 28.0,
		"bottom_y": finish_y - 36.0,
		"finish_y": finish_y,
		"finish_position": finish + Vector3(0.0, 3.0, 0.0),
		"fog": spec["fog"],
		"centipede": spec["centipede"],
		"centipede_spawns": centipede_spawns,
		"pieces": pieces,
		"pickups": pickups,
		"checkpoints": checkpoints,
		"spawn": spawn + Vector3(0.0, 0.15, 0.0),
	}

func _cave_radius(angle: float, y: float, radius: float) -> float:
	var wobble := sin(angle * 3.0 + y * 0.017) * 11.0
	wobble += sin(angle * 7.0 - y * 0.011) * 6.0
	wobble += cos(angle * 2.0 + y * 0.006) * 8.0
	return radius + wobble

func _point(angle: float, reach: float, y: float) -> Vector3:
	return Vector3(cos(angle) * reach, y, sin(angle) * reach)

func _add_route(pieces: Array, rng: RandomNumberGenerator, angle: float, y: float, radius: float, kind: int) -> Vector3:
	var wall_r := _cave_radius(angle, y, radius)
	var reach := rng.randf_range(radius * 0.58, radius * 0.78)
	var stand := _point(angle, reach, y)
	var wall := _point(angle, wall_r * 0.9, y)
	var span := wall.distance_to(stand)
	var steps := maxi(3, int(ceil(span / 5.2)))
	for step in steps:
		var t := float(step) / float(steps - 1)
		var along := wall.lerp(stand, t)
		pieces.append(_piece(
			"res://Art/Stone_03.glb",
			along + Vector3(0.0, -0.82, 0.0),
			Vector3(rng.randf_range(-0.05, 0.05), angle + rng.randf_range(-0.25, 0.25), rng.randf_range(-0.04, 0.04)),
			rng.randf_range(0.95, 1.25)
		))
		if step == steps - 1:
			pieces.append(_piece(
				SLABS[kind % SLABS.size()],
				along + Vector3(cos(angle + 1.4) * 2.4, -1.15, sin(angle + 1.4) * 2.4),
				Vector3(0.0, angle, 0.0),
				rng.randf_range(0.75, 1.05)
			))
	pieces.append(_piece(
		ROCKS[kind % ROCKS.size()],
		wall + Vector3(0.0, -2.6, 0.0),
		Vector3(rng.randf_range(-0.2, 0.15), angle, rng.randf_range(-0.12, 0.12)),
		rng.randf_range(1.5, 2.4)
	))

	if kind % 2 == 0:
		_add_wall_detail(pieces, rng, angle, y, wall_r, kind)
	match kind % 5:
		0:
			_add_arch(pieces, rng, angle, y, wall_r, reach, kind)
		1:
			pieces.append(_piece(
				RAMPS[kind % RAMPS.size()],
				wall.lerp(stand, 0.55) + Vector3(0.0, -0.4, 0.0),
				Vector3(0.0, angle, rng.randf_range(-0.15, 0.2)),
				rng.randf_range(1.6, 3.4)
			))
		2:
			_add_tunnel(pieces, rng, angle, y, wall_r, reach)
		3:
			pieces.append(_piece(
				ROOTS,
				wall + Vector3(0.0, rng.randf_range(2.0, 6.0), 0.0),
				Vector3(rng.randf_range(0.1, 0.45), angle, rng.randf_range(-0.2, 0.2)),
				rng.randf_range(0.45, 1.15)
			))
		_:
			pieces.append(_piece(
				SPIKES[kind % SPIKES.size()],
				stand + Vector3(cos(angle + 1.2) * 2.4, 0.4, sin(angle + 1.2) * 2.4),
				Vector3(rng.randf_range(0.2, 0.8), angle, rng.randf_range(-0.2, 0.3)),
				rng.randf_range(0.7, 1.8)
			))
	return stand

func _add_arch(pieces: Array, rng: RandomNumberGenerator, angle: float, y: float, wall_r: float, reach: float, kind: int) -> void:
	var arch: String = ARCHES[kind % ARCHES.size()]
	var scale := rng.randf_range(0.48, 0.92)
	if kind % 11 == 0:
		scale = rng.randf_range(1.05, 1.35)
	var mid_reach := lerpf(wall_r * 0.82, reach, 0.45)
	pieces.append(_piece(
		arch,
		_point(angle, mid_reach, y - 0.2),
		Vector3(0.0, angle + PI * 0.5, rng.randf_range(-0.08, 0.08)),
		scale
	))

func _add_tunnel(pieces: Array, rng: RandomNumberGenerator, angle: float, y: float, wall_r: float, reach: float) -> void:
	var length_scale := rng.randf_range(0.7, 1.15)
	var mid := _point(angle, lerpf(wall_r * 0.78, reach, 0.35), y)
	var side := Vector3(-sin(angle), 0.0, cos(angle))
	pieces.append(_piece(WALL, mid + side * 3.4 + Vector3(0.0, -1.2, 0.0), Vector3(0.0, angle, 0.0), length_scale))
	pieces.append(_piece(WALL, mid - side * 3.4 + Vector3(0.0, -1.2, 0.0), Vector3(0.0, angle, 0.0), length_scale))
	pieces.append(_piece(
		"res://Art/Stone_03.glb",
		mid + Vector3(0.0, 4.2 * length_scale, 0.0),
		Vector3(0.0, angle, 0.0),
		rng.randf_range(0.55, 0.8)
	))

func _add_wall_detail(pieces: Array, rng: RandomNumberGenerator, angle: float, y: float, wall_r: float, kind: int) -> void:
	var wall := _point(angle, wall_r * 0.93, y)
	pieces.append(_piece(
		MASSES[kind % MASSES.size()],
		wall + Vector3(0.0, rng.randf_range(-3.0, 1.0), 0.0),
		Vector3(rng.randf_range(-0.25, 0.2), angle + rng.randf_range(-0.4, 0.4), rng.randf_range(-0.2, 0.2)),
		rng.randf_range(0.42, 0.85)
	))
	var spike_count := 1 + (kind % 2)
	for i in spike_count:
		var spike_angle := angle + rng.randf_range(-0.18, 0.18)
		pieces.append(_piece(
			SPIKES[(kind + i) % SPIKES.size()],
			_point(spike_angle, wall_r * rng.randf_range(0.78, 0.92), y + rng.randf_range(-4.0, 5.0)),
			Vector3(rng.randf_range(-0.5, 0.7), spike_angle + rng.randf_range(-0.6, 0.6), rng.randf_range(-0.3, 0.3)),
			rng.randf_range(0.55, 1.7)
		))

func _add_span(pieces: Array, rng: RandomNumberGenerator, angle: float, y: float, radius: float) -> void:
	var left_r := _cave_radius(angle, y, radius)
	var right_r := _cave_radius(angle + PI, y, radius)
	_add_beam(pieces, angle, y, left_r * 0.55, rng.randf_range(1.15, 1.7))
	_add_beam(pieces, angle + PI, y + rng.randf_range(-1.5, 1.5), right_r * 0.5, rng.randf_range(1.05, 1.6))
	pieces.append(_piece(
		"res://Art/Stone_05.glb",
		Vector3(0.0, y - 1.1, 0.0),
		Vector3(0.0, angle, 0.0),
		rng.randf_range(0.9, 1.3)
	))

func _add_beam(pieces: Array, angle: float, y: float, length_reach: float, scale: float) -> void:
	var center := _point(angle, length_reach, y)
	var shift := Vector3(cos(angle), 0.0, sin(angle)) * BEAM_CENTER_SHIFT * scale
	pieces.append(_piece(BEAM, center + shift, Vector3(0.0, angle, rng_sign(angle) * 0.04), scale))

func rng_sign(angle: float) -> float:
	return 1.0 if sin(angle * 3.0) >= 0.0 else -1.0

func _add_shelf(pieces: Array, rng: RandomNumberGenerator, angle: float, y: float, radius: float, scale: float) -> Vector3:
	var wall_r := _cave_radius(angle, y, radius)
	var reach := radius * 0.62
	var stand := _point(angle, reach, y)
	var wall := _point(angle, wall_r * 0.9, y)
	var span := wall.distance_to(stand)
	var steps := maxi(4, int(ceil(span / 5.0)))
	for step in steps:
		var along := wall.lerp(stand, float(step) / float(steps - 1))
		pieces.append(_piece(
			"res://Art/Stone_03.glb",
			along + Vector3(0.0, -0.82, 0.0),
			Vector3(0.0, angle, 0.0),
			scale
		))
	pieces.append(_piece(
		"res://Art/Stone_03.glb",
		stand + Vector3(0.0, -0.82, 0.0),
		Vector3(0.0, angle + 0.4, 0.0),
		scale * 1.15
	))
	pieces.append(_piece(
		ROCKS[0],
		wall + Vector3(0.0, -2.2, 0.0),
		Vector3(0.0, angle, 0.0),
		rng.randf_range(2.2, 3.0)
	))
	return stand

func _add_checkpoint(pieces: Array, rng: RandomNumberGenerator, angle: float, y: float, radius: float) -> Vector3:
	var stand := _add_shelf(pieces, rng, angle, y, radius, 1.05)
	var approach := _add_shelf(pieces, rng, angle + 0.28, y + 7.5, radius, 0.9)
	pieces.append(_piece(KILN, stand + Vector3(2.2, 0.15, 0.4), Vector3(0.0, angle, 0.0), 0.9))
	pieces.append(_piece(LIGHT, stand + Vector3(-1.4, 1.3, 0.6), Vector3.ZERO, 1.15))
	# A short drop from the approach shelf lands on the checkpoint shelf.
	pieces.append(_piece(
		"res://Art/Stone_03.glb",
		approach.lerp(stand, 0.55) + Vector3(0.0, -1.0, 0.0),
		Vector3(0.0, angle, 0.0),
		1.05
	))
	return stand + Vector3(0.0, 0.35, 0.0)

func _add_cave_shell(pieces: Array, rng: RandomNumberGenerator, radius: float, top_y: float, bottom_y: float, step: float) -> void:
	var y := top_y
	var ring := 0
	while y > bottom_y:
		var segments := 9 + (ring % 2)
		var phase := float(ring) * 0.37
		for s in segments:
			var angle := TAU * float(s) / float(segments) + phase
			var wall_r := _cave_radius(angle, y, radius)
			var mass: String = MASSES[(s + ring) % MASSES.size()]
			var mass_scale := rng.randf_range(0.72, 1.15)
			if mass.ends_with("Rock_02.glb") or mass.ends_with("Stone_08.glb"):
				mass_scale = rng.randf_range(0.62, 0.92)
			pieces.append(_piece(
				mass,
				_point(angle, wall_r, y - step * 0.35),
				Vector3(rng.randf_range(-0.28, 0.22), angle + rng.randf_range(-0.5, 0.5), rng.randf_range(-0.18, 0.18)),
				mass_scale
			))
			if s % 3 == 0:
				pieces.append(_piece(
					ROCKS[s % ROCKS.size()],
					_point(angle + 0.12, wall_r - rng.randf_range(2.0, 7.0), y - rng.randf_range(1.0, step * 0.6)),
					Vector3(rng.randf_range(-0.3, 0.3), angle, rng.randf_range(-0.2, 0.2)),
					rng.randf_range(1.6, 2.6)
				))
			if (s + ring) % 4 == 0:
				pieces.append(_piece(
					SPIKES[(s + ring) % SPIKES.size()],
					_point(angle, wall_r * 0.86, y - step * 0.2),
					Vector3(rng.randf_range(0.15, 0.7), angle, rng.randf_range(-0.25, 0.25)),
					rng.randf_range(0.6, 1.5)
				))
		ring += 1
		y -= step

	for roof_i in 4:
		var roof_r := radius * (0.22 + 0.2 * float(roof_i))
		var roof_count := 8 + roof_i * 3
		for s in roof_count:
			var roof_angle := TAU * float(s) / float(roof_count) + float(roof_i) * 0.2
			pieces.append(_piece(
				ROCKS[roof_i % ROCKS.size()],
				_point(roof_angle, roof_r, top_y + rng.randf_range(-1.0, 2.0)),
				Vector3(PI + rng.randf_range(-0.2, 0.2), roof_angle, 0.0),
				rng.randf_range(2.2, 3.6)
			))

	for floor_i in 5:
		var floor_r := radius * (0.1 + 0.16 * float(floor_i))
		var floor_count := 7 + floor_i * 2
		for s in floor_count:
			var floor_angle := TAU * float(s) / float(floor_count)
			pieces.append(_piece(
				MASSES[s % MASSES.size()],
				_point(floor_angle, floor_r, bottom_y),
				Vector3(rng.randf_range(-0.1, 0.1), floor_angle, 0.0),
				rng.randf_range(0.7, 1.15)
			))

func _piece(path: String, position: Vector3, rotation: Vector3, scale: float) -> Dictionary:
	return {"path": path, "position": position, "rotation": rotation, "scale": scale}
