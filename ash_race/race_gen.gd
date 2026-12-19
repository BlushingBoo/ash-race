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

# Ash is the base race. Cinder is the long descent.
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
	var route_radius := 16.0

	# Open start pad. Spawn sits in clear air above the stone, not inside it.
	_add_landing(pieces, Vector3.ZERO, 0.0, 1.8)
	pieces.append(_piece(LIGHT, Vector3(5.5, 3.4, 0.0), Vector3.ZERO, 1.0))
	_add_rock(pieces, Vector3(7.5, -1.2, 4.0), 0.4, 0.85)
	_add_rock(pieces, Vector3(-6.5, -1.4, -5.0), 1.1, 0.7)

	var first_route := Vector3(cos(angle) * 16.0, -8.0, sin(angle) * 16.0)
	for step_i in 4:
		var t := float(step_i + 1) / 4.0
		var step_pos := Vector3(first_route.x * t, -2.2 - t * 5.2, first_route.z * t)
		_add_landing(pieces, step_pos, angle, 0.72)
		pieces.append(_piece(
			RAMPS[step_i % RAMPS.size()],
			step_pos + Vector3(0.0, -0.4, 0.0),
			Vector3(0.0, angle, 0.0),
			1.6
		))

	var stage := 0
	var centipede_spawn := first_route + Vector3(0.0, 2.0, 0.0)
	while y > -depth:
		stage += 1
		y -= float(spec["step"]) + rng.randf_range(-0.6, 0.6)
		angle += rng.randf_range(0.28, 0.42)
		route_radius = 14.0 + 18.0 * (0.5 + 0.5 * sin(float(stage) * 0.37))
		var pos := Vector3(cos(angle) * route_radius, y, sin(angle) * route_radius)
		_add_landing(pieces, pos, angle, 0.95)
		_add_detail(pieces, rng, pos, angle, stage)

		# Beams and side shelves cross the cave so the middle is climbable.
		if stage % 2 == 0:
			var cross := angle + PI * 0.5
			var beam_y := y - float(spec["step"]) * 0.35
			pieces.append(_piece(
				BEAM,
				Vector3(0.0, beam_y, 0.0),
				Vector3(0.0, cross, 0.15),
				0.85
			))
			var side := Vector3(cos(cross) * 22.0, beam_y - 1.4, sin(cross) * 22.0)
			_add_landing(pieces, side, cross, 0.7)
		if stage % 3 == 0:
			var mid := Vector3(cos(angle + 0.8) * 7.0, y - 2.2, sin(angle + 0.8) * 7.0)
			_add_landing(pieces, mid, angle, 0.62)
			_add_rock(pieces, mid + Vector3(2.4, -0.8, -1.6), angle, 0.55)

		if stage % 8 == 0:
			checkpoints.append(pos + Vector3(0.0, 1.6, 0.0))
			pieces.append(_piece(KILN, pos + Vector3(2.2, 0.15, 0.0), Vector3(0.0, angle, 0.0), 0.85))

		if pickups.size() < int(spec["heals"]) and stage % 7 == 0:
			pickups.append(pos + Vector3(0.0, 1.8, 0.0))

		if stage % 3 == 0:
			pieces.append(_piece(LIGHT, pos + Vector3(0.0, 5.5, 0.0), Vector3.ZERO, 1.1))

	var finish_y := -depth - 16.0
	_add_landing(pieces, Vector3(0.0, finish_y, 0.0), 0.0, 1.4)
	pieces.append(_piece(LIGHT, Vector3(0.0, finish_y + 6.0, 0.0), Vector3.ZERO, 1.4))

	_add_cave(pieces, rng, radius, 22.0, finish_y - 28.0)

	return {
		"seed": seed_value,
		"difficulty": difficulty,
		"name": spec["name"],
		"shaft_radius": radius,
		"top_y": 22.0,
		"bottom_y": finish_y - 28.0,
		"finish_y": finish_y,
		"finish_position": Vector3(0.0, finish_y + 3.0, 0.0),
		"fog": spec["fog"],
		"centipede": spec["centipede"],
		"pieces": pieces,
		"pickups": pickups,
		"checkpoints": checkpoints,
		"spawn": Vector3(0.0, 0.08, 0.0),
		"centipede_spawn": centipede_spawn,
	}

func _add_landing(pieces: Array, center: Vector3, yaw: float, scale: float) -> void:
	# Stone_03 is a low slab about 1.6 m tall. Its top sits just under the stand point.
	pieces.append(_piece(
		"res://Art/Stone_03.glb",
		center + Vector3(0.0, -0.95 * scale, 0.0),
		Vector3(0.0, yaw, 0.0),
		scale
	))
	pieces.append(_piece(
		"res://Art/Stone_03.glb",
		center + Vector3(cos(yaw) * 3.6 * scale, -0.7 * scale, sin(yaw) * 3.6 * scale),
		Vector3(0.0, yaw + 0.7, 0.0),
		scale * 0.62
	))

func _add_rock(pieces: Array, center: Vector3, yaw: float, scale: float) -> void:
	# Rock_02 is several times larger than Rock_01, so it stays a small outcrop.
	var path := ROCKS[0] if scale >= 0.5 else ROCKS[1]
	var use_scale := scale if path == ROCKS[0] else scale * 0.28
	pieces.append(_piece(path, center, Vector3(0.0, yaw, 0.08), use_scale))

