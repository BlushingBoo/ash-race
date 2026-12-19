extends RefCounted

const TALL_CUBE := "res://Art/BlockoutMeshes/TallCube.glb"
const WALL := "res://Art/BlockoutMeshes/Wall.glb"
const TOWER := "res://Art/BlockoutMeshes/Tower.glb"
const HALF_PIPE := "res://Art/BlockoutMeshes/HalfPipe.glb"
const BASTION := "res://Art/BlockoutMeshes/Structure_01_L.glb"
const DECK := "res://Art/BlockoutMeshes/Structure_03_L.glb"
const CHAMBER := "res://Art/Chamber_Entrance.glb"
const BROKEN_KILN := "res://Art/Broken_Kiln.glb"
const ROOTS := "res://Art/Roots.glb"
const BEAM := "res://Art/Stone_06.glb"
const LEDGE := "res://Art/Stone_03.glb"
const SLAB := "res://Art/Stone_05.glb"
const BROKEN := "res://Art/Stone_10.glb"
const KILN := "res://Art/Ancient_Kiln.glb"
const LIGHT := "res://Art/Pyrelight.tscn"

const ROCKS := ["res://Art/Rock_01.glb", "res://Art/Rock_02.glb"]
const MASSES := ["res://Art/Stone_07.glb", "res://Art/Stone_08.glb", "res://Art/Stone_09.glb"]
const DETAILS := [
	"res://Art/Stone_01.glb",
	"res://Art/Stone_02.glb",
	"res://Art/Stone_04.glb",
	"res://Art/Stone_05.glb",
	"res://Art/Stone_03.glb",
]
const SPIRES := ["res://Art/Spikes_01.glb", "res://Art/Spikes_02.glb"]
const ARCHES := [
	"res://Art/BlockoutMeshes/Arch.glb",
	"res://Art/BlockoutMeshes/Arch2.glb",
	"res://Art/BlockoutMeshes/Arch3.glb",
]
const RAMPS := [
	"res://Art/BlockoutMeshes/Ramp1.glb",
	"res://Art/BlockoutMeshes/Ramp2.glb",
	"res://Art/BlockoutMeshes/Ramp3.glb",
	"res://Art/BlockoutMeshes/Ramp5.glb",
]

const BIOMES := [
	"sanctum_cloister",
	"outer_abyss",
	"central_monolith",
	"shattered_collapse",
	"root_labyrinth",
	"spire_chasm",
]

const BIOME_SPECS := {
	"sanctum_cloister": {"bay_mul": 1.00, "wall_ribs": 3, "dress": 5, "chaos": 0.0, "baffle_every": 2},
	"outer_abyss": {"bay_mul": 1.24, "wall_ribs": 4, "dress": 3, "chaos": 0.08, "baffle_every": 4},
	"central_monolith": {"bay_mul": 0.88, "wall_ribs": 2, "dress": 5, "chaos": 0.04, "baffle_every": 1},
	"shattered_collapse": {"bay_mul": 1.06, "wall_ribs": 3, "dress": 6, "chaos": 0.55, "baffle_every": 2},
	"root_labyrinth": {"bay_mul": 0.84, "wall_ribs": 5, "dress": 7, "chaos": 0.18, "baffle_every": 1},
	"spire_chasm": {"bay_mul": 1.18, "wall_ribs": 4, "dress": 4, "chaos": 0.14, "baffle_every": 2},
}

