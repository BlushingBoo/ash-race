extends RefCounted

const ROCKS := ["res://Art/Rock_01.glb", "res://Art/Rock_02.glb"]
const MASSES := ["res://Art/Stone_07.glb", "res://Art/Stone_08.glb", "res://Art/Stone_09.glb"]
const SPIKES := ["res://Art/Stone_01.glb", "res://Art/Stone_02.glb", "res://Art/Stone_04.glb"]
const ARCHES := [
	"res://Art/BlockoutMeshes/Arch.glb",
	"res://Art/BlockoutMeshes/Arch2.glb",
	"res://Art/BlockoutMeshes/Arch3.glb",
]
const RAMPS := [
	"res://Art/BlockoutMeshes/Ramp1.glb",
	"res://Art/BlockoutMeshes/Ramp3.glb",
]
const ROOTS := "res://Art/Roots.glb"
const BEAM := "res://Art/Stone_06.glb"
const WALL := "res://Art/BlockoutMeshes/Wall.glb"
const LEDGE := "res://Art/Stone_03.glb"
const KILN := "res://Art/Ancient_Kiln.glb"
const LIGHT := "res://Art/Pyrelight.tscn"
const BEAM_CENTER_SHIFT := 5.6

const THEMES := ["gallery", "roots", "spans", "chimney", "deep"]

