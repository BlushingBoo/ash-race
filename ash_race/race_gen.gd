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
const SLAB := "res://Art/Stone_05.glb"
const BROKEN := "res://Art/Stone_10.glb"
const KILN := "res://Art/Ancient_Kiln.glb"
const LIGHT := "res://Art/Pyrelight.tscn"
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
	var pieces: Array = []
	var pickups: Array = []
	var checkpoints: Array = []
	var centipede_spawns: Array = []
	var theme_span := 420.0
	var theme_shift := seed_value % THEMES.size()
	var bay_height := 52.0

	var spawn := _spawn_shelf(pieces, 0.2, 0.0, radius)
	_break_shaft(pieces, rng, 0.2, -16.0, radius, 0)

	var y := 0.0
	var bay := 0
	var angle := 0.2
	var last_stand := spawn
	var last_checkpoint_depth := 0.0
	var last_heal_depth := 0.0
	var next_centipede_depth := 500.0
	var shelf_y := -14.0
	var shelf_index := 0
	while y > -depth:
		bay += 1
		y -= bay_height
		var depth_now := -y
		var theme := _theme_at(depth_now, theme_span, theme_shift)
		angle = fposmod(angle + rng.randf_range(0.75, 1.65), TAU)
		var stand := _build_bay(pieces, rng, theme, angle, y, radius, bay, false)
		_link_stands(pieces, last_stand, stand, angle)
		last_stand = stand
		if bay % 2 == 0:
			_break_shaft(pieces, rng, angle, y + 18.0, radius, bay)
		while shelf_y > y and shelf_y > -depth:
			_shelf_layer(pieces, rng, shelf_y, radius, shelf_index)
			shelf_index += 1
			shelf_y -= 32.0

		if depth_now - last_checkpoint_depth >= 340.0:
			var checkpoint := _add_checkpoint(pieces, stand, angle)
			checkpoints.append(checkpoint)
			last_checkpoint_depth = depth_now

		if depth_now - last_heal_depth >= float(spec["heals_every"]):
			pickups.append(stand + Vector3(0.0, 1.3, 0.0))
			last_heal_depth = depth_now

		if bay % 2 == 0:
			pieces.append(_piece(LIGHT, stand + Vector3(0.0, 2.8, 0.0), Vector3.ZERO, 1.05))

		if bool(spec["centipede"]) and depth_now >= next_centipede_depth:
			centipede_spawns.append(stand + Vector3(0.0, 1.6, 0.0))
			next_centipede_depth += 1000.0

	var finish_y := -depth - 16.0
	var finish := _spawn_shelf(pieces, angle, finish_y, radius)
	var wall_scale := 3.15 if depth > 4000.0 else 2.2
	_add_visible_shell(pieces, radius, 26.0, finish_y - 30.0, wall_scale)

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
		"spawn": spawn + Vector3(0.0, 0.85, 0.0),
		"themes": THEMES,
	}

func _theme_at(depth_now: float, theme_span: float, theme_shift: int) -> String:
	var index := int(floor(depth_now / theme_span)) + theme_shift
	return THEMES[index % THEMES.size()]

func _point(angle: float, reach: float, y: float) -> Vector3:
	return Vector3(cos(angle) * reach, y, sin(angle) * reach)

func _yaw_radial(angle: float) -> float:
	# Godot yaw turns local +X toward -Z, while cave angle turns toward +Z.
	return -angle

func _yaw_tangent(angle: float) -> float:
	return -angle - PI * 0.5