const DIFFICULTIES := {
	0: {"name": "Cinder", "depth": 5200.0, "bay": 66.0, "radius": 158.0, "heals_every": 90.0, "centipede": false, "fog": 0.0015},
	1: {"name": "Ash", "depth": 2500.0, "bay": 56.0, "radius": 146.0, "heals_every": 75.0, "centipede": true, "fog": 0.0017},
	2: {"name": "Nightmare", "depth": 3000.0, "bay": 58.0, "radius": 138.0, "heals_every": 85.0, "centipede": true, "fog": 0.002},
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
	var base_bay: float = spec["bay"]
	var top_y := 64.0
	var finish_y := -depth - 20.0
	var bottom_y := finish_y - 44.0

	var shell := _build_shell(rng, radius, top_y, bottom_y)
	var pieces: Array = []
	var pickups: Array = []
	var checkpoints: Array = []
	var centipede_spawns: Array = []

	_add_visible_shell(pieces, shell)

	var spawn_angle := rng.randf_range(0.0, TAU)
	var spawn_stand := _add_spawn_terrace(pieces, shell, rng, spawn_angle, 0.0)

	var biome_order := _shuffled_biomes(rng)
	var biome_span := 460.0
	var biome_zones: Array = []
	var hero_built_zones: Dictionary = {}

	var y := -46.0
	var bay := 0
	var angle := fposmod(spawn_angle + rng.randf_range(1.15, 2.25), TAU)
	var last_stand := spawn_stand
	var last_angle := spawn_angle
	var last_checkpoint_depth := 0.0
	var last_heal_depth := 0.0
	var next_centipede_depth := 500.0

	while y > -depth:
		var depth_now := -y
		var zone_idx := int(floor(depth_now / biome_span))
		var biome := biome_order[zone_idx % biome_order.size()]
		var bspec: Dictionary = BIOME_SPECS[biome]
		if biome_zones.is_empty() or int(biome_zones[biome_zones.size() - 1]["zone"]) != zone_idx:
			biome_zones.append({"zone": zone_idx, "biome": biome, "start_depth": int(depth_now)})

		var zone_progress := fmod(depth_now, biome_span) / biome_span
		var is_hero := not hero_built_zones.has(zone_idx) and zone_progress >= 0.34
		if is_hero:
			hero_built_zones[zone_idx] = true

		var bonus_spots: Array[Vector3] = []
		var stand: Vector3
		if is_hero:
			stand = _build_hero_landmark(pieces, shell, rng, biome, angle, y, bay, bonus_spots)
		else:
			stand = _build_biome_bay(pieces, shell, rng, biome, angle, y, bay, bonus_spots)

		_daisy_chain_biome(pieces, shell, rng, biome, last_stand, stand, last_angle, angle, bay, bonus_spots)
		_sculpt_biome_walls(pieces, shell, rng, biome, angle, y, bay, spawn_angle)

		# Blue Pyrelight checkpoints ONLY here (nowhere else in the world).
		if depth_now - last_checkpoint_depth >= 340.0:
			var cp := _add_checkpoint(pieces, stand, angle)
			checkpoints.append(cp)
			last_checkpoint_depth = depth_now

		# Generous healing pickups: on main line AND strewn across side decks, balconies, and bridges.
		if depth_now - last_heal_depth >= float(spec["heals_every"]):
			pickups.append(stand + Vector3(0.0, 1.35, 0.0))
			last_heal_depth = depth_now
		_scatter_bonus_pickups(pickups, bonus_spots, rng, is_hero)

		if bool(spec["centipede"]) and depth_now >= next_centipede_depth:
			centipede_spawns.append(stand + Vector3(0.0, 1.8, 0.0))
			next_centipede_depth += 1000.0

		last_stand = stand
		last_angle = angle
		if biome == "outer_abyss":
			angle = fposmod(angle + rng.randf_range(0.68, 1.15), TAU)
		elif biome == "sanctum_cloister":
			angle = fposmod(angle + PI * 0.5 * float(rng.randi_range(1, 3)), TAU)
		else:
			angle = fposmod(angle + rng.randf_range(1.05, 2.35), TAU)

		var step := base_bay * float(bspec["bay_mul"]) * rng.randf_range(0.92, 1.08)
		if is_hero:
			step *= 1.16
		y -= step
		bay += 1

	var finish := _add_finish_sanctuary(pieces, shell, rng, angle, finish_y)
	var finish_spots: Array[Vector3] = []
	_daisy_chain_biome(pieces, shell, rng, "sanctum_cloister", last_stand, finish, last_angle, angle, bay, finish_spots)

	return {
		"seed": seed_value,
		"difficulty": difficulty,
		"name": spec["name"],
		"shaft_radius": radius,
		"max_radius": float(shell["max_radius"]),
		"top_y": top_y,
		"bottom_y": bottom_y,
		"finish_y": finish_y,
		"finish_position": finish + Vector3(0.0, 2.4, 0.0),
		"fog": spec["fog"],
		"centipede": spec["centipede"],
		"centipede_spawns": centipede_spawns,
		"pieces": pieces,
		"pickups": pickups,
		"checkpoints": checkpoints,
		# Climber's capsule is centered at origin (feet at -0.785); deck top sits at spawn_stand.y - 0.60, so +0.75 puts feet cleanly ~0.55m above the flat deck.
		"spawn": spawn_stand + Vector3(0.0, 0.75, 0.0),
		"biomes": biome_zones,
	}

func _shuffled_biomes(rng: RandomNumberGenerator) -> Array[String]:
	var out: Array[String] = []
	for b in BIOMES:
		out.append(b)
	for i in range(out.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := out[i]
		out[i] = out[j]
		out[j] = tmp
	return out

func _scatter_bonus_pickups(pickups: Array, spots: Array[Vector3], rng: RandomNumberGenerator, is_hero: bool) -> void:
	if spots.is_empty():
		return
	var target := 2 if is_hero else (1 if rng.randf() < 0.72 else 0)
	if target <= 0:
		return
	var used: Dictionary = {}
	for n in mini(target, spots.size()):
		var idx := rng.randi_range(0, spots.size() - 1)
		if used.has(idx):
			idx = (idx + 1) % spots.size()
		used[idx] = true
		pickups.append(spots[idx] + Vector3(0.0, 1.35, 0.0))

# --- Continuous non-staircase outer cavern shell ---

func _build_shell(rng: RandomNumberGenerator, radius: float, top_y: float, bottom_y: float) -> Dictionary:
	var sides := 12
	var angles: Array[float] = []
	var vertex_mul: Array[float] = []
	var base_phase := rng.randf_range(0.0, TAU)
	for s in sides:
		var raw := base_phase + TAU * float(s) / float(sides) + rng.randf_range(-0.075, 0.075)
		angles.append(fposmod(raw, TAU))
		vertex_mul.append(rng.randf_range(0.92, 1.08))
	var pairs: Array = []
	for s in sides:
		pairs.append([angles[s], vertex_mul[s]])
	pairs.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	angles.clear()
	vertex_mul.clear()
	for p in pairs:
		angles.append(float(p[0]))
		vertex_mul.append(float(p[1]))

	var tier_height := 280.0
	var tier_y: Array[float] = []
	var tier_mul: Array[float] = []
	var cur_y := top_y
	var phase_a := rng.randf_range(0.0, TAU)
	var k := 0
	var max_r := radius
	while cur_y > bottom_y:
		tier_y.append(cur_y)
		var mul := 1.0 + sin(float(k) * 0.85 + phase_a) * 0.08
		if k == 0:
			mul = 1.0
		tier_mul.append(mul)
		for vm in vertex_mul:
			max_r = maxf(max_r, radius * vm * mul)
		cur_y -= tier_height
		k += 1
	tier_y.append(bottom_y)
	tier_mul.append(0.98)

	return {
		"radius": radius,
		"sides": sides,
		"angles": angles,
		"vertex_mul": vertex_mul,
		"tier_y": tier_y,
		"tier_mul": tier_mul,
		"top_y": top_y,
		"bottom_y": bottom_y,
		"max_radius": max_r,
	}

func _tier_mul_at(shell: Dictionary, y: float) -> float:
	var ys: Array = shell["tier_y"]
	var ms: Array = shell["tier_mul"]
	if y >= float(ys[0]):
		return float(ms[0])
	for k in range(ys.size() - 1):
		var y0: float = ys[k]
		var y1: float = ys[k + 1]
		if y <= y0 and y >= y1:
			var t := clampf((y0 - y) / maxf(0.001, y0 - y1), 0.0, 1.0)
			return lerpf(float(ms[k]), float(ms[k + 1]), t)
	return float(ms[ms.size() - 1])

func _wall_radius(shell: Dictionary, angle: float, y: float) -> float:
	var a := fposmod(angle, TAU)
	var angles: Array = shell["angles"]
	var vm: Array = shell["vertex_mul"]
	var sides: int = shell["sides"]
	var base_r: float = shell["radius"]
	var t_mul := _tier_mul_at(shell, y)

	var seg := sides - 1
	for s in range(sides - 1):
		if a >= float(angles[s]) and a < float(angles[s + 1]):
			seg = s
			break
	var next_seg := (seg + 1) % sides
	var a0: float = angles[seg]
	var a1: float = angles[next_seg]
	var r0 := base_r * float(vm[seg]) * t_mul
	var r1 := base_r * float(vm[next_seg]) * t_mul

	var p0 := Vector2(cos(a0) * r0, sin(a0) * r0)
	var p1 := Vector2(cos(a1) * r1, sin(a1) * r1)
	var d := Vector2(cos(a), sin(a))
	var n := Vector2(-d.y, d.x)
	var edge := p1 - p0
	var denom := edge.dot(n)
	if absf(denom) < 0.0001:
		return (r0 + r1) * 0.5
	var u := clampf(-p0.dot(n) / denom, 0.0, 1.0)
	var hit := p0 + edge * u
	return hit.dot(d)

func _wall_point(shell: Dictionary, angle: float, y: float, inset: float = 0.0) -> Vector3:
	var r := _wall_radius(shell, angle, y) - inset
	return Vector3(cos(angle) * r, y, sin(angle) * r)

func _add_visible_shell(pieces: Array, shell: Dictionary) -> void:
	var sides: int = shell["sides"]
	var angles: Array = shell["angles"]
	var vm: Array = shell["vertex_mul"]
	var ys: Array = shell["tier_y"]
	var ms: Array = shell["tier_mul"]
	var base_r: float = shell["radius"]
	var thickness := 26.0

	for k in range(ys.size() - 1):
		var y0: float = ys[k]
		var y1: float = ys[k + 1]
		var m0: float = ms[k]
		var m1: float = ms[k + 1]
		for s in sides:
			var next_s := (s + 1) % sides
			var a0: float = angles[s]
			var a1: float = angles[next_s]
			var p0_top := Vector3(cos(a0) * base_r * float(vm[s]) * m0, y0, sin(a0) * base_r * float(vm[s]) * m0)
			var p1_top := Vector3(cos(a1) * base_r * float(vm[next_s]) * m0, y0, sin(a1) * base_r * float(vm[next_s]) * m0)
			var p0_bot := Vector3(cos(a0) * base_r * float(vm[s]) * m1, y1, sin(a0) * base_r * float(vm[s]) * m1)
			var p1_bot := Vector3(cos(a1) * base_r * float(vm[next_s]) * m1, y1, sin(a1) * base_r * float(vm[next_s]) * m1)

			var mid_top := (p0_top + p1_top) * 0.5
			var mid_bot := (p0_bot + p1_bot) * 0.5
			var up_vec := mid_top - mid_bot
			var chord := p1_top - p0_top
			var width := maxf(chord.length(), (p1_bot - p0_bot).length()) + 44.0
			var y_axis := up_vec.normalized()
			var x_axis := chord.normalized()
			var z_axis := x_axis.cross(y_axis).normalized()
			if z_axis.dot(Vector3(mid_top.x, 0.0, mid_top.z)) < 0.0:
				z_axis = -z_axis
				x_axis = -x_axis
			var basis := Basis(x_axis, y_axis, z_axis).orthonormalized()
			var pad := 10.0
			var origin := mid_bot + z_axis * (thickness * 0.5) - y_axis * pad
			var xform := Transform3D(basis * Basis.from_scale(Vector3(width, (up_vec.length() + pad * 2.0) * 0.5, thickness)), origin)
			pieces.append(_xpiece(TALL_CUBE, xform))

	var top_y: float = shell["top_y"]
	var bottom_y: float = shell["bottom_y"]
	var max_r: float = shell["max_radius"]
	pieces.append(_piece_v(TALL_CUBE, Vector3(0.0, top_y, 0.0), Vector3.ZERO, Vector3(max_r * 2.3, 8.0, max_r * 2.3)))
	for roof_i in 2:
		var roof_r := base_r * (0.28 + 0.36 * float(roof_i))
		var roof_count := 6 + roof_i * 4
		for s in roof_count:
			var ra := TAU * float(s) / float(roof_count)
			pieces.append(_piece_v(ROCKS[1], Vector3(cos(ra) * roof_r, top_y - 2.0, sin(ra) * roof_r), Vector3(PI, -ra, 0.0), Vector3(3.4, 2.0, 3.4)))

	pieces.append(_piece_v(TALL_CUBE, Vector3(0.0, bottom_y - 16.0, 0.0), Vector3.ZERO, Vector3(max_r * 2.3, 8.0, max_r * 2.3)))
	for floor_i in 2:
		var floor_r := base_r * (0.22 + 0.38 * float(floor_i))
		var floor_count := 6 + floor_i * 3
		for s in floor_count:
			var fa := TAU * float(s) / float(floor_count)
			pieces.append(_piece(ROCKS[1], Vector3(cos(fa) * floor_r, bottom_y + 2.0, sin(fa) * floor_r), Vector3(0.0, -fa, 0.0), 3.2))

# --- Guaranteed-clear Spawn Overlook & Finish Sanctuary (no Pyrelight at either!) ---

func _add_spawn_terrace(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float) -> Vector3:
	# Dedicated clean overlook pier embedded into the outer wall, keeping a generous clear apron around stand.
	var wall_out := _wall_point(shell, angle, y, -16.0)
	var stand := _wall_point(shell, angle, y, 44.0)
	var lower_wall := _wall_point(shell, angle, y - 42.0, -10.0)
	_box_between(pieces, wall_out + Vector3(0.0, -6.5, 0.0), stand + Vector3(0.0, -6.5, 0.0), 22.0, 10.0)
	_box_between(pieces, lower_wall, stand + Vector3(0.0, -8.0, 0.0), 16.0, 11.0)
	# Tucked rock seam kept well behind the wall edge so it can never reach stand.
	pieces.append(_piece_v(ROCKS[1], _wall_point(shell, angle, y - 16.0, -6.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(1.8, 1.8, 1.8)))
	# Clean flat circular stone deck with top sitting at stand.y - 0.15m.
	_monumental_plaza(pieces, rng, stand + Vector3(0.0, -0.15, 0.0), _yaw_radial(angle), 2.1, 1, true)
	# Distant flanking cliff sculptures well away from spawn_angle.
	_add_cliff_formation(pieces, shell, rng, angle + 0.85, y - 14.0, 1.3, "sanctum_cloister")
	_add_cliff_formation(pieces, shell, rng, angle - 0.85, y - 18.0, 1.3, "sanctum_cloister")
	return stand

func _add_finish_sanctuary(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float) -> Vector3:
	var deck_pt := _wall_abutment(pieces, shell, rng, angle, y - 1.4, 44.0, 1.35, true)
	var stand := deck_pt + Vector3(0.0, 1.4, 0.0)
	_monumental_plaza(pieces, rng, stand + Vector3(0.0, -0.2, 0.0), _yaw_radial(angle), 2.6, 1, true)
	pieces.append(_piece(CHAMBER, stand + Vector3(0.0, -3.5, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), 0.72))
	pieces.append(_piece(KILN, stand + Vector3(5.0, 0.1, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.25))
	return stand

# --- Monumental building blocks ---

func _monumental_plaza(pieces: Array, rng: RandomNumberGenerator, top_center: Vector3, yaw: float, radius_mul: float, style: int, keep_clear_top: bool = false) -> void:
	var drum_h := 9.5 * clampf(radius_mul * 0.45, 0.85, 1.4)
	pieces.append(_piece_v(DECK, top_center + Vector3(0.0, -drum_h * 0.27 - 0.45, 0.0), Vector3(0.0, yaw, 0.0), Vector3(radius_mul, drum_h, radius_mul)))
	match style % 4:
		0:
			var rock_sy := radius_mul * 0.62
			var mass_sy := radius_mul * 0.48
			pieces.append(_piece_v(ROCKS[1], top_center + Vector3(0.0, -2.5 - 8.93 * rock_sy, 0.0), Vector3(0.0, yaw, 0.0), Vector3(radius_mul * 0.76, rock_sy, radius_mul * 0.76)))
			pieces.append(_piece_v(MASSES[rng.randi_range(0, MASSES.size() - 1)], top_center + Vector3(0.0, -4.5 - 12.2 * mass_sy, 0.0), Vector3(0.0, yaw + 0.8, 0.0), Vector3(radius_mul * 0.50, mass_sy, radius_mul * 0.50)))
		1:
			pieces.append(_piece_v(TOWER, top_center + Vector3(0.0, -2.4 - 26.57 * 1.35, 0.0), Vector3(0.0, yaw, 0.0), Vector3(radius_mul * 1.15, 1.35, radius_mul * 1.15)))
			pieces.append(_piece_v(BASTION, top_center + Vector3(0.0, -2.4 - 5.61 * 1.55, 0.0), Vector3(0.0, yaw + PI * 0.5, 0.0), Vector3(radius_mul * 0.90, 1.55, radius_mul * 0.90)))
		2:
			var spike_sy := radius_mul * 0.45
			pieces.append(_piece_v(BASTION, top_center + Vector3(0.0, -2.4 - 5.61 * 1.5, 0.0), Vector3(0.0, yaw, 0.0), Vector3(radius_mul * 0.92, 1.5, radius_mul * 0.92)))
			pieces.append(_piece_v(SPIRES[1], top_center + Vector3(0.0, -3.5 - 3.6 * spike_sy, 0.0), Vector3(PI, yaw, 0.0), Vector3(radius_mul * 0.54, spike_sy, radius_mul * 0.54)))
		_:
			var root_sy := radius_mul * 0.82
			pieces.append(_piece_v(TALL_CUBE, top_center + Vector3(0.0, -2.4 - 2.0 * 11.5, 0.0), Vector3(0.0, yaw, 0.0), Vector3(radius_mul * 8.2, 11.5, radius_mul * 8.2)))
			pieces.append(_piece_v(ROOTS, top_center + Vector3(0.0, -8.5 - 6.2 * root_sy, 0.0), Vector3(0.15, yaw, 0.0), Vector3(radius_mul * 0.88, root_sy, radius_mul * 0.88)))
	if not keep_clear_top:
		pieces.append(_piece(LEDGE, top_center + Vector3(0.0, -0.8, 0.0), Vector3(0.0, yaw, 0.0), 1.55))

func _viaduct_span(pieces: Array, rng: RandomNumberGenerator, a: Vector3, b: Vector3, width: float, thickness: float, with_arches: bool = false, chaos: float = 0.0) -> void:
	_box_between(pieces, a + Vector3(0.0, -thickness * 0.5, 0.0), b + Vector3(0.0, -thickness * 0.5, 0.0), width, thickness, chaos)
	_box_between(pieces, a + Vector3(0.0, -thickness * 1.15, 0.0), b + Vector3(0.0, -thickness * 1.15, 0.0), width * 0.56, thickness * 1.15, chaos * 0.6)
	if with_arches:
		var diff := b - a
		var span_len := diff.length()
		var count := clampi(int(span_len / 44.0), 2, 4)
		var dir := diff.normalized()
		var arch_yaw := atan2(-dir.z, dir.x)
		var arch_scale := clampf(width * 0.24, 3.4, 5.2)
		for i in count:
			var t := float(i + 1) / float(count + 1)
			var pt := a.lerp(b, t)
			var tilt := Vector3(rng.randf_range(-chaos, chaos), arch_yaw + rng.randf_range(-chaos * 0.6, chaos * 0.6), rng.randf_range(-chaos, chaos))
			pieces.append(_piece_v(
				ARCHES[rng.randi_range(0, ARCHES.size() - 1)],
				pt + Vector3(0.0, -0.5, 0.0),
				tilt,
				Vector3(arch_scale * 1.1, arch_scale, arch_scale * 0.95)
			))

func _wall_abutment(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, prominence: float, size_mul: float = 1.0, cap_flat: bool = false, orderly: bool = false) -> Vector3:
	var wall_out := _wall_point(shell, angle, y, -16.0)
	var deck_pt := _wall_point(shell, angle, y, prominence)
	var lower_wall := _wall_point(shell, angle, y - 42.0 * size_mul, -10.0)

	_box_between(pieces, wall_out + Vector3(0.0, -6.0, 0.0), deck_pt + Vector3(0.0, -6.0, 0.0), 23.0 * size_mul, 11.0 * size_mul)
	_box_between(pieces, lower_wall, deck_pt + Vector3(0.0, -7.5, 0.0), 16.0 * size_mul, 11.5 * size_mul)
	if orderly:
		# Clean upright architectural pilaster locked into the cavern wall.
		_box_between(pieces, _wall_point(shell, angle, y - 48.0 * size_mul, -4.0), _wall_point(shell, angle, y + 26.0 * size_mul, 8.0), 18.0 * size_mul, 18.0 * size_mul)
	else:
		pieces.append(_piece_v(
			ROCKS[1],
			_wall_point(shell, angle, y - 12.0, 2.0),
			Vector3(rng.randf_range(-0.1, 0.12), _yaw_radial(angle + rng.randf_range(-0.25, 0.25)), 0.0),
			Vector3(rng.randf_range(2.2, 3.1), rng.randf_range(2.2, 3.1), rng.randf_range(2.0, 2.8)) * size_mul
		))
	if not cap_flat:
		var use_bastion := not orderly and rng.randf() < 0.38
		if use_bastion:
			pieces.append(_piece_v(BASTION, deck_pt + Vector3(0.0, -1.8, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.0, 2.0, 2.0) * size_mul))
		else:
			_monumental_plaza(pieces, rng, deck_pt + Vector3(0.0, 0.2, 0.0), _yaw_radial(angle), 1.85 * size_mul, 1 if orderly else rng.randi_range(0, 3), true)
	return deck_pt

# --- Biome-specific cavern wall sculpting ---

func _add_cliff_formation(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, size_mul: float, biome: String) -> void:
	match biome:
		"sanctum_cloister":
			# Crisp upright masonry pilasters, arched wall alcoves, and clean stone galleries.
			_box_between(pieces, _wall_point(shell, angle, y - 54.0 * size_mul, -4.0), _wall_point(shell, angle, y + 26.0 * size_mul, 12.0 * size_mul), 20.0 * size_mul, 20.0 * size_mul)
			pieces.append(_piece_v(ARCHES[2], _wall_point(shell, angle, y + 2.0, 18.0 * size_mul), Vector3(0.0, _yaw_tangent(angle), 0.0), Vector3.ONE * 4.0 * size_mul))
			pieces.append(_piece_v(WALL, _wall_point(shell, angle, y - 6.0, 16.0), Vector3(0.0, _yaw_tangent(angle), 0.0), Vector3(1.2, 1.4, 1.4) * size_mul))
		"outer_abyss":
			# Sweeping wall-hugging cliff balconies & jagged ribs built for perimeter climbing.
			var p_a := _wall_point(shell, angle - 0.30, y + 6.0, 18.0)
			var p_b := _wall_point(shell, angle + 0.30, y - 14.0, 18.0)
			_box_between(pieces, p_a + Vector3(0.0, -4.5, 0.0), p_b + Vector3(0.0, -4.5, 0.0), 18.0 * size_mul, 8.5 * size_mul)
			pieces.append(_piece_v(ROCKS[1], _wall_point(shell, angle, y - 18.0, -2.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(3.4, 2.8, 3.0) * size_mul))
			pieces.append(_piece_v(SPIRES[0], _wall_point(shell, angle + 0.22, y - 22.0, 8.0), Vector3(0.14, _yaw_radial(angle), 0.0), Vector3(3.2, 1.5, 2.4) * size_mul))
		"central_monolith":
			# Sparse sheer rocky cliff ribs framing the wide moat around the central spire.
			pieces.append(_piece_v(ROCKS[1], _wall_point(shell, angle, y - 8.0, -4.0), Vector3(0.05, _yaw_radial(angle), 0.0), Vector3(3.8, 4.2, 3.0) * size_mul))
			pieces.append(_piece_v(SPIRES[0], _wall_point(shell, angle - 0.14, y - 20.0, 4.0), Vector3(-0.1, _yaw_radial(angle), 0.0), Vector3(3.0, 1.8, 2.2) * size_mul))
		"shattered_collapse":
			# Tilted broken masonry slabs & avalanche boulders wedged chaotically into the wall.
			var tilt := Vector3(rng.randf_range(-0.48, 0.48), _yaw_radial(angle) + rng.randf_range(-0.4, 0.4), rng.randf_range(-0.48, 0.48))
			pieces.append(_piece_v(ROCKS[1], _wall_point(shell, angle, y - 4.0, 2.0), tilt * 0.4, Vector3(3.6, 3.4, 3.2) * size_mul))
			pieces.append(_piece_v(WALL, _wall_point(shell, angle, y - 8.0, 18.0), tilt, Vector3(1.3, 1.5, 1.5) * size_mul))
			pieces.append(_piece_v(ARCHES[rng.randi_range(0, ARCHES.size() - 1)], _wall_point(shell, angle + 0.12, y + 4.0, 20.0), tilt, Vector3.ONE * 3.8 * size_mul))
		"root_labyrinth":
			# Dense bulging rock strata & colossal hanging root curtains pouring from every seam.
			pieces.append(_piece_v(ROCKS[1], _wall_point(shell, angle, y, 4.0), Vector3(0.1, _yaw_radial(angle), 0.0), Vector3(4.0, 4.2, 3.6) * size_mul))
			pieces.append(_piece_v(ROOTS, _wall_point(shell, angle + 0.12, y + 14.0, 8.0), Vector3(0.28, _yaw_radial(angle), 0.1), Vector3(4.2, 4.6, 3.8) * size_mul))
			pieces.append(_piece_v(MASSES[rng.randi_range(0, MASSES.size() - 1)], _wall_point(shell, angle - 0.15, y - 20.0, 12.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.4, 2.6, 2.2) * size_mul))
		_:
			# spire_chasm: jagged gothic ribs & erupting stone fangs.
			pieces.append(_piece_v(SPIRES[1], _wall_point(shell, angle, y - 24.0, 10.0), Vector3(0.22, _yaw_radial(angle), 0.0), Vector3(2.2, 2.6, 2.2) * size_mul))
			pieces.append(_piece_v(SPIRES[0], _wall_point(shell, angle - 0.16, y - 10.0, 10.0), Vector3(-0.24, _yaw_radial(angle), 0.16), Vector3(4.0, 1.9, 3.2) * size_mul))
			pieces.append(_piece_v(ROCKS[1], _wall_point(shell, angle + 0.14, y - 6.0, -4.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(3.0, 2.8, 2.6) * size_mul))

func _sculpt_biome_walls(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, biome: String, main_angle: float, y: float, bay: int, spawn_angle: float) -> void:
	var count: int = int(BIOME_SPECS[biome]["wall_ribs"])
	for i in count:
		var a := fposmod(main_angle + 0.72 + float(i) * (TAU / float(maxi(count, 1))) + rng.randf_range(-0.24, 0.24), TAU)
		var fy := y - float(i) * 9.0 + rng.randf_range(-6.0, 6.0)
		if fy > -40.0 and absf(_angle_diff(a, spawn_angle)) < 0.85:
			continue
		_add_cliff_formation(pieces, shell, rng, a, fy, rng.randf_range(1.0, 1.38), biome)
	if biome != "central_monolith":
		var strata_a := fposmod(main_angle + float(bay) * 1.15, TAU)
		if y - 22.0 <= -40.0 or absf(_angle_diff(strata_a, spawn_angle)) >= 0.85:
			pieces.append(_piece_v(ROCKS[1], _wall_point(shell, strata_a, y - 22.0, -4.0), Vector3(0.06, _yaw_radial(strata_a), 0.0), Vector3(4.2, 3.4, 3.4)))

# --- SIX HOLISTIC BIOME BAYS ---

func _build_biome_bay(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, biome: String, angle: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	match biome:
		"sanctum_cloister":
			return _bay_sanctum_cloister(pieces, shell, rng, angle, y, bay, bonus_spots)
		"outer_abyss":
			return _bay_outer_abyss(pieces, shell, rng, angle, y, bay, bonus_spots)
		"central_monolith":
			return _bay_central_monolith(pieces, shell, rng, angle, y, bay, bonus_spots)
		"shattered_collapse":
			return _bay_shattered_collapse(pieces, shell, rng, angle, y, bay, bonus_spots)
		"root_labyrinth":
			return _bay_root_labyrinth(pieces, shell, rng, angle, y, bay, bonus_spots)
		_:
			return _bay_spire_chasm(pieces, shell, rng, angle, y, bay, bonus_spots)

func _bay_sanctum_cloister(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# Geometrically sound, almost intact symmetrical cross-viaduct & upright arched colonnade.
	var opp := fposmod(angle + PI, TAU)
	var a_deck := _wall_abutment(pieces, shell, rng, angle, y, 30.0, 1.2, false, true)
	var b_deck := _wall_abutment(pieces, shell, rng, opp, y, 30.0, 1.2, false, true)
	var mid := Vector3(0.0, y, 0.0).lerp((a_deck + b_deck) * 0.5, 0.5)
	mid.y = y

	# Dead-level main aqueduct + perpendicular cross-arm into a third cardinal wall.
	_viaduct_span(pieces, rng, a_deck, b_deck, 20.0, 7.2, true, 0.0)
	var side_a := fposmod(angle + PI * 0.5, TAU)
	var side_b := fposmod(angle - PI * 0.5, TAU)
	var s_deck := _wall_abutment(pieces, shell, rng, side_a, y, 28.0, 1.1, false, true)
	_viaduct_span(pieces, rng, mid, s_deck, 16.0, 6.4, true, 0.0)
	_box_between(pieces, mid + Vector3(0.0, -5.0, 0.0), _wall_point(shell, side_b, y - 34.0, -10.0), 12.0, 7.5)

	var yaw := _yaw_radial(angle)
	_monumental_plaza(pieces, rng, mid + Vector3(0.0, 0.4, 0.0), yaw, 3.4, 1)
	# Twin symmetrical upright belfry towers flanking the central plaza.
	var tangent := Vector3(-sin(angle), 0.0, cos(angle))
	pieces.append(_piece_v(TOWER, mid + tangent * 26.0 + Vector3(0.0, -34.0, 0.0), Vector3(0.0, yaw, 0.0), Vector3(2.4, 2.4, 2.4)))
	pieces.append(_piece_v(TOWER, mid - tangent * 26.0 + Vector3(0.0, -34.0, 0.0), Vector3(0.0, yaw, 0.0), Vector3(2.4, 2.4, 2.4)))
	# Clean symmetrical stone stairways leading off the deck.
	pieces.append(_piece_v(RAMPS[2], mid + Vector3(cos(side_b), 0.0, sin(side_b)) * 22.0 + Vector3(0.0, -3.5, 0.0), Vector3(0.0, _yaw_radial(side_b), 0.0), Vector3(6.5, 4.0, 5.0)))

	bonus_spots.append(a_deck + Vector3(0.0, 0.5, 0.0))
	bonus_spots.append(b_deck + Vector3(0.0, 0.5, 0.0))
	bonus_spots.append(s_deck + Vector3(0.0, 0.5, 0.0))
	_dress_structure(pieces, rng, mid, angle, 26.0, 5, 0.0)
	return mid + Vector3(0.0, 0.8, 0.0)

func _bay_outer_abyss(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# Sparse, vertiginous outer-perimeter climbing! Wide hollow center with sweeping wall-hugging galleries.
	var a_deck := _wall_abutment(pieces, shell, rng, angle, y, 26.0, 1.15)
	var arc_step := rng.randf_range(0.55, 0.82) * (1.0 if bay % 2 == 0 else -1.0)
	var b_angle := fposmod(angle + arc_step, TAU)
	var b_deck := _wall_abutment(pieces, shell, rng, b_angle, y - 16.0, 28.0, 1.1)

	# Perimeter cliffside bridge & HalfPipe chute hugging the outer wall!
	var rim_a := a_deck + (b_deck - a_deck).normalized() * 12.0 + Vector3(0.0, -2.0, 0.0)
	var rim_b := b_deck + (a_deck - b_deck).normalized() * 12.0 + Vector3(0.0, -2.0, 0.0)
	if bay % 2 == 0:
		_viaduct_span(pieces, rng, rim_a, rim_b, 14.0, 5.5, true, 0.05)
	else:
		_pipe_between(pieces, rim_a, rim_b, 3.2)
		_beam_between(pieces, rim_a + Vector3(0.0, -4.5, 0.0), rim_b + Vector3(0.0, -4.5, 0.0), 1.9)

	# Cantilevered outer-wall lookout bastion jutting out over the hollow abyss.
	var c_angle := fposmod(angle - arc_step * 0.85, TAU)
	var c_deck := _wall_abutment(pieces, shell, rng, c_angle, y - 9.0, 32.0, 1.0)
	pieces.append(_piece_v(RAMPS[3], a_deck.lerp(c_deck, 0.5) + Vector3(0.0, -3.5, 0.0), Vector3(0.0, _yaw_radial(c_angle), 0.0), Vector3(6.0, 4.5, 5.5)))

	# Keep the center dramatically open, adding only a slender ruined cross-arch every 3rd bay so there's no full-cave skydive.
	if bay % 3 == 0:
		var far_a := fposmod(angle + PI, TAU)
		var far_pt := _wall_point(shell, far_a, y - 24.0, -10.0)
		var mid_spur := Vector3(cos(far_a) * 10.0, y - 19.0, sin(far_a) * 10.0)
		_beam_between(pieces, far_pt, mid_spur, 2.0)
		_monumental_plaza(pieces, rng, mid_spur + Vector3(0.0, 0.2, 0.0), _yaw_radial(far_a), 2.5, 2)
		bonus_spots.append(mid_spur + Vector3(0.0, 0.8, 0.0))

	_monumental_plaza(pieces, rng, a_deck + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 2.4, 0)
	bonus_spots.append(b_deck + Vector3(0.0, 0.5, 0.0))
	bonus_spots.append(c_deck + Vector3(0.0, 0.5, 0.0))
	_dress_structure(pieces, rng, a_deck, angle, 20.0, 3, 0.06)
	return a_deck + Vector3(0.0, 0.8, 0.0)

func _bay_central_monolith(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# Dense center-focused spire climbing surrounded by an open outer moat & radial flying buttresses!
	var center := Vector3(cos(angle) * 28.0, y, sin(angle) * 28.0)
	var yaw := _yaw_radial(angle)

	# Core colossal central column rising through the middle, orbited by the wraparound balcony deck.
	pieces.append(_piece_v(TOWER, Vector3(0.0, y - 54.0, 0.0), Vector3(0.0, yaw, 0.0), Vector3(4.4, 3.0, 4.4)))
	_monumental_plaza(pieces, rng, center + Vector3(0.0, 0.4, 0.0), yaw, 3.4, 1)

	# Secondary wraparound terrace on the opposite side of the central core, linked by ramps & curved bastions.
	var opp_balcony := Vector3(-cos(angle) * 32.0, y - 14.0, -sin(angle) * 32.0)
	_monumental_plaza(pieces, rng, opp_balcony + Vector3(0.0, 0.3, 0.0), yaw + PI, 2.7, 2)
	_viaduct_span(pieces, rng, center + Vector3(0.0, -1.5, 0.0), opp_balcony + Vector3(0.0, -1.5, 0.0), 15.0, 5.8, false, 0.0)
	pieces.append(_piece_v(RAMPS[3], center.lerp(opp_balcony, 0.5) + Vector3(0.0, -2.5, 0.0), Vector3(0.0, yaw + PI * 0.5, 0.0), Vector3(7.5, 5.0, 5.8)))

	# 3 sweeping radial flying buttresses anchoring the central monolith straight into the distant outer walls!
	for i in 3:
		var spoke_a := fposmod(angle + float(i) * (TAU / 3.0), TAU)
		var wall_anchor := _wall_point(shell, spoke_a, y - 22.0 - float(i) * 4.0, -12.0)
		var core_rim := Vector3(cos(spoke_a) * 24.0, y - 4.0, sin(spoke_a) * 24.0)
		_box_between(pieces, wall_anchor, core_rim, 12.0, 8.0)
		if i == 0:
			var wall_deck := _wall_abutment(pieces, shell, rng, spoke_a, y - 8.0, 22.0, 1.0)
			_viaduct_span(pieces, rng, core_rim + Vector3(0.0, 1.5, 0.0), wall_deck, 13.0, 5.4, true, 0.0)
			bonus_spots.append(wall_deck + Vector3(0.0, 0.5, 0.0))

	bonus_spots.append(opp_balcony + Vector3(0.0, 0.8, 0.0))
	_dress_structure(pieces, rng, center, angle, 26.0, 5, 0.04)
	return center + Vector3(0.0, 0.8, 0.0)

func _bay_shattered_collapse(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# Tectonic cave-in: wildly tilted fallen towers, skewed arches, wedged diagonal slabs, and rockslide ledges!
	var opp := fposmod(angle + rng.randf_range(2.3, 3.8), TAU)
	var a_deck := _wall_abutment(pieces, shell, rng, angle, y + 6.0, 32.0, 1.15)
	var b_deck := _wall_abutment(pieces, shell, rng, opp, y - 20.0, 32.0, 1.15)
	var mid := a_deck.lerp(b_deck, rng.randf_range(0.42, 0.58))

	# Steeply tilted cross-cavern wreckage bridge + skewed arches pointing in erratic directions.
	_viaduct_span(pieces, rng, a_deck, b_deck, 18.0, 6.8, true, 0.42)

	# Fallen sideways/diagonal Tower trunk wedged across a third wall!
	var side_a := fposmod(angle + rng.randf_range(1.2, 2.0), TAU)
	var fall_start := _wall_point(shell, side_a, y + 16.0, -8.0)
	var fall_end := mid + Vector3(cos(side_a) * -28.0, -24.0, sin(side_a) * -28.0)
	_fallen_tower_between(pieces, fall_start, fall_end, rng.randf_range(2.0, 2.8))

	# Skewed ruin walls, fractured Stone_10 ledges, and wedged rockslide boulders.
	for i in 3:
		var sa := angle + float(i) * 2.1 + rng.randf_range(-0.3, 0.3)
		var sp := mid + Vector3(cos(sa) * rng.randf_range(18.0, 36.0), rng.randf_range(-10.0, 6.0), sin(sa) * rng.randf_range(18.0, 36.0))
		var rot := Vector3(rng.randf_range(-0.55, 0.55), rng.randf_range(0.0, TAU), rng.randf_range(-0.55, 0.55))
		var mesh_path: String = WALL if i == 0 else (ARCHES[i % ARCHES.size()] if i == 1 else BROKEN)
		var sc := Vector3(1.2, 1.3, 1.3) if i == 0 else (Vector3.ONE * 3.8 if i == 1 else Vector3(2.2, 2.4, 2.2))
		pieces.append(_piece_v(mesh_path, sp, rot, sc))

	_monumental_plaza(pieces, rng, mid + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 3.1, 0)
	bonus_spots.append(a_deck + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(b_deck + Vector3(0.0, 0.6, 0.0))
	_dress_structure(pieces, rng, mid, angle, 28.0, 6, 0.48)
	return mid + Vector3(0.0, 0.8, 0.0)

func _bay_root_labyrinth(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# Dense, enclosing organic cavern choked with colossal root tangles, bulging cliffs, and hanging shelves!
	var decks: Array[Vector3] = []
	for i in 3:
		var a := fposmod(angle + float(i) * 2.09 + rng.randf_range(-0.22, 0.22), TAU)
		var ay := y - float(i) * 7.0
		var d := _wall_abutment(pieces, shell, rng, a, ay, rng.randf_range(36.0, 52.0), 1.25)
		decks.append(d)
		pieces.append(_piece_v(ROOTS, _wall_point(shell, a, ay + 18.0, 12.0), Vector3(0.28, _yaw_radial(a), 0.1), Vector3(4.5, 4.8, 4.2)))
		pieces.append(_piece_v(ROOTS, d + Vector3(0.0, 10.0, 0.0), Vector3(-0.22, _yaw_radial(a + 0.5), 0.14), Vector3(3.4, 3.6, 3.4)))
		bonus_spots.append(d + Vector3(0.0, 0.5, 0.0))

	var hub := (decks[0] + decks[1] + decks[2]) / 3.0 + Vector3(0.0, -4.0, 0.0)
	for i in 3:
		_viaduct_span(pieces, rng, decks[i] + Vector3(0.0, -2.5, 0.0), hub + Vector3(0.0, -2.5, 0.0), 15.0, 5.8, i == 0, 0.12)
		_beam_between(pieces, decks[i] + Vector3(0.0, -7.5, 0.0), hub + Vector3(0.0, -7.5, 0.0), 2.1)
		# Extra intermediate hanging root-terrace mid-span for dense multi-path climbing.
		var mid_shelf := decks[i].lerp(hub, 0.5) + Vector3(0.0, -1.0, 0.0)
		pieces.append(_piece_v(BROKEN, mid_shelf + Vector3(0.0, -2.2, 0.0), Vector3(0.0, _yaw_radial(angle + float(i)), 0.0), Vector3(1.8, 2.2, 1.8)))
		if i == 1:
			bonus_spots.append(mid_shelf + Vector3(0.0, 0.8, 0.0))

	_monumental_plaza(pieces, rng, hub + Vector3(0.0, 0.3, 0.0), _yaw_radial(angle), 3.6, 0)
	pieces.append(_piece_v(ROOTS, hub + Vector3(18.0, 16.0, -12.0), Vector3(0.16, _yaw_radial(angle + 1.1), -0.16), Vector3(3.8, 3.6, 3.8)))
	_dress_structure(pieces, rng, hub, angle, 28.0, 7, 0.18)
	return hub + Vector3(0.0, 0.8, 0.0)

func _bay_spire_chasm(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# Sharp gothic cathedral of giant wall-rooted stone spires connected by fast HalfPipe chutes & Ramp5 slides!
	var anchors: Array[Vector3] = []
	for i in 3:
		var a := fposmod(angle + float(i) * 2.08 + rng.randf_range(-0.22, 0.22), TAU)
		var ay := y - float(i) * 9.0
		var deck := _wall_abutment(pieces, shell, rng, a, ay, rng.randf_range(34.0, 50.0), 1.18)
		anchors.append(deck)
		pieces.append(_piece_v(SPIRES[1], deck + Vector3(0.0, -28.0, 0.0), Vector3(rng.randf_range(-0.18, 0.18), _yaw_radial(a), 0.0), Vector3(2.4, 2.8, 2.4)))
		pieces.append(_piece_v(SPIRES[0], _wall_point(shell, a + 0.18, ay - 18.0, 12.0), Vector3(0.14, _yaw_radial(a), -0.18), Vector3(3.8, 2.0, 3.0)))
		bonus_spots.append(deck + Vector3(0.0, 0.5, 0.0))

	var center := (anchors[0] + anchors[1] + anchors[2]) / 3.0 + Vector3(0.0, -6.0, 0.0)
	var rim0 := center + (anchors[0] - center).normalized() * 14.0 + Vector3(0.0, -2.5, 0.0)
	var rim1 := center + (anchors[1] - center).normalized() * 14.0 + Vector3(0.0, -2.5, 0.0)
	var rim2 := center + (anchors[2] - center).normalized() * 14.0 + Vector3(0.0, -2.5, 0.0)
	_pipe_between(pieces, anchors[0] + Vector3(0.0, -2.5, 0.0), rim0, 3.4)
	_pipe_between(pieces, rim1, anchors[1] + Vector3(0.0, -2.5, 0.0), 3.2)
	_viaduct_span(pieces, rng, anchors[2] + Vector3(0.0, -2.0, 0.0), rim2, 16.0, 6.4, false, 0.08)

	_monumental_plaza(pieces, rng, center + Vector3(0.0, 0.2, 0.0), _yaw_radial(angle), 3.2, 2)
	pieces.append(_piece_v(MASSES[bay % MASSES.size()], center + Vector3(0.0, -28.0, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.5, 2.0, 2.5)))
	pieces.append(_piece_v(RAMPS[3], center.lerp(anchors[1], 0.5) + Vector3(0.0, -3.5, 0.0), Vector3(0.0, _yaw_radial(angle + 1.0), 0.0), Vector3(7.5, 5.5, 6.0)))
	_dress_structure(pieces, rng, center, angle, 24.0, 4, 0.14)
	return center + Vector3(0.0, 0.8, 0.0)

# --- SIX SIGNATURE HERO LANDMARKS (one unmistakable centerpiece per biome zone!) ---

func _build_hero_landmark(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, biome: String, angle: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	match biome:
		"sanctum_cloister":
			return _hero_cloister_rotunda(pieces, shell, rng, angle, y, bonus_spots)
		"outer_abyss":
			return _hero_spiral_cliff_aqueduct(pieces, shell, rng, angle, y, bonus_spots)
		"central_monolith":
			return _hero_citadel_keep(pieces, shell, rng, angle, y, bonus_spots)
		"shattered_collapse":
			return _hero_fallen_colossus(pieces, shell, rng, angle, y, bonus_spots)
		"root_labyrinth":
			return _hero_root_cradle(pieces, shell, rng, angle, y, bonus_spots)
		_:
			return _hero_twin_fang_viaduct(pieces, shell, rng, angle, y, bonus_spots)

func _hero_cloister_rotunda(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE GRAND CLOISTER ROTUNDA: colossal symmetrical Chamber_Entrance + 4 cardinal towers + 4 triumphal arched causeways.
	var center := Vector3(0.0, y, 0.0)
	var chamber_scale := 2.35
	pieces.append(_piece_v(CHAMBER, center + Vector3(0.0, -7.8, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(chamber_scale, chamber_scale * 0.95, chamber_scale)))
	_monumental_plaza(pieces, rng, center + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 3.4, 1)

	for i in 4:
		var a := fposmod(angle + float(i) * (PI * 0.5), TAU)
		var wall_deck := _wall_abutment(pieces, shell, rng, a, y, 26.0, 1.2, false, true)
		var rim_pt := Vector3(cos(a) * 48.0, y, sin(a) * 48.0)
		_viaduct_span(pieces, rng, wall_deck, rim_pt, 18.0, 7.0, true, 0.0)
		_viaduct_span(pieces, rng, rim_pt, Vector3(cos(a) * 16.0, y, sin(a) * 16.0), 15.0, 6.2, false, 0.0)
		# Four symmetrical corner towers at 45° between causeways!
		var ta := fposmod(a + PI * 0.25, TAU)
		pieces.append(_piece_v(TOWER, Vector3(cos(ta) * 58.0, y - 42.0, sin(ta) * 58.0), Vector3(0.0, _yaw_radial(ta), 0.0), Vector3(3.2, 3.2, 3.2)))
		pieces.append(_piece_v(ARCHES[2], rim_pt + Vector3(0.0, -0.5, 0.0), Vector3(0.0, _yaw_radial(a), 0.0), Vector3(5.2, 5.4, 4.8)))
		bonus_spots.append(wall_deck + Vector3(0.0, 0.6, 0.0))
	return center + Vector3(0.0, 0.9, 0.0)

func _hero_spiral_cliff_aqueduct(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE SPIRAL CLIFF AQUEDUCT: 240° sweeping perimeter arched gallery wrapping the outer cavern wall with plunging chute!
	var steps := 5
	var prev_deck := Vector3.ZERO
	var first_deck := Vector3.ZERO
	for i in steps:
		var a := fposmod(angle + float(i) * 0.95, TAU)
		var sy := y - float(i) * 12.0
		var deck := _wall_abutment(pieces, shell, rng, a, sy, 30.0, 1.15)
		if i == 0:
			first_deck = deck
			_monumental_plaza(pieces, rng, deck + Vector3(0.0, 0.4, 0.0), _yaw_radial(a), 2.6, 1)
		else:
			var rim_p := prev_deck + (deck - prev_deck).normalized() * 12.0 + Vector3(0.0, -2.0, 0.0)
			var rim_c := deck + (prev_deck - deck).normalized() * 12.0 + Vector3(0.0, -2.0, 0.0)
			if i == steps - 1:
				_pipe_between(pieces, rim_p, rim_c, 3.6)
			else:
				_viaduct_span(pieces, rng, rim_p, rim_c, 16.0, 6.2, true, 0.0)
			bonus_spots.append(deck + Vector3(0.0, 0.6, 0.0))
		pieces.append(_piece_v(TOWER, _wall_point(shell, a, sy - 36.0, 6.0), Vector3(0.0, _yaw_radial(a), 0.0), Vector3(3.2, 2.8, 3.2)))
		prev_deck = deck
	return first_deck + Vector3(0.0, 0.9, 0.0)

func _hero_citadel_keep(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE CENTRAL CITADEL KEEP: colossal 120m-tall central fortress spire with stacked ring decks & 4 flying buttresses!
	var top_pt := Vector3(0.0, y, 0.0)
	var mid_pt := Vector3(0.0, y - 34.0, 0.0)
	var yaw := _yaw_radial(angle)

	pieces.append(_piece_v(TOWER, Vector3(0.0, y - 92.0, 0.0), Vector3(0.0, yaw, 0.0), Vector3(6.2, 3.4, 6.2)))
	_monumental_plaza(pieces, rng, top_pt + Vector3(0.0, 0.4, 0.0), yaw, 4.4, 1)
	_monumental_plaza(pieces, rng, mid_pt + Vector3(0.0, 0.4, 0.0), yaw + 0.8, 5.2, 2)

	for i in 4:
		var a := fposmod(angle + float(i) * (PI * 0.5), TAU)
		var wall_lo := _wall_point(shell, a, y - 62.0, -12.0)
		var wall_hi := _wall_abutment(pieces, shell, rng, a, y - 10.0, 22.0, 1.05)
		var rim_hi := Vector3(cos(a) * 28.0, y - 4.0, sin(a) * 28.0)
		var rim_lo := Vector3(cos(a) * 34.0, y - 36.0, sin(a) * 34.0)
		# Sweeping diagonal flying buttresses + upper arched skybridge.
		_box_between(pieces, wall_lo, rim_hi, 14.0, 9.5)
		if i % 2 == 0:
			_viaduct_span(pieces, rng, wall_hi, rim_hi + Vector3(0.0, 2.0, 0.0), 15.0, 6.0, true, 0.0)
		pieces.append(_piece_v(BASTION, rim_lo + Vector3(0.0, -2.0, 0.0), Vector3(0.0, _yaw_radial(a), 0.0), Vector3(2.8, 2.6, 2.8)))
		pieces.append(_piece_v(RAMPS[3], rim_hi.lerp(rim_lo, 0.5) + Vector3(-sin(a) * 14.0, 0.0, cos(a) * 14.0), Vector3(0.0, _yaw_tangent(a), 0.0), Vector3(7.5, 5.5, 6.2)))
		bonus_spots.append(rim_lo + Vector3(0.0, 1.0, 0.0))
	return top_pt + Vector3(0.0, 0.9, 0.0)

func _hero_fallen_colossus(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE FALLEN COLOSSUS BRIDGE: massive toppled monolith tower + snapped viaduct pitched steeply across the cavern!
	var opp := fposmod(angle + PI + rng.randf_range(-0.25, 0.25), TAU)
	var hi_deck := _wall_abutment(pieces, shell, rng, angle, y + 18.0, 32.0, 1.3)
	var lo_deck := _wall_abutment(pieces, shell, rng, opp, y - 42.0, 34.0, 1.3)
	var mid := hi_deck.lerp(lo_deck, 0.46)

	# Giant fallen tower spanning the entire abyss diagonally + shattered viaduct deck beside it!
	_fallen_tower_between(pieces, hi_deck + Vector3(0.0, -4.0, 0.0), lo_deck + Vector3(0.0, -4.0, 0.0), 3.8)
	_viaduct_span(pieces, rng, hi_deck + Vector3(0.0, -2.0, 0.0), lo_deck + Vector3(0.0, -2.0, 0.0), 20.0, 7.5, true, 0.52)

	# Giant avalanche Rock_02 boulders and skewed Wall ruins pinning the fallen colossus mid-chasm.
	var side_a := fposmod(angle + PI * 0.5, TAU)
	var side_b := fposmod(angle - PI * 0.5, TAU)
	_fallen_tower_between(pieces, _wall_point(shell, side_a, y + 4.0, -8.0), mid + Vector3(0.0, -10.0, 0.0), 2.8)
	_beam_between(pieces, _wall_point(shell, side_b, y - 34.0, -10.0), mid + Vector3(0.0, -8.0, 0.0), 2.4)
	pieces.append(_piece_v(ROCKS[1], hi_deck.lerp(mid, 0.5) + Vector3(0.0, -14.0, 0.0), Vector3(0.35, _yaw_radial(angle), -0.25), Vector3(3.4, 2.8, 3.2)))
	pieces.append(_piece_v(WALL, mid.lerp(lo_deck, 0.5) + Vector3(12.0, -2.0, -8.0), Vector3(-0.42, _yaw_radial(opp), 0.35), Vector3(1.5, 1.6, 1.6)))

	_monumental_plaza(pieces, rng, mid + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 3.4, 0)
	bonus_spots.append(hi_deck + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(lo_deck + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(hi_deck.lerp(mid, 0.5) + Vector3(0.0, 1.0, 0.0))
	return mid + Vector3(0.0, 0.9, 0.0)

func _hero_root_cradle(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE GREAT ROOT CRADLE: 6+ colossal interlocking root limbs suspending a giant ancient Chamber_Entrance sanctuary!
	var center := Vector3(cos(angle) * 10.0, y - 6.0, sin(angle) * 10.0)
	var chamber_scale := 2.2
	pieces.append(_piece_v(CHAMBER, center + Vector3(0.0, -7.5, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(chamber_scale, chamber_scale * 0.92, chamber_scale)))
	_monumental_plaza(pieces, rng, center + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 3.5, 0)

	for i in 6:
		var a := fposmod(angle + float(i) * (TAU / 6.0), TAU)
		var wall_pt := _wall_point(shell, a, y + (16.0 if i % 2 == 0 else -10.0), 8.0)
		pieces.append(_piece_v(ROOTS, wall_pt, Vector3(0.32, _yaw_radial(a), 0.12), Vector3(4.8, 5.2, 4.5)))
		if i % 2 == 0:
			var deck := _wall_abutment(pieces, shell, rng, a, y - float(i) * 2.5, 32.0, 1.2)
			var rim := center + Vector3(cos(a) * 16.0, -2.0, sin(a) * 16.0)
			_viaduct_span(pieces, rng, deck, rim, 15.0, 5.8, false, 0.12)
			pieces.append(_piece_v(ROOTS, deck.lerp(center, 0.55) + Vector3(0.0, 12.0, 0.0), Vector3(-0.24, _yaw_radial(a), 0.18), Vector3(3.8, 3.8, 3.8)))
			bonus_spots.append(deck + Vector3(0.0, 0.6, 0.0))
	return center + Vector3(0.0, 0.9, 0.0)

func _hero_twin_fang_viaduct(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE TWIN FANG VIADUCT: two colossal opposing Spikes_02 cliff fangs linked by twin parallel HalfPipe chutes & gatehouse!
	var opp := fposmod(angle + PI, TAU)
	var a_deck := _wall_abutment(pieces, shell, rng, angle, y + 6.0, 44.0, 1.35)
	var b_deck := _wall_abutment(pieces, shell, rng, opp, y - 16.0, 44.0, 1.35)
	var mid := a_deck.lerp(b_deck, 0.5)
	var tangent := Vector3(-sin(angle), 0.0, cos(angle))

	# Twin colossal cliff fangs erupting beside each promontory.
	pieces.append(_piece_v(SPIRES[1], a_deck + tangent * 18.0 + Vector3(0.0, -34.0, 0.0), Vector3(0.24, _yaw_radial(angle), 0.0), Vector3(3.0, 3.4, 3.0)))
	pieces.append(_piece_v(SPIRES[1], b_deck - tangent * 18.0 + Vector3(0.0, -34.0, 0.0), Vector3(0.24, _yaw_radial(opp), 0.0), Vector3(3.0, 3.4, 3.0)))
	pieces.append(_piece_v(SPIRES[0], mid + tangent * 22.0 + Vector3(0.0, -36.0, 0.0), Vector3(0.0, _yaw_radial(angle), 0.14), Vector3(4.2, 2.4, 3.6)))
	pieces.append(_piece_v(SPIRES[0], mid - tangent * 22.0 + Vector3(0.0, -36.0, 0.0), Vector3(0.0, _yaw_radial(angle), -0.14), Vector3(4.2, 2.4, 3.6)))

	# Twin parallel HalfPipe chutes flanking a central hanging arched gatehouse!
	_pipe_between(pieces, a_deck + tangent * 14.0 + Vector3(0.0, -2.5, 0.0), b_deck + tangent * 14.0 + Vector3(0.0, -2.5, 0.0), 3.4)
	_pipe_between(pieces, a_deck - tangent * 14.0 + Vector3(0.0, -2.5, 0.0), b_deck - tangent * 14.0 + Vector3(0.0, -2.5, 0.0), 3.4)
	_viaduct_span(pieces, rng, a_deck + Vector3(0.0, -2.0, 0.0), b_deck + Vector3(0.0, -2.0, 0.0), 14.0, 6.2, true, 0.0)

	_monumental_plaza(pieces, rng, mid + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 3.4, 2)
	bonus_spots.append(a_deck + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(b_deck + Vector3(0.0, 0.6, 0.0))
	return mid + Vector3(0.0, 0.9, 0.0)

# --- Biome-aware daisy-chain descent connector ---

func _daisy_chain_biome(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, biome: String, from_stand: Vector3, to_stand: Vector3, from_angle: float, to_angle: float, bay: int, bonus_spots: Array[Vector3]) -> void:
	var bspec: Dictionary = BIOME_SPECS.get(biome, BIOME_SPECS["sanctum_cloister"])
	var chaos: float = float(bspec["chaos"])
	var mid_y := (from_stand.y + to_stand.y) * 0.5
	var mid_angle := fposmod(from_angle + _angle_diff(from_angle, to_angle) * 0.5, TAU)

	var mid_anchor: Vector3
	if biome == "central_monolith":
		# Keep descent tightly wrapped around the central spire core!
		mid_anchor = Vector3(cos(mid_angle) * 34.0, mid_y, sin(mid_angle) * 34.0)
		_monumental_plaza(pieces, rng, mid_anchor + Vector3(0.0, 0.2, 0.0), _yaw_radial(mid_angle), 2.3, 1)
	elif biome == "outer_abyss":
		# Hug the outer perimeter wall tightly!
		mid_anchor = _wall_abutment(pieces, shell, rng, mid_angle, mid_y, rng.randf_range(22.0, 32.0), 0.95)
	else:
		mid_anchor = _wall_abutment(pieces, shell, rng, mid_angle, mid_y, rng.randf_range(32.0, 48.0), 1.0, false, biome == "sanctum_cloister")

	bonus_spots.append(mid_anchor + Vector3(0.0, 0.5, 0.0))

	var dir_from := Vector3(mid_anchor.x - from_stand.x, 0.0, mid_anchor.z - from_stand.z)
	var from_rim := from_stand + (dir_from.normalized() * minf(14.0, dir_from.length() * 0.35) if dir_from.length() > 1.0 else Vector3.ZERO) + Vector3(0.0, -2.6, 0.0)
	var dir_to := Vector3(mid_anchor.x - to_stand.x, 0.0, mid_anchor.z - to_stand.z)
	var to_rim := to_stand + (dir_to.normalized() * minf(14.0, dir_to.length() * 0.35) if dir_to.length() > 1.0 else Vector3.ZERO) + Vector3(0.0, -2.6, 0.0)
	var mid_rim := mid_anchor + Vector3(0.0, -2.2, 0.0)

	if biome == "spire_chasm" or (biome != "sanctum_cloister" and bay % 3 == 1):
		_pipe_between(pieces, from_rim + Vector3(0.0, -1.0, 0.0), mid_rim + Vector3(0.0, -0.5, 0.0), 2.8)
		_viaduct_span(pieces, rng, mid_rim, to_rim, 13.0, 5.4, false, chaos * 0.5)
	elif biome == "shattered_collapse" and bay % 2 == 0:
		_fallen_tower_between(pieces, from_rim, mid_rim, 2.2)
		_viaduct_span(pieces, rng, mid_rim, to_rim, 13.0, 5.4, false, chaos)
	else:
		_viaduct_span(pieces, rng, from_rim, mid_rim, 13.0, 5.2, false, chaos * 0.4)
		_viaduct_span(pieces, rng, mid_rim, to_rim, 13.0, 5.2, false, chaos * 0.4)

	# Forgiving intermediate stone stepping ledges along the connector.
	var step_a := from_rim.lerp(mid_rim, 0.5)
	var step_b := mid_rim.lerp(to_rim, 0.5)
	pieces.append(_piece_v(SLAB, step_a + Vector3(0.0, 0.6, 0.0), Vector3(0.04, _yaw_radial(mid_angle), 0.0), Vector3(1.8, 1.5, 1.8)))
	pieces.append(_piece_v(LEDGE, step_b + Vector3(0.0, 0.6, 0.0), Vector3(0.0, _yaw_radial(to_angle), 0.0), Vector3(1.65, 1.65, 1.65)))

	# Cross-shaft baffle shelf modulated by biome density (keeps outer_abyss airy while still breaking full-shaft freefall).
	var baffle_every: int = int(bspec["baffle_every"])
	if bay % baffle_every == 0:
		var baffle_angle := fposmod(mid_angle + PI + rng.randf_range(-0.35, 0.35), TAU)
		var baffle_wall := _wall_point(shell, baffle_angle, mid_y - 4.0, -10.0)
		var baffle_tip := Vector3(cos(baffle_angle) * 14.0, mid_y - 7.0, sin(baffle_angle) * 14.0)
		_viaduct_span(pieces, rng, baffle_wall, baffle_tip, 15.0, 6.0, false, chaos * 0.4)
		_monumental_plaza(pieces, rng, baffle_tip + Vector3(0.0, 0.2, 0.0), _yaw_radial(baffle_angle), 2.9, bay + 1)
		bonus_spots.append(baffle_tip + Vector3(0.0, 0.8, 0.0))

# --- Multi-scale dressing (respects biome order vs chaos + clear 14m landing apron) ---

func _dress_structure(pieces: Array, rng: RandomNumberGenerator, center: Vector3, base_angle: float, spread: float, count: int, chaos: float = 0.1) -> void:
	for i in count:
		var a := base_angle + (float(i) * (TAU / float(maxi(count, 1))) if chaos < 0.02 else rng.randf_range(0.0, TAU))
		var r := rng.randf_range(14.0, maxf(18.0, spread))
		var pos := center + Vector3(cos(a) * r, rng.randf_range(-4.5, 1.6), sin(a) * r)
		var tilt_x := rng.randf_range(-chaos, chaos)
		var tilt_z := rng.randf_range(-chaos, chaos)
		var yaw := _yaw_radial(a) if chaos < 0.02 else rng.randf_range(0.0, TAU)
		var roll := rng.randi_range(0, 9)
		match roll:
			0, 1:
				var p: String = DETAILS[rng.randi_range(0, DETAILS.size() - 1)]
				pieces.append(_piece_v(p, pos, Vector3(tilt_x, yaw, tilt_z), Vector3(rng.randf_range(0.9, 2.2), rng.randf_range(0.9, 2.3), rng.randf_range(0.9, 2.2))))
			2:
				pieces.append(_piece_v(ROCKS[0], pos, Vector3(tilt_x, yaw, tilt_z), Vector3(rng.randf_range(1.3, 2.6), rng.randf_range(1.0, 2.2), rng.randf_range(1.3, 2.6))))
			3:
				pieces.append(_piece_v(ARCHES[rng.randi_range(0, ARCHES.size() - 1)], pos + Vector3(0.0, -0.5, 0.0), Vector3(tilt_x, yaw, tilt_z), Vector3.ONE * rng.randf_range(1.8, 3.4)))
			4:
				pieces.append(_piece_v(RAMPS[rng.randi_range(0, RAMPS.size() - 1)], pos + Vector3(0.0, -1.2, 0.0), Vector3(tilt_x * 0.4, yaw, tilt_z * 0.4), Vector3(rng.randf_range(2.6, 5.2), rng.randf_range(2.0, 4.2), rng.randf_range(2.6, 4.8))))
			5:
				pieces.append(_piece_v(TALL_CUBE, pos + Vector3(0.0, -3.5, 0.0), Vector3(tilt_x, yaw, tilt_z), Vector3(rng.randf_range(4.0, 9.5), rng.randf_range(3.5, 8.5), rng.randf_range(4.0, 8.5))))
			6:
				pieces.append(_piece_v(ROOTS, pos + Vector3(0.0, 5.0, 0.0), Vector3(tilt_x, yaw, tilt_z), Vector3.ONE * rng.randf_range(1.3, 2.4)))
			7:
				pieces.append(_piece_v(SPIRES[0], pos + Vector3(0.0, -7.0, 0.0), Vector3(tilt_x, yaw, tilt_z), Vector3(rng.randf_range(1.2, 2.4), rng.randf_range(0.55, 1.15), rng.randf_range(1.2, 2.2))))
			8:
				pieces.append(_piece_v(BROKEN, pos, Vector3(tilt_x * 0.5, yaw, tilt_z * 0.5), Vector3(rng.randf_range(0.85, 1.45), rng.randf_range(1.2, 2.1), rng.randf_range(0.85, 1.45))))
			_:
				pieces.append(_piece(BROKEN_KILN, pos + Vector3(0.0, -0.4, 0.0), Vector3(0.0, yaw, 0.0), rng.randf_range(1.0, 1.6)))

# --- Checkpoint: ONLY place in the entire mod where blue Pyrelight.tscn spawns! ---

func _add_checkpoint(pieces: Array, stand: Vector3, angle: float) -> Vector3:
	pieces.append(_piece(LEDGE, stand + Vector3(0.0, -0.65, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.6))
	pieces.append(_piece(KILN, stand + Vector3(3.0, 0.1, 0.3), Vector3(0.0, _yaw_radial(angle), 0.0), 1.0))
	pieces.append(_piece(LIGHT, stand + Vector3(-1.6, 2.2, 0.4), Vector3.ZERO, 1.45))
	return stand + Vector3(0.0, 0.3, 0.0)

# --- Exact point-to-point structural builders ---

func _box_between(pieces: Array, a: Vector3, b: Vector3, width: float, thickness: float, roll_chaos: float = 0.0) -> void:
	var diff := b - a
	var length := diff.length()
	if length < 0.5:
		return
	var y_axis := diff / length
	var ref_up := Vector3.UP if absf(y_axis.dot(Vector3.UP)) < 0.96 else Vector3.FORWARD
	var x_axis := y_axis.cross(ref_up).normalized()
	var z_axis := x_axis.cross(y_axis).normalized()
	var basis := Basis(x_axis, y_axis, z_axis).orthonormalized()
	if roll_chaos > 0.01:
		basis = basis.rotated(y_axis, sin(a.x * 0.13 + b.z * 0.17) * roll_chaos * 0.55)
	var pad := 5.0
	var origin := a - y_axis * pad
	var xform := Transform3D(basis * Basis.from_scale(Vector3(width, (length + pad * 2.0) * 0.5, thickness)), origin)
	pieces.append(_xpiece(TALL_CUBE, xform))

func _fallen_tower_between(pieces: Array, a: Vector3, b: Vector3, radius_scale: float) -> void:
	var diff := b - a
	var length := diff.length()
	if length < 2.0:
		return
	var y_axis := diff / length
	var ref_up := Vector3.UP if absf(y_axis.dot(Vector3.UP)) < 0.96 else Vector3.FORWARD
	var x_axis := y_axis.cross(ref_up).normalized()
	var z_axis := x_axis.cross(y_axis).normalized()
	var basis := Basis(x_axis, y_axis, z_axis).orthonormalized()
	var sy := (length + 8.0) / 26.57
	var origin := a - y_axis * 4.0
	var xform := Transform3D(basis * Basis.from_scale(Vector3(radius_scale, sy, radius_scale)), origin)
	pieces.append(_xpiece(TOWER, xform))

func _beam_between(pieces: Array, a: Vector3, b: Vector3, cross_scale: float) -> void:
	var diff := b - a
	var length := diff.length()
	if length < 1.0:
		return
	var x_axis := diff / length
	var ref_up := Vector3.UP if absf(x_axis.dot(Vector3.UP)) < 0.96 else Vector3.FORWARD
	var z_axis := x_axis.cross(ref_up).normalized()
	var y_axis := z_axis.cross(x_axis).normalized()
	var basis := Basis(x_axis, y_axis, z_axis).orthonormalized()
	var sx := (length + 10.0) / 21.68
	var mid := (a + b) * 0.5
	var origin := mid + x_axis * (5.6 * sx)
	var xform := Transform3D(basis * Basis.from_scale(Vector3(sx, cross_scale, cross_scale)), origin)
	pieces.append(_xpiece(BEAM, xform))

func _pipe_between(pieces: Array, a: Vector3, b: Vector3, cross_scale: float) -> void:
	var diff := b - a
	var length := diff.length()
	if length < 1.0:
		return
	var x_axis := diff / length
	var ref_up := Vector3.UP if absf(x_axis.dot(Vector3.UP)) < 0.96 else Vector3.FORWARD
	var z_axis := x_axis.cross(ref_up).normalized()
	var y_axis := z_axis.cross(x_axis).normalized()
	var basis := Basis(x_axis, y_axis, z_axis).orthonormalized()
	var sx := (length + 8.0) / 2.0
	var origin := (a + b) * 0.5 + y_axis * (1.6 * cross_scale)
	var xform := Transform3D(basis * Basis.from_scale(Vector3(sx, cross_scale, cross_scale)), origin)
	pieces.append(_xpiece(HALF_PIPE, xform))

func _yaw_radial(angle: float) -> float:
	return -angle

func _yaw_tangent(angle: float) -> float:
	return -angle - PI * 0.5

func _angle_diff(from_a: float, to_a: float) -> float:
	return fposmod(to_a - from_a + PI, TAU) - PI

func _piece(path: String, position: Vector3, rotation: Vector3, scale: float) -> Dictionary:
	return {"path": path, "position": position, "rotation": rotation, "scale": scale}

func _piece_v(path: String, position: Vector3, rotation: Vector3, scale: Vector3) -> Dictionary:
	return {"path": path, "position": position, "rotation": rotation, "scale": scale}

func _xpiece(path: String, xform: Transform3D) -> Dictionary:
	return {"path": path, "transform": xform}