const DIFFICULTIES := {
	0: {"name": "Cinder", "depth": 5200.0, "band": 24.0, "radius": 158.0, "heals_every": 150.0, "centipede": false, "fog": 0.0015},
	1: {"name": "Ash", "depth": 2500.0, "band": 18.0, "radius": 146.0, "heals_every": 120.0, "centipede": true, "fog": 0.0017},
	2: {"name": "Nightmare", "depth": 3000.0, "band": 20.0, "radius": 138.0, "heals_every": 140.0, "centipede": true, "fog": 0.002},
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
	var theme_span := 420.0
	var theme_shift := seed_value % THEMES.size()

	var spawn := _add_shelf(pieces, 0.2, 0.0, radius, 1.2)
	_add_theme_piece(pieces, "gallery", 0.2, -6.0, radius, 0)

	var y := 0.0
	var band_index := 0
	var last_checkpoint_depth := 0.0
	var last_heal_depth := 0.0
	var next_centipede_depth := 500.0
	var route_angle := 0.2
	while y > -depth:
		band_index += 1
		y -= band
		var depth_now := -y
		var theme := _theme_at(depth_now, theme_span, theme_shift)
		route_angle += 0.42 if theme != "chimney" else 0.28
		var route := _add_theme_route(pieces, theme, route_angle, y, radius, band_index)
		if band_index % 2 == 0:
			_add_theme_piece(pieces, theme, route_angle + 1.7, y - 3.0, radius, band_index)
		if band_index % 3 == 0 and theme != "spans":
			_add_beam(pieces, route_angle + 0.8, y - 2.0, radius * 0.36, 1.2)
			pieces.append(_piece(LEDGE, _point(route_angle + 0.8, radius * 0.22, y - 2.2), Vector3(0.0, route_angle, 0.0), 1.15))

		if depth_now - last_checkpoint_depth >= 360.0:
			var checkpoint := _add_checkpoint(pieces, route_angle + 0.35, y - 1.0, radius)
			checkpoints.append(checkpoint)
			last_checkpoint_depth = depth_now

		if depth_now - last_heal_depth >= float(spec["heals_every"]):
			pickups.append(route + Vector3(0.0, 1.2, 0.0))
			last_heal_depth = depth_now

		if band_index % 4 == 0:
			pieces.append(_piece(LIGHT, route + Vector3(0.0, 2.4, 0.0), Vector3.ZERO, 1.0))

		if bool(spec["centipede"]) and depth_now >= next_centipede_depth:
			centipede_spawns.append(route + Vector3(0.0, 1.4, 0.0))
			next_centipede_depth += 1000.0

	var finish_y := -depth - 16.0
	var finish := _add_shelf(pieces, route_angle, finish_y, radius, 1.25)
	var shell_scale := 2.15 if depth > 4000.0 else 1.72
	_add_visible_shell(pieces, rng, radius, 26.0, finish_y - 30.0, shell_scale)

	return {
		"seed": seed_value,
		"difficulty": difficulty,
		"name": spec["name"],
		"shaft_radius": radius,
		"top_y": 26.0,
		"bottom_y": finish_y - 30.0,
		"finish_y": finish_y,
		"finish_position": finish + Vector3(0.0, 2.4, 0.0),
		"fog": spec["fog"],
		"centipede": spec["centipede"],
		"centipede_spawns": centipede_spawns,
		"pieces": pieces,
		"pickups": pickups,
		"checkpoints": checkpoints,
		"spawn": spawn + Vector3(0.0, 0.2, 0.0),
		"themes": THEMES,
	}

func _theme_at(depth_now: float, theme_span: float, theme_shift: int) -> String:
	var index := int(floor(depth_now / theme_span)) + theme_shift
	return THEMES[index % THEMES.size()]

func _cave_radius(angle: float, y: float, radius: float) -> float:
	return radius + sin(angle * 2.0 + y * 0.01) * 7.0 + cos(angle * 3.0 - y * 0.007) * 4.0

func _point(angle: float, reach: float, y: float) -> Vector3:
	return Vector3(cos(angle) * reach, y, sin(angle) * reach)

func _add_theme_route(pieces: Array, theme: String, angle: float, y: float, radius: float, band_index: int) -> Vector3:
	var reach := radius * 0.62
	if theme == "chimney":
		reach = radius * 0.48
	elif theme == "spans":
		reach = radius * 0.7
	var stand := _add_wall_ledge(pieces, angle, y, radius, reach)
	_add_theme_piece(pieces, theme, angle, y, radius, band_index)
	return stand

func _add_theme_piece(pieces: Array, theme: String, angle: float, y: float, radius: float, band_index: int) -> void:
	var wall_r := _cave_radius(angle, y, radius)
	var wall := _point(angle, wall_r * 0.86, y)
	match theme:
		"gallery":
			var arch: String = ARCHES[band_index % ARCHES.size()]
			var arch_scale := 0.62 if band_index % 4 != 0 else 1.05
			pieces.append(_piece(arch, wall.lerp(_point(angle, radius * 0.55, y), 0.45), Vector3(0.0, angle + PI * 0.5, 0.0), arch_scale))
		"roots":
			pieces.append(_piece(ROOTS, wall + Vector3(0.0, 4.0, 0.0), Vector3(0.25, angle, 0.08), 0.7 if band_index % 3 != 0 else 1.05))
			pieces.append(_piece(SPIKES[band_index % SPIKES.size()], wall + Vector3(0.0, 1.2, 0.0), Vector3(0.4, angle, 0.1), 1.1))
		"spans":
			_add_beam(pieces, angle, y - 1.5, radius * 0.42, 1.35)
			if band_index % 2 == 0:
				_add_beam(pieces, angle + PI, y - 2.2, radius * 0.38, 1.25)
				pieces.append(_piece(LEDGE, Vector3(0.0, y - 2.4, 0.0), Vector3(0.0, angle, 0.0), 1.2))
		"chimney":
			pieces.append(_piece(MASSES[band_index % MASSES.size()], _point(angle, wall_r * 0.72, y - 2.0), Vector3(0.1, angle, 0.0), 0.55))
			pieces.append(_piece(WALL, wall.lerp(_point(angle, radius * 0.4, y), 0.35) + Vector3(0.0, -2.0, 0.0), Vector3(0.0, angle, 0.0), 0.85))
		_:
			pieces.append(_piece(MASSES[band_index % MASSES.size()], wall + Vector3(0.0, -3.0, 0.0), Vector3(0.05, angle, 0.0), 0.7))
			pieces.append(_piece(RAMPS[band_index % RAMPS.size()], wall.lerp(_point(angle, radius * 0.58, y), 0.5), Vector3(0.0, angle, 0.0), 2.4))
			if band_index % 3 == 0:
				pieces.append(_piece(ARCHES[2], _point(angle, radius * 0.5, y), Vector3(0.0, angle + PI * 0.5, 0.0), 0.8))

func _add_wall_ledge(pieces: Array, angle: float, y: float, radius: float, reach: float) -> Vector3:
	var wall_r := _cave_radius(angle, y, radius)
	var stand := _point(angle, reach, y)
	var wall := _point(angle, wall_r * 0.9, y)
	var span := wall.distance_to(stand)
	var steps := maxi(3, int(ceil(span / 5.0)))
	for step in steps:
		var along := wall.lerp(stand, float(step) / float(steps - 1))
		pieces.append(_piece(LEDGE, along + Vector3(0.0, -0.82, 0.0), Vector3(0.0, angle, 0.0), 1.05))
	pieces.append(_piece(ROCKS[0], wall + Vector3(0.0, -2.4, 0.0), Vector3(0.0, angle, 0.0), 1.8))
	return stand

func _add_shelf(pieces: Array, angle: float, y: float, radius: float, scale: float) -> Vector3:
	var stand := _add_wall_ledge(pieces, angle, y, radius, radius * 0.58)
	pieces.append(_piece(LEDGE, stand + Vector3(0.0, -0.82, 0.0), Vector3(0.0, angle + 0.5, 0.0), scale))
	return stand

func _add_checkpoint(pieces: Array, angle: float, y: float, radius: float) -> Vector3:
	var stand := _add_shelf(pieces, angle, y, radius, 1.15)
	var approach := _add_shelf(pieces, angle + 0.22, y + 6.5, radius, 1.0)
	pieces.append(_piece(LEDGE, approach.lerp(stand, 0.5) + Vector3(0.0, -0.9, 0.0), Vector3(0.0, angle, 0.0), 1.1))
	pieces.append(_piece(KILN, stand + Vector3(2.0, 0.1, 0.3), Vector3(0.0, angle, 0.0), 0.9))
	pieces.append(_piece(LIGHT, stand + Vector3(-1.2, 1.4, 0.4), Vector3.ZERO, 1.15))
	return stand + Vector3(0.0, 0.3, 0.0)

func _add_beam(pieces: Array, angle: float, y: float, length_reach: float, scale: float) -> void:
	var center := _point(angle, length_reach, y)
	var shift := Vector3(cos(angle), 0.0, sin(angle)) * BEAM_CENTER_SHIFT * scale
	pieces.append(_piece(BEAM, center + shift, Vector3(0.0, angle, 0.0), scale))

func _add_visible_shell(pieces: Array, rng: RandomNumberGenerator, radius: float, top_y: float, bottom_y: float, wall_scale: float) -> void:
	var wall_width := 32.14 * wall_scale
	var wall_height := 15.98 * wall_scale
	var y := top_y
	var ring := 0
	while y > bottom_y:
		var sample_r := _cave_radius(0.0, y, radius)
		var segments := int(ceil(TAU * sample_r / (wall_width * 0.78)))
		var phase := float(ring) * 0.11
		for s in segments:
			var angle := TAU * float(s) / float(segments) + phase
			var wall_r := _cave_radius(angle, y, radius) + rng.randf_range(1.0, 4.0)
			var scale := wall_scale + rng.randf_range(-0.12, 0.14)
			pieces.append(_piece(
				WALL,
				_point(angle, wall_r, y - wall_height),
				Vector3(rng.randf_range(-0.04, 0.04), angle + PI * 0.5 + rng.randf_range(-0.06, 0.06), rng.randf_range(-0.03, 0.03)),
				scale
			))
			if (s + ring) % 2 == 0:
				pieces.append(_piece(
					MASSES[(s + ring) % MASSES.size()] if s % 4 == 0 else "res://Art/Rock_02.glb",
					_point(angle + 0.03, wall_r - rng.randf_range(4.0, 8.0), y - wall_height * rng.randf_range(0.28, 0.62)),
					Vector3(rng.randf_range(-0.2, 0.15), angle + rng.randf_range(-0.35, 0.35), rng.randf_range(-0.1, 0.1)),
					rng.randf_range(0.55, 0.9) if s % 4 == 0 else rng.randf_range(0.7, 1.05)
				))
		ring += 1
		y -= wall_height * 0.86

	for roof_i in 3:
		var roof_r := radius * (0.25 + 0.22 * float(roof_i))
		var roof_count := 8 + roof_i * 2
		for s in roof_count:
			var roof_angle := TAU * float(s) / float(roof_count)
			pieces.append(_piece(ROCKS[roof_i % 2], _point(roof_angle, roof_r, top_y), Vector3(PI, roof_angle, 0.0), 2.6))

	for floor_i in 4:
		var floor_r := radius * (0.12 + 0.18 * float(floor_i))
		var floor_count := 6 + floor_i * 2
		for s in floor_count:
			var floor_angle := TAU * float(s) / float(floor_count)
			pieces.append(_piece(MASSES[s % MASSES.size()], _point(floor_angle, floor_r, bottom_y), Vector3.ZERO, 0.85))

func _piece(path: String, position: Vector3, rotation: Vector3, scale: float) -> Dictionary:
	return {"path": path, "position": position, "rotation": rotation, "scale": scale}