func _spawn_shelf(pieces: Array, angle: float, y: float, radius: float) -> Vector3:
	var stand := _point(angle, radius * 0.7, y)
	_anchor(pieces, angle, y, radius, 0)
	pieces.append(_piece(ROCKS[1], _point(angle, radius * 0.8, y - 4.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.05))
	pieces.append(_piece(SLAB, _point(angle + 0.16, radius * 0.78, y - 2.4), Vector3(0.0, _yaw_radial(angle), 0.0), 1.35))
	pieces.append(_piece(LEDGE, stand + Vector3(0.0, -0.7, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.7))
	return stand

func _build_bay(pieces: Array, rng: RandomNumberGenerator, theme: String, angle: float, y: float, radius: float, bay: int, quiet: bool) -> Vector3:
	_anchor(pieces, angle, y, radius, bay)
	var stand_angle := angle + rng.randf_range(-0.16, 0.16)
	var stand := _point(stand_angle, radius * rng.randf_range(0.46, 0.6), y - 10.0)
	match theme:
		"gallery":
			_gallery(pieces, rng, angle, y, radius, bay)
		"roots":
			_roots(pieces, rng, angle, y, radius, bay)
		"spans":
			_spans(pieces, rng, angle, y, radius, bay)
		"chimney":
			_chimney(pieces, rng, angle, y, radius, bay)
		_:
			_deep(pieces, rng, angle, y, radius, bay)
	pieces.append(_piece(ROCKS[bay % 2], _point(angle, radius * 0.74, y - 6.0), Vector3(0.0, _yaw_radial(angle), 0.0), 0.95 if bay % 2 == 0 else 1.25))
	pieces.append(_piece(SLAB, stand + Vector3(3.2, -2.6, 1.4), Vector3(0.05, _yaw_radial(stand_angle), 0.0), 1.2))
	pieces.append(_piece(LEDGE, stand + Vector3(0.0, -0.7, 0.0), Vector3(0.0, _yaw_radial(stand_angle), 0.0), 1.4))
	if not quiet:
		_crossing(pieces, angle + rng.randf_range(-0.4, 0.4), y - 24.0, radius, bay)
		if bay % 2 == 1:
			_side_growth(pieces, rng, angle + PI * rng.randf_range(0.75, 1.2), y - 16.0, radius, bay)
	return stand

func _anchor(pieces: Array, angle: float, y: float, radius: float, bay: int) -> void:
	var wall := _point(angle, radius * 0.88, y - 4.0)
	var mass: String = MASSES[bay % MASSES.size()]
	var scale := 0.85 if mass.ends_with("Stone_08.glb") else 1.15
	pieces.append(_piece(mass, wall, Vector3(0.04, _yaw_radial(angle), 0.0), scale))
	pieces.append(_piece(ROCKS[bay % 2], wall + Vector3(0.0, -6.0, 0.0), Vector3(0.0, _yaw_radial(angle + 0.35), 0.0), 1.35 if bay % 2 == 0 else 0.85))

func _link_stands(pieces: Array, from_stand: Vector3, to_stand: Vector3, angle: float) -> void:
	var drop := from_stand.y - to_stand.y
	var steps := maxi(2, int(ceil(drop / 12.0)))
	for step in range(1, steps):
		var t := float(step) / float(steps)
		var along := from_stand.lerp(to_stand, t)
		var side := Vector3(-sin(angle), 0.0, cos(angle)) * (6.0 if step % 2 == 0 else -5.0)
		var path := SLAB if step % 2 == 0 else LEDGE
		pieces.append(_piece(path, along + side + Vector3(0.0, -0.8, 0.0), Vector3(0.04, _yaw_radial(angle), 0.0), 1.4))
	var mid := from_stand.lerp(to_stand, 0.55)
	pieces.append(_piece(RAMPS[1], mid + Vector3(0.0, -1.6, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), 4.4))

func _gallery(pieces: Array, rng: RandomNumberGenerator, angle: float, y: float, radius: float, bay: int) -> void:
	pieces.append(_piece(ARCHES[bay % ARCHES.size()], _point(angle - 0.12, radius * 0.72, y - 2.0), Vector3(0.0, _yaw_tangent(angle), 0.0), 4.2))
	pieces.append(_piece(ARCHES[(bay + 1) % ARCHES.size()], _point(angle + 0.16, radius * 0.68, y - 8.0), Vector3(0.0, _yaw_tangent(angle + 0.16), 0.0), 3.4))
	pieces.append(_piece(SLAB, _point(angle, radius * 0.64, y - 7.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.8))
	pieces.append(_piece(BROKEN, _point(angle - 0.28, radius * 0.52, y - 16.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.05))
	pieces.append(_piece(SPIKES[bay % SPIKES.size()], _point(angle + 0.3, radius * 0.78, y - 1.0), Vector3(0.15, _yaw_radial(angle), 0.0), 1.6))
	pieces.append(_piece(LEDGE, _point(angle + 0.1, radius * 0.5, y - 20.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.45))
	if rng.randf() > 0.35:
		pieces.append(_piece(ARCHES[(bay + 2) % ARCHES.size()], _point(angle + 1.05, radius * 0.7, y - 12.0), Vector3(0.0, _yaw_tangent(angle + 1.05), 0.0), 3.1))
		pieces.append(_piece(MASSES[bay % MASSES.size()], _point(angle + 1.05, radius * 0.84, y - 10.0), Vector3(0.0, _yaw_radial(angle + 1.05), 0.0), 0.7))

func _roots(pieces: Array, rng: RandomNumberGenerator, angle: float, y: float, radius: float, bay: int) -> void:
	pieces.append(_piece(ROOTS, _point(angle, radius * 0.82, y + 7.0), Vector3(0.25, _yaw_radial(angle), 0.08), 1.9))
	pieces.append(_piece(ROOTS, _point(angle + 0.34, radius * 0.68, y + 2.0), Vector3(-0.2, _yaw_radial(angle + 0.34), 0.0), 1.45))
	pieces.append(_piece(SLAB, _point(angle + 0.1, radius * 0.62, y - 8.0), Vector3(0.06, _yaw_radial(angle), 0.0), 1.6))
	pieces.append(_piece(BROKEN, _point(angle - 0.22, radius * 0.5, y - 16.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.0))
	pieces.append(_piece(SPIKES[bay % SPIKES.size()], _point(angle + 0.4, radius * 0.58, y - 12.0), Vector3(0.35, _yaw_radial(angle), 0.0), 1.35))
	pieces.append(_piece(LEDGE, _point(angle - 0.08, radius * 0.42, y - 22.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.4))
	if rng.randf() > 0.3:
		pieces.append(_piece(ROOTS, _point(angle + 1.2, radius * 0.8, y + 4.0), Vector3(0.12, _yaw_radial(angle + 1.2), 0.0), 1.35))
		pieces.append(_piece(MASSES[(bay + 1) % MASSES.size()], _point(angle + 1.2, radius * 0.86, y - 6.0), Vector3(0.0, _yaw_radial(angle + 1.2), 0.0), 0.68))

func _spans(pieces: Array, rng: RandomNumberGenerator, angle: float, y: float, radius: float, bay: int) -> void:
	_add_beam(pieces, angle, y - 4.0, radius, 2.4)
	_add_beam(pieces, angle + PI, y - 9.0, radius, 2.05)
	pieces.append(_piece(SLAB, _point(angle, radius * 0.46, y - 5.2), Vector3(0.0, _yaw_radial(angle), 0.0), 1.7))
	pieces.append(_piece(LEDGE, Vector3(0.0, y - 7.0, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.7))
	pieces.append(_piece(BROKEN, _point(angle + PI, radius * 0.42, y - 10.0), Vector3(0.0, _yaw_radial(angle + PI), 0.0), 1.0))
	pieces.append(_piece(ROCKS[1], _point(angle + PI, radius * 0.82, y - 8.0), Vector3(0.0, _yaw_radial(angle + PI), 0.0), 0.9))
	pieces.append(_piece(MASSES[bay % MASSES.size()], _point(angle, radius * 0.84, y - 8.0), Vector3(0.0, _yaw_radial(angle), 0.0), 0.75))
	if rng.randf() > 0.35:
		_add_beam(pieces, angle + 0.9, y - 16.0, radius, 1.8)
		pieces.append(_piece(SLAB, _point(angle + 0.9, radius * 0.4, y - 17.0), Vector3(0.0, _yaw_radial(angle + 0.9), 0.0), 1.35))

func _chimney(pieces: Array, rng: RandomNumberGenerator, angle: float, y: float, radius: float, bay: int) -> void:
	for i in 3:
		var buttress := angle + float(i) * 2.05 + rng.randf_range(-0.12, 0.12)
		pieces.append(_piece(
			MASSES[(bay + i) % MASSES.size()],
			_point(buttress, radius * 0.8, y - 7.0 - float(i) * 3.0),
			Vector3(0.0, _yaw_radial(buttress), 0.0),
			0.82 if i % 2 == 0 else 0.64
		))
		pieces.append(_piece(SLAB, _point(buttress + 0.18, radius * 0.58, y - 8.0 - float(i) * 8.0), Vector3(0.05, _yaw_radial(buttress), 0.0), 1.45))
	pieces.append(_piece(RAMPS[bay % RAMPS.size()], _point(angle + 0.2, radius * 0.5, y - 14.0), Vector3(0.0, _yaw_radial(angle), 0.0), 5.2))
	pieces.append(_piece(ARCHES[bay % ARCHES.size()], _point(angle - 0.3, radius * 0.62, y - 5.0), Vector3(0.0, _yaw_tangent(angle), 0.0), 3.3))
	pieces.append(_piece(SPIKES[(bay + 1) % SPIKES.size()], _point(angle + 0.55, radius * 0.74, y - 2.0), Vector3(0.2, _yaw_radial(angle), 0.0), 1.5))

func _deep(pieces: Array, rng: RandomNumberGenerator, angle: float, y: float, radius: float, bay: int) -> void:
	pieces.append(_piece(ROCKS[1], _point(angle, radius * 0.72, y - 8.0), Vector3(0.08, _yaw_radial(angle), 0.0), 1.05))
	pieces.append(_piece(RAMPS[bay % RAMPS.size()], _point(angle + 0.12, radius * 0.54, y - 7.0), Vector3(0.0, _yaw_radial(angle), 0.0), 5.6))
	pieces.append(_piece(MASSES[bay % MASSES.size()], _point(angle - 0.3, radius * 0.66, y - 15.0), Vector3(0.0, _yaw_radial(angle), 0.0), 0.78))
	pieces.append(_piece(ARCHES[(bay + 1) % ARCHES.size()], _point(angle + 0.22, radius * 0.48, y - 12.0), Vector3(0.0, _yaw_tangent(angle), 0.0), 3.4))
	pieces.append(_piece(BROKEN, _point(angle - 0.1, radius * 0.38, y - 20.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.05))
	pieces.append(_piece(SPIKES[bay % SPIKES.size()], _point(angle + 0.48, radius * 0.76, y - 2.0), Vector3(0.25, _yaw_radial(angle), 0.0), 1.55))
	if rng.randf() > 0.4:
		pieces.append(_piece(SLAB, _point(angle - 0.42, radius * 0.46, y - 17.0), Vector3(0.1, _yaw_radial(angle), 0.0), 1.5))

func _side_growth(pieces: Array, rng: RandomNumberGenerator, angle: float, y: float, radius: float, bay: int) -> void:
	_anchor(pieces, angle, y, radius, bay + 3)
	var reach := radius * rng.randf_range(0.48, 0.62)
	pieces.append(_piece(ROCKS[1], _point(angle, radius * 0.7, y - 5.0), Vector3(0.0, _yaw_radial(angle), 0.0), 0.8))
	var kinds := [SPIKES[bay % SPIKES.size()], ARCHES[bay % ARCHES.size()], ROOTS, BROKEN, RAMPS[bay % RAMPS.size()], SLAB]
	var path: String = kinds[bay % kinds.size()]
	var scale := 3.0 if path.contains("Arch") or path.contains("Ramp") else 1.25
	pieces.append(_piece(path, _point(angle, reach, y - 4.0), Vector3(0.0, _yaw_tangent(angle) if path.contains("Arch") else _yaw_radial(angle), 0.0), scale))
	pieces.append(_piece(LEDGE, _point(angle, reach, y - 6.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.3))

func _shelf_layer(pieces: Array, rng: RandomNumberGenerator, y: float, radius: float, shelf_index: int) -> void:
	var base := float(shelf_index) * 0.51 + rng.randf_range(-0.12, 0.12)
	for i in 8:
		var shelf_angle := base + TAU * float(i) / 8.0 + rng.randf_range(-0.12, 0.12)
		var reach := radius * (0.58 if i % 2 == 0 else 0.34)
		var mass: String = ROCKS[1] if i % 3 != 0 else MASSES[(shelf_index + i) % MASSES.size()]
		var rock_scale := 1.85 if mass == ROCKS[1] else 0.95
		if i % 2 == 1:
			rock_scale *= 0.82
		pieces.append(_piece(mass, _point(shelf_angle, reach, y - 6.0), Vector3(0.05, _yaw_radial(shelf_angle), 0.0), rock_scale))
		pieces.append(_piece(MASSES[(shelf_index + i) % MASSES.size()], _point(shelf_angle, radius * 0.84, y - 5.0), Vector3(0.0, _yaw_radial(shelf_angle), 0.0), 0.8))
		if i % 2 == 0:
			match (shelf_index + i) % 4:
				0:
					pieces.append(_piece(ARCHES[i % ARCHES.size()], _point(shelf_angle, reach, y - 1.5), Vector3(0.0, _yaw_tangent(shelf_angle), 0.0), 3.0))
				1:
					pieces.append(_piece(ROOTS, _point(shelf_angle, radius * 0.7, y + 2.0), Vector3(0.12, _yaw_radial(shelf_angle), 0.0), 1.3))
				2:
					_add_beam(pieces, shelf_angle, y - 1.5, radius, 2.0)
				_:
					pieces.append(_piece(RAMPS[i % RAMPS.size()], _point(shelf_angle, reach * 0.8, y - 2.5), Vector3(0.0, _yaw_radial(shelf_angle), 0.0), 4.4))
	pieces.append(_piece(LEDGE, _point(base + 0.3, radius * 0.2, y - 0.7), Vector3(0.0, _yaw_radial(base), 0.0), 1.55))

func _break_shaft(pieces: Array, rng: RandomNumberGenerator, angle: float, y: float, radius: float, bay: int) -> void:
	for i in 3:
		var breaker := angle + 1.3 + float(i) * 1.9 + rng.randf_range(-0.2, 0.2)
		_add_beam(pieces, breaker, y - float(i) * 3.0, radius, 2.2)
		pieces.append(_piece(LEDGE, _point(breaker, radius * 0.42, y - 1.0 - float(i) * 3.0), Vector3(0.0, _yaw_radial(breaker), 0.0), 1.35))
		pieces.append(_piece(ROCKS[i % 2], _point(breaker, radius * 0.8, y - 4.0 - float(i) * 3.0), Vector3(0.0, _yaw_radial(breaker), 0.0), 0.9))

func _crossing(pieces: Array, angle: float, y: float, radius: float, bay: int) -> void:
	_add_beam(pieces, angle, y, radius, 2.6)
	pieces.append(_piece(SLAB, _point(angle, radius * 0.32, y - 1.2), Vector3(0.0, _yaw_radial(angle), 0.0), 1.55))
	pieces.append(_piece(LEDGE, Vector3(0.0, y - 1.4, 0.0), Vector3(0.0, _yaw_radial(angle + 0.4), 0.0), 1.6))
	pieces.append(_piece(BROKEN, _point(angle + PI, radius * 0.26, y - 2.2), Vector3(0.0, _yaw_radial(angle), 0.0), 0.95))
	if bay % 2 == 0:
		_add_beam(pieces, angle + 1.2, y - 8.0, radius, 2.0)
		pieces.append(_piece(SLAB, _point(angle + 1.2, radius * 0.24, y - 9.0), Vector3(0.0, _yaw_radial(angle + 1.2), 0.0), 1.3))

func _add_checkpoint(pieces: Array, stand: Vector3, angle: float) -> Vector3:
	pieces.append(_piece(LEDGE, stand + Vector3(0.0, -0.7, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.5))
	pieces.append(_piece(KILN, stand + Vector3(2.1, 0.15, 0.2), Vector3(0.0, _yaw_radial(angle), 0.0), 0.9))
	pieces.append(_piece(LIGHT, stand + Vector3(-1.3, 1.5, 0.3), Vector3.ZERO, 1.15))
	return stand + Vector3(0.0, 0.3, 0.0)

func _add_beam(pieces: Array, angle: float, y: float, radius: float, scale: float) -> void:
	# Stone_06 runs along local X, farther toward -X. Yaw -angle points +X at the wall.
	var span := maxf(scale, radius / 32.0)
	var reach := radius - 8.0 - 5.24 * span
	pieces.append(_piece(BEAM, _point(angle, reach, y), Vector3(0.0, _yaw_radial(angle), 0.0), span))
	pieces.append(_piece(ROCKS[0], _point(angle, radius * 0.86, y - 2.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.2))

func _add_visible_shell(pieces: Array, radius: float, top_y: float, bottom_y: float, wall_scale: float) -> void:
	var wall_width := 32.14 * wall_scale
	var wall_height := 15.98 * wall_scale
	var y := top_y
	var ring := 0
	while y > bottom_y:
		var segments := int(ceil(TAU * radius / (wall_width * 0.72)))
		var phase := 0.0 if ring % 2 == 0 else PI / float(segments)
		for s in segments:
			var angle := TAU * float(s) / float(segments) + phase
			pieces.append(_piece(
				WALL,
				_point(angle, radius + 1.5, y - wall_height),
				Vector3(0.0, _yaw_tangent(angle), 0.0),
				wall_scale
			))
		ring += 1
		y -= wall_height * 0.82

	for roof_i in 3:
		var roof_r := radius * (0.25 + 0.22 * float(roof_i))
		var roof_count := 8 + roof_i * 2
		for s in roof_count:
			var roof_angle := TAU * float(s) / float(roof_count)
			pieces.append(_piece(ROCKS[roof_i % 2], _point(roof_angle, roof_r, top_y), Vector3(PI, _yaw_radial(roof_angle), 0.0), 2.6))

	for floor_i in 4:
		var floor_r := radius * (0.12 + 0.18 * float(floor_i))
		var floor_count := 6 + floor_i * 2
		for s in floor_count:
			var floor_angle := TAU * float(s) / float(floor_count)
			pieces.append(_piece(MASSES[s % MASSES.size()], _point(floor_angle, floor_r, bottom_y), Vector3.ZERO, 0.85))

func _piece(path: String, position: Vector3, rotation: Vector3, scale: float) -> Dictionary:
	return {"path": path, "position": position, "rotation": rotation, "scale": scale}