func _add_detail(pieces: Array, rng: RandomNumberGenerator, center: Vector3, yaw: float, stage: int) -> void:
	var side := yaw + PI * 0.5
	pieces.append(_piece(
		ARCHES[stage % ARCHES.size()],
		center + Vector3(cos(side) * 6.5, -0.2, sin(side) * 6.5),
		Vector3(0.0, yaw, 0.0),
		rng.randf_range(0.85, 1.15)
	))
	pieces.append(_piece(
		RAMPS[stage % RAMPS.size()],
		center + Vector3(cos(yaw + 0.9) * 3.4, -0.7, sin(yaw + 0.9) * 3.4),
		Vector3(0.0, yaw, 0.0),
		rng.randf_range(1.5, 2.1)
	))
	pieces.append(_piece(
		SPIKE_STONES[stage % SPIKE_STONES.size()],
		center + Vector3(cos(yaw - 1.1) * 5.2, 0.8, sin(yaw - 1.1) * 5.2),
		Vector3(0.9, yaw, 0.2),
		rng.randf_range(0.45, 0.7)
	))
	if stage % 2 == 1:
		pieces.append(_piece(
			ROOTS,
			center + Vector3(cos(yaw + 2.2) * 8.0, 3.2, sin(yaw + 2.2) * 8.0),
			Vector3(0.3, yaw, 0.15),
			rng.randf_range(0.28, 0.42)
		))
	_add_rock(
		pieces,
		center + Vector3(cos(side) * -5.5, -1.6, sin(side) * -5.5),
		yaw,
		rng.randf_range(0.7, 1.05)
	)

func _add_cave(pieces: Array, rng: RandomNumberGenerator, radius: float, top_y: float, bottom_y: float) -> void:
	# Large overlapping rocks form the cavern shell. The thin wall slabs stay outside as a backing.
	var rock_scale := 5.4
	var rock_span := 34.0
	var shell_radius := radius + 8.0
	var rock_count := int(ceil(TAU * shell_radius / rock_span))
	var ring_y := top_y
	var ring := 0
	while ring_y > bottom_y:
		var phase := float(ring) * 0.11
		for s in rock_count:
			var rock_angle := TAU * float(s) / float(rock_count) + phase
			pieces.append(_piece(
				ROCKS[0],
				Vector3(cos(rock_angle) * shell_radius, ring_y - 8.0, sin(rock_angle) * shell_radius),
				Vector3(rng.randf_range(-0.25, 0.25), rock_angle, rng.randf_range(-0.2, 0.2)),
				rock_scale + rng.randf_range(-0.3, 0.4)
			))
			if s % 3 == 0:
				pieces.append(_piece(
					SPIKE_STONES[(s + ring) % SPIKE_STONES.size()],
					Vector3(cos(rock_angle) * (radius - 6.0), ring_y - 6.0, sin(rock_angle) * (radius - 6.0)),
					Vector3(0.4, rock_angle, 0.2),
					rng.randf_range(0.6, 0.95)
				))
			if s % 5 == 0:
				pieces.append(_piece(
					ROOTS,
					Vector3(cos(rock_angle) * (radius - 10.0), ring_y - 2.0, sin(rock_angle) * (radius - 10.0)),
					Vector3(0.4, rock_angle, 0.15),
					rng.randf_range(0.32, 0.48)
				))
		ring += 1
		ring_y -= 22.0

	var wall_scale := 2.4
	var wall_width := WALL_WIDTH * wall_scale
	var wall_height := WALL_HEIGHT * wall_scale
	var wall_radius := radius + 28.0
	var segments := int(ceil(TAU * wall_radius / (wall_width * 0.9)))
	var wall_y := top_y + 8.0
	while wall_y > bottom_y - 8.0:
		for s in segments:
			var wall_angle := TAU * float(s) / float(segments)
			pieces.append(_piece(
				WALL,
				Vector3(cos(wall_angle) * wall_radius, wall_y - wall_height, sin(wall_angle) * wall_radius),
				Vector3(0.0, wall_angle + PI * 0.5, 0.0),
				wall_scale
			))
		wall_y -= wall_height * 0.85

	for ring_i in 5:
		var roof_radius := radius * (0.28 + 0.16 * ring_i)
		var roof_count := 10 + ring_i * 4
		for s in roof_count:
			var roof_angle := TAU * float(s) / float(roof_count) + float(ring_i) * 0.15
			pieces.append(_piece(
				ROCKS[0],
				Vector3(cos(roof_angle) * roof_radius, top_y + 2.0, sin(roof_angle) * roof_radius),
				Vector3(PI, roof_angle, 0.0),
				rng.randf_range(3.6, 4.6)
			))

	for ring_i in 6:
		var floor_radius := radius * (0.08 + 0.15 * ring_i)
		var floor_count := 8 + ring_i * 4
		for s in floor_count:
			var floor_angle := TAU * float(s) / float(floor_count)
			pieces.append(_piece(
				ROCKS[0],
				Vector3(cos(floor_angle) * floor_radius, bottom_y, sin(floor_angle) * floor_radius),
				Vector3(0.0, floor_angle, 0.0),
				rng.randf_range(3.8, 4.8)
			))

func _piece(path: String, position: Vector3, rotation: Vector3, scale: float) -> Dictionary:
	return {"path": path, "position": position, "rotation": rotation, "scale": scale}
