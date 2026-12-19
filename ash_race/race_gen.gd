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

const THEMES := ["viaduct", "citadel", "ring_chamber", "spire_gorge", "root_canopy", "ramparts"]

const DIFFICULTIES := {
	0: {"name": "Cinder", "depth": 5200.0, "bay": 66.0, "radius": 158.0, "heals_every": 150.0, "centipede": false, "fog": 0.0015},
	1: {"name": "Ash", "depth": 2500.0, "bay": 56.0, "radius": 146.0, "heals_every": 120.0, "centipede": true, "fog": 0.0017},
	2: {"name": "Nightmare", "depth": 3000.0, "bay": 58.0, "radius": 138.0, "heals_every": 140.0, "centipede": true, "fog": 0.002},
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
	var bay_height: float = spec["bay"]
	var top_y := 58.0
	var finish_y := -depth - 18.0
	var bottom_y := finish_y - 42.0

	var shell := _build_shell(rng, radius, top_y, bottom_y)
	var pieces: Array = []
	var pickups: Array = []
	var checkpoints: Array = []
	var centipede_spawns: Array = []

	_add_visible_shell(pieces, shell)

	var spawn_angle := rng.randf_range(0.0, TAU)
	var spawn := _add_spawn_terrace(pieces, shell, rng, spawn_angle, 0.0)

	var theme_order := _shuffled_themes(rng)
	var theme_span := 360.0
	var y := -24.0
	var bay := 0
	var angle := fposmod(spawn_angle + rng.randf_range(1.1, 2.2), TAU)
	var last_stand := spawn
	var last_angle := spawn_angle
	var last_checkpoint_depth := 0.0
	var last_heal_depth := 0.0
	var next_centipede_depth := 500.0

	while y > -depth:
		var depth_now := -y
		var theme := _theme_at(depth_now, theme_span, theme_order, bay, rng)
		var stand := _build_superstructure(pieces, shell, rng, theme, angle, y, bay)
		_daisy_chain_descent(pieces, shell, rng, last_stand, stand, last_angle, angle, bay)
		_sculpt_cavern_walls(pieces, shell, rng, angle, y, bay)

		if depth_now - last_checkpoint_depth >= 340.0:
			var cp := _add_checkpoint(pieces, stand, angle)
			checkpoints.append(cp)
			last_checkpoint_depth = depth_now

		if depth_now - last_heal_depth >= float(spec["heals_every"]):
			pickups.append(stand + Vector3(0.0, 1.4, 0.0))
			last_heal_depth = depth_now

		if bay % 2 == 0:
			pieces.append(_piece(LIGHT, stand + Vector3(0.0, 3.4, 0.0), Vector3.ZERO, 1.2))

		if bool(spec["centipede"]) and depth_now >= next_centipede_depth:
			centipede_spawns.append(stand + Vector3(0.0, 1.8, 0.0))
			next_centipede_depth += 1000.0

		last_stand = stand
		last_angle = angle
		angle = fposmod(angle + rng.randf_range(1.05, 2.35), TAU)
		y -= bay_height * rng.randf_range(0.92, 1.08)
		bay += 1

	var finish := _add_finish_sanctuary(pieces, shell, rng, angle, finish_y)
	_daisy_chain_descent(pieces, shell, rng, last_stand, finish, last_angle, angle, bay)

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
		"spawn": spawn + Vector3(0.0, 1.0, 0.0),
		"themes": THEMES,
	}

func _shuffled_themes(rng: RandomNumberGenerator) -> Array[String]:
	var out: Array[String] = []
	for t in THEMES:
		out.append(t)
	for i in range(out.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := out[i]
		out[i] = out[j]
		out[j] = tmp
	return out

func _theme_at(depth_now: float, theme_span: float, order: Array[String], bay: int, rng: RandomNumberGenerator) -> String:
	var idx := int(floor(depth_now / theme_span)) % order.size()
	if bay > 0 and rng.randf() < 0.28:
		return order[(idx + rng.randi_range(1, order.size() - 1)) % order.size()]
	return order[idx]

# --- Outer cavern shell: continuous tilted rock-backed walls with zero staircase ledges ---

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

	# High vaulted rocky cavern ceiling dome & sealed cavern floor.
	var top_y: float = shell["top_y"]
	var bottom_y: float = shell["bottom_y"]
	var max_r: float = shell["max_radius"]
	pieces.append(_piece_v(TALL_CUBE, Vector3(0.0, top_y, 0.0), Vector3.ZERO, Vector3(max_r * 2.3, 8.0, max_r * 2.3)))
	for roof_i in 2:
		var roof_r := base_r * (0.28 + 0.36 * float(roof_i))
		var roof_count := 6 + roof_i * 4
		for s in roof_count:
			var ra := TAU * float(s) / float(roof_count)
			pieces.append(_piece_v(ROCKS[1], Vector3(cos(ra) * roof_r, top_y - 2.0, sin(ra) * roof_r), Vector3(PI, -ra, 0.0), Vector3(3.4, 2.2, 3.4)))

	pieces.append(_piece_v(TALL_CUBE, Vector3(0.0, bottom_y - 16.0, 0.0), Vector3.ZERO, Vector3(max_r * 2.3, 8.0, max_r * 2.3)))
	for floor_i in 2:
		var floor_r := base_r * (0.22 + 0.38 * float(floor_i))
		var floor_count := 6 + floor_i * 3
		for s in floor_count:
			var fa := TAU * float(s) / float(floor_count)
			pieces.append(_piece(ROCKS[1], Vector3(cos(fa) * floor_r, bottom_y + 2.0, sin(fa) * floor_r), Vector3(0.0, -fa, 0.0), 3.2))

# --- Spawn & Finish sanctuaries anchored cleanly into the outer cavern wall ---

func _add_spawn_terrace(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float) -> Vector3:
	var deck_pt := _wall_abutment(pieces, shell, rng, angle, y - 1.6, 38.0, 1.2, true)
	var stand := deck_pt + Vector3(0.0, 1.6, 0.0)
	_monumental_plaza(pieces, rng, stand + Vector3(0.0, -0.3, 0.0), _yaw_radial(angle), 1.9, 0, true)
	pieces.append(_piece(LEDGE, stand + Vector3(0.0, -0.95, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.6))
	# Sculpted rock cliff formations flanking the spawn overlook.
	_add_cliff_formation(pieces, shell, rng, angle + 0.48, y - 8.0, 1.35)
	_add_cliff_formation(pieces, shell, rng, angle - 0.48, y - 12.0, 1.35)
	_add_cliff_formation(pieces, shell, rng, angle + PI * 0.72, y - 16.0, 1.5)
	_add_cliff_formation(pieces, shell, rng, angle - PI * 0.72, y - 18.0, 1.5)
	return stand

func _add_finish_sanctuary(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float) -> Vector3:
	var deck_pt := _wall_abutment(pieces, shell, rng, angle, y - 1.4, 44.0, 1.35, true)
	var stand := deck_pt + Vector3(0.0, 1.4, 0.0)
	_monumental_plaza(pieces, rng, stand + Vector3(0.0, -0.3, 0.0), _yaw_radial(angle), 2.5, 1, true)
	pieces.append(_piece(CHAMBER, stand + Vector3(0.0, -2.2, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), 0.7))
	pieces.append(_piece(KILN, stand + Vector3(4.5, 0.1, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.15))
	pieces.append(_piece(LIGHT, stand + Vector3(0.0, 3.6, 0.0), Vector3.ZERO, 1.5))
	return stand

# --- Monumental building blocks: weighty plazas, heavy viaduct spans, wall abutments ---

func _monumental_plaza(pieces: Array, rng: RandomNumberGenerator, top_center: Vector3, yaw: float, radius_mul: float, style: int, keep_clear_top: bool = false) -> void:
	# Thick carved circular stone drum (never a thin floating disk!).
	var drum_h := 9.5 * clampf(radius_mul * 0.45, 0.85, 1.4)
	pieces.append(_piece_v(DECK, top_center + Vector3(0.0, -drum_h * 0.27 - 0.5, 0.0), Vector3(0.0, yaw, 0.0), Vector3(radius_mul, drum_h, radius_mul)))
	# Heavy structural pedestal / crag mass seated flush underneath top_center (zero protrusion through deck).
	match style % 4:
		0:
			var rock_sy := radius_mul * 0.65
			var mass_sy := radius_mul * 0.50
			pieces.append(_piece_v(ROCKS[1], top_center + Vector3(0.0, -2.2 - 8.93 * rock_sy, 0.0), Vector3(0.0, yaw, 0.0), Vector3(radius_mul * 0.78, rock_sy, radius_mul * 0.78)))
			pieces.append(_piece_v(MASSES[rng.randi_range(0, MASSES.size() - 1)], top_center + Vector3(0.0, -4.0 - 12.2 * mass_sy, 0.0), Vector3(0.0, yaw + 0.8, 0.0), Vector3(radius_mul * 0.52, mass_sy, radius_mul * 0.52)))
		1:
			pieces.append(_piece_v(TOWER, top_center + Vector3(0.0, -2.2 - 26.57 * 1.35, 0.0), Vector3(0.0, yaw, 0.0), Vector3(radius_mul * 1.15, 1.35, radius_mul * 1.15)))
			pieces.append(_piece_v(BASTION, top_center + Vector3(0.0, -2.2 - 5.61 * 1.6, 0.0), Vector3(0.0, yaw + PI * 0.5, 0.0), Vector3(radius_mul * 0.92, 1.6, radius_mul * 0.92)))
		2:
			var spike_sy := radius_mul * 0.45
			pieces.append(_piece_v(BASTION, top_center + Vector3(0.0, -2.2 - 5.61 * 1.5, 0.0), Vector3(0.0, yaw, 0.0), Vector3(radius_mul * 0.95, 1.5, radius_mul * 0.95)))
			pieces.append(_piece_v(SPIRES[1], top_center + Vector3(0.0, -3.2 - 3.6 * spike_sy, 0.0), Vector3(PI, yaw, 0.0), Vector3(radius_mul * 0.55, spike_sy, radius_mul * 0.55)))
		_:
			var root_sy := radius_mul * 0.85
			pieces.append(_piece_v(TALL_CUBE, top_center + Vector3(0.0, -2.2 - 2.0 * 11.5, 0.0), Vector3(0.0, yaw, 0.0), Vector3(radius_mul * 8.2, 11.5, radius_mul * 8.2)))
			pieces.append(_piece_v(ROOTS, top_center + Vector3(0.0, -8.0 - 6.2 * root_sy, 0.0), Vector3(0.15, yaw, 0.0), Vector3(radius_mul * 0.9, root_sy, radius_mul * 0.9)))
	if not keep_clear_top:
		pieces.append(_piece(LEDGE, top_center + Vector3(0.0, -0.75, 0.0), Vector3(0.0, yaw, 0.0), 1.55))

func _viaduct_span(pieces: Array, rng: RandomNumberGenerator, a: Vector3, b: Vector3, width: float, thickness: float, with_arches: bool = false) -> void:
	# Multi-layered monumental bridge: broad top deck + deeper recessed stone keel + heavy Beam side ribs.
	_box_between(pieces, a + Vector3(0.0, -thickness * 0.5, 0.0), b + Vector3(0.0, -thickness * 0.5, 0.0), width, thickness)
	_box_between(pieces, a + Vector3(0.0, -thickness * 1.15, 0.0), b + Vector3(0.0, -thickness * 1.15, 0.0), width * 0.56, thickness * 1.15)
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
			pieces.append(_piece_v(
				ARCHES[rng.randi_range(0, ARCHES.size() - 1)],
				pt + Vector3(0.0, -0.5, 0.0),
				Vector3(0.0, arch_yaw, 0.0),
				Vector3(arch_scale * 1.1, arch_scale, arch_scale * 0.95)
			))

func _wall_abutment(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, prominence: float, size_mul: float = 1.0, cap_flat: bool = false) -> Vector3:
	var wall_out := _wall_point(shell, angle, y, -16.0)
	var deck_pt := _wall_point(shell, angle, y, prominence)
	var lower_wall := _wall_point(shell, angle, y - 42.0 * size_mul, -10.0)
	var upper_wall := _wall_point(shell, angle, y + 24.0 * size_mul, -8.0)

	# Massive stone pier embedded 16m into the outer wall and cantilevered inward.
	_box_between(pieces, wall_out + Vector3(0.0, -6.0, 0.0), deck_pt + Vector3(0.0, -6.0, 0.0), 24.0 * size_mul, 11.5 * size_mul)
	# Twin heavy diagonal corbels bracing the underside deep into the wall below.
	_box_between(pieces, lower_wall, deck_pt + Vector3(0.0, -7.5, 0.0), 17.0 * size_mul, 12.0 * size_mul)
	# Massive rock outcrop fused right across the wall seam so architecture grows organically from rock.
	pieces.append(_piece_v(
		ROCKS[1],
		_wall_point(shell, angle, y - 10.0, 4.0),
		Vector3(rng.randf_range(-0.1, 0.12), _yaw_radial(angle + rng.randf_range(-0.25, 0.25)), 0.0),
		Vector3(rng.randf_range(2.6, 3.6), rng.randf_range(2.6, 3.6), rng.randf_range(2.4, 3.3)) * size_mul
	))
	# Upper cliff brow / buttress pilaster locking the abutment into the wall above.
	if not cap_flat:
		pieces.append(_piece_v(
			MASSES[rng.randi_range(0, MASSES.size() - 1)],
			upper_wall + Vector3(-cos(angle) * 10.0, 0.0, -sin(angle) * 10.0),
			Vector3(0.08, _yaw_radial(angle), 0.0),
			Vector3(2.2, 2.4, 2.2) * size_mul
		))
	# Flanking vertical stone fin along the wall face.
	var side_sign := 1.0 if rng.randf() > 0.5 else -1.0
	pieces.append(_piece_v(
		SPIRES[0],
		_wall_point(shell, angle + 0.18 * side_sign, y - 20.0, 6.0),
		Vector3(rng.randf_range(-0.14, 0.14), _yaw_radial(angle), rng.randf_range(-0.12, 0.12)),
		Vector3(3.4, 1.65, 2.4) * size_mul
	))
	if not cap_flat:
		var use_bastion := rng.randf() < 0.45
		if use_bastion:
			pieces.append(_piece_v(BASTION, deck_pt + Vector3(0.0, -1.5, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.1, 2.2, 2.1) * size_mul))
		else:
			_monumental_plaza(pieces, rng, deck_pt + Vector3(0.0, 0.2, 0.0), _yaw_radial(angle), 1.85 * size_mul, rng.randi_range(0, 3), true)
	return deck_pt

# --- Organic cavern wall sculpting (eliminates bare flat polygon faces 360° around the shaft) ---

func _add_cliff_formation(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, size_mul: float = 1.0) -> void:
	var kind := rng.randi_range(0, 4)
	match kind:
		0:
			# Colossal layered rock cliff overhang + boulder cluster.
			pieces.append(_piece_v(ROCKS[1], _wall_point(shell, angle, y, 2.0), Vector3(0.08, _yaw_radial(angle), 0.0), Vector3(3.8, 4.0, 3.4) * size_mul))
			pieces.append(_piece_v(MASSES[rng.randi_range(0, MASSES.size() - 1)], _wall_point(shell, angle + 0.18, y - 20.0, 8.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.2, 2.6, 2.1) * size_mul))
			pieces.append(_piece_v(ROCKS[0], _wall_point(shell, angle - 0.14, y + 10.0, 14.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(3.0, 2.4, 3.0) * size_mul))
		1:
			# Giant vertical ruined masonry buttress + sloping ramp haunch + arch.
			_box_between(pieces, _wall_point(shell, angle, y - 58.0 * size_mul, -6.0), _wall_point(shell, angle, y + 26.0 * size_mul, 14.0 * size_mul), 22.0 * size_mul, 24.0 * size_mul)
			pieces.append(_piece_v(RAMPS[3], _wall_point(shell, angle, y - 16.0, 24.0 * size_mul), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(9.0, 7.5, 6.5) * size_mul))
			pieces.append(_piece_v(ARCHES[rng.randi_range(0, ARCHES.size() - 1)], _wall_point(shell, angle, y + 2.0, 22.0 * size_mul), Vector3(0.0, _yaw_tangent(angle), 0.0), Vector3.ONE * 3.8 * size_mul))
		2:
			# Erupting jagged spire cluster + rock rib.
			pieces.append(_piece_v(SPIRES[1], _wall_point(shell, angle, y - 22.0, 10.0), Vector3(0.16, _yaw_radial(angle), 0.0), Vector3(2.2, 2.4, 2.2) * size_mul))
			pieces.append(_piece_v(SPIRES[0], _wall_point(shell, angle - 0.15, y - 12.0, 8.0), Vector3(-0.2, _yaw_radial(angle), 0.16), Vector3(3.8, 1.85, 3.0) * size_mul))
			pieces.append(_piece_v(ROCKS[1], _wall_point(shell, angle + 0.12, y - 6.0, -2.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(3.2, 2.8, 2.8) * size_mul))
		3:
			# Embedded wall turret tower + clinging roots + bastion balcony.
			pieces.append(_piece_v(TOWER, _wall_point(shell, angle, y - 34.0, 8.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(3.8, 2.9, 3.8) * size_mul))
			pieces.append(_piece_v(ROOTS, _wall_point(shell, angle + 0.15, y + 12.0, 6.0), Vector3(0.24, _yaw_radial(angle), 0.0), Vector3(3.6, 4.0, 3.2) * size_mul))
			pieces.append(_piece_v(BASTION, _wall_point(shell, angle, y + 6.0, 20.0 * size_mul), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.4, 2.4, 2.4) * size_mul))
		_:
			# Wall-hugging arched gallery ledge wrapping along the outer cavern face!
			var p_a := _wall_point(shell, angle - 0.28, y + 4.0, 14.0)
			var p_b := _wall_point(shell, angle + 0.28, y - 12.0, 14.0)
			_box_between(pieces, p_a + Vector3(0.0, -5.0, 0.0), p_b + Vector3(0.0, -5.0, 0.0), 18.0 * size_mul, 9.0 * size_mul)
			pieces.append(_piece_v(ROCKS[1], _wall_point(shell, angle, y - 18.0, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(3.8, 3.0, 3.2) * size_mul))
			pieces.append(_piece_v(WALL, _wall_point(shell, angle, y - 4.0, 18.0), Vector3(0.0, _yaw_tangent(angle), 0.0), Vector3(1.4, 1.5, 1.6) * size_mul))

func _sculpt_cavern_walls(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, main_angle: float, y: float, bay: int) -> void:
	# Distribute 4 huge rock/ruin cliff formations around the full circumference every bay.
	for i in 4:
		var a := fposmod(main_angle + 0.78 + float(i) * (TAU / 4.0) + rng.randf_range(-0.28, 0.28), TAU)
		var fy := y - float(i) * 11.0 + rng.randf_range(-8.0, 8.0)
		_add_cliff_formation(pieces, shell, rng, a, fy, rng.randf_range(1.05, 1.45))
	# Extra giant rock strata slab every bay to break vertical flatness across tiers.
	var strata_a := fposmod(main_angle + float(bay) * 1.15, TAU)
	pieces.append(_piece_v(ROCKS[1], _wall_point(shell, strata_a, y - 26.0, -4.0), Vector3(0.06, _yaw_radial(strata_a), 0.0), Vector3(4.5, 3.8, 3.8)))

# --- Six overarching, multi-scale, wall-attached Superstructure Archetypes ---

func _build_superstructure(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, theme: String, angle: float, y: float, bay: int) -> Vector3:
	match theme:
		"viaduct":
			return _build_viaduct(pieces, shell, rng, angle, y, bay)
		"citadel":
			return _build_citadel(pieces, shell, rng, angle, y, bay)
		"ring_chamber":
			return _build_ring_chamber(pieces, shell, rng, angle, y, bay)
		"spire_gorge":
			return _build_spire_gorge(pieces, shell, rng, angle, y, bay)
		"root_canopy":
			return _build_root_canopy(pieces, shell, rng, angle, y, bay)
		_:
			return _build_ramparts(pieces, shell, rng, angle, y, bay)

func _build_viaduct(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bay: int) -> Vector3:
	# Colossal wall-to-wall arched aqueduct with monumental central plaza, tower, and 4-way wall bracing.
	var opp := fposmod(angle + rng.randf_range(2.55, 3.7), TAU)
	var a_deck := _wall_abutment(pieces, shell, rng, angle, y, rng.randf_range(26.0, 36.0), 1.2)
	var b_deck := _wall_abutment(pieces, shell, rng, opp, y - rng.randf_range(4.0, 10.0), rng.randf_range(26.0, 36.0), 1.15)
	var mid := a_deck.lerp(b_deck, rng.randf_range(0.44, 0.56))

	# Heavy multi-tiered viaduct span + colonnade of colossal arches.
	_viaduct_span(pieces, rng, a_deck, b_deck, 20.0, 7.2, true)
	_beam_between(pieces, a_deck + Vector3(0.0, -9.0, 0.0), mid + Vector3(0.0, -9.0, 0.0), 2.1)
	_beam_between(pieces, mid + Vector3(0.0, -9.0, 0.0), b_deck + Vector3(0.0, -9.0, 0.0), 2.1)

	# Monumental central junction drum + flanking great tower + twin side flying buttresses into perpendicular walls.
	var span_dir := (b_deck - a_deck).normalized()
	var arch_yaw := atan2(-span_dir.z, span_dir.x)
	_monumental_plaza(pieces, rng, mid + Vector3(0.0, 0.5, 0.0), arch_yaw, 3.4, bay)
	pieces.append(_piece_v(TOWER, mid + Vector3(22.0, -32.0, 12.0), Vector3(0.0, arch_yaw, 0.0), Vector3(2.4, 2.3, 2.4)))

	var side_a := fposmod(angle + PI * 0.5, TAU)
	var side_b := fposmod(angle - PI * 0.5, TAU)
	_viaduct_span(pieces, rng, mid + Vector3(0.0, -4.0, 0.0), _wall_point(shell, side_a, y - 34.0, -10.0), 13.0, 7.5, false)
	_viaduct_span(pieces, rng, mid + Vector3(0.0, -4.0, 0.0), _wall_point(shell, side_b, y - 38.0, -10.0), 13.0, 7.5, false)
	# Sloped descent ramp spur off the viaduct plaza.
	var spur := mid + Vector3(cos(side_a), 0.0, sin(side_a)) * 38.0 + Vector3(0.0, -11.0, 0.0)
	_box_between(pieces, mid + Vector3(0.0, -3.5, 0.0), spur, 13.0, 5.5)
	pieces.append(_piece_v(RAMPS[3], spur + Vector3(0.0, -2.5, 0.0), Vector3(0.0, _yaw_radial(side_a), 0.0), Vector3(7.0, 5.0, 5.5)))

	_dress_structure(pieces, rng, a_deck, angle, 20.0, 5)
	_dress_structure(pieces, rng, mid, arch_yaw, 26.0, 7)
	return mid + Vector3(0.0, 0.8, 0.0)

func _build_citadel(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bay: int) -> Vector3:
	# Colossal cliff-fused stone citadel with tiered bastions, fortress tower, arched gate, and cross-cavern span.
	var a_deck := _wall_abutment(pieces, shell, rng, angle, y, 36.0, 1.35)
	var inward := Vector3(-cos(angle), 0.0, -sin(angle))
	var keep := a_deck + inward * rng.randf_range(44.0, 62.0) + Vector3(0.0, -7.0, 0.0)

	# Massive cantilevered roadway + twin heavy under-buttresses + rock cliff belly.
	_viaduct_span(pieces, rng, _wall_point(shell, angle, y, -12.0), keep, 26.0, 8.5, false)
	_box_between(pieces, _wall_point(shell, angle + 0.28, y - 48.0, -10.0), keep + Vector3(0.0, -9.0, 0.0), 16.0, 11.5)
	_box_between(pieces, _wall_point(shell, angle - 0.28, y - 48.0, -10.0), keep + Vector3(0.0, -9.0, 0.0), 16.0, 11.5)

	# Core citadel ensemble: monumental plaza drum + colossal Tower + curved Bastion + ruined Wall curtain + giant Arch.
	var yaw := _yaw_radial(angle)
	_monumental_plaza(pieces, rng, keep + Vector3(0.0, 0.4, 0.0), yaw, 3.8, 1)
	pieces.append(_piece_v(TOWER, keep + Vector3(0.0, -34.0, 0.0) - inward * 26.0, Vector3(0.0, yaw, 0.0), Vector3(3.6, 2.8, 3.6)))
	pieces.append(_piece_v(BASTION, keep + Vector3(0.0, -5.5, 0.0) + inward * 28.0, Vector3(0.0, yaw + PI, 0.0), Vector3(2.4, 2.2, 2.4)))
	pieces.append(_piece_v(WALL, a_deck + Vector3(0.0, -5.0, 0.0), Vector3(0.0, _yaw_tangent(angle + 0.14), 0.0), Vector3(1.4, 1.6, 1.6)))
	pieces.append(_piece_v(ARCHES[2], a_deck + inward * 18.0, Vector3(0.0, yaw, 0.0), Vector3(5.2, 5.4, 5.0)))
	pieces.append(_piece_v(RAMPS[3], keep + Vector3(0.0, -12.0, 0.0) - inward * 28.0, Vector3(0.0, yaw, 0.0), Vector3(9.5, 7.0, 6.2)))

	# Daisy-chain a heavy arched bridge from the keep across the center to the far wall.
	var flank_angle := fposmod(angle + rng.randf_range(2.2, 3.3) * (1.0 if bay % 2 == 0 else -1.0), TAU)
	var flank_deck := _wall_abutment(pieces, shell, rng, flank_angle, y - 16.0, 28.0, 1.15)
	_viaduct_span(pieces, rng, keep + Vector3(0.0, -2.0, 0.0), flank_deck + Vector3(0.0, -2.0, 0.0), 15.0, 6.5, true)

	_dress_structure(pieces, rng, keep, angle, 28.0, 8)
	_dress_structure(pieces, rng, a_deck, angle, 18.0, 4)
	return keep + Vector3(0.0, 0.8, 0.0)

func _build_ring_chamber(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bay: int) -> Vector3:
	# Colossal ancient circular stone collar spanning the cavern, welded to 3 outer walls with full viaduct spokes.
	var offset := Vector3(cos(angle) * 14.0, y - 8.0, sin(angle) * 14.0)
	var chamber_scale := rng.randf_range(1.85, 2.35)
	pieces.append(_piece_v(CHAMBER, offset + Vector3(0.0, -7.5, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(chamber_scale, chamber_scale * 0.95, chamber_scale)))

	var ring_r := 26.0 * chamber_scale
	var primary_stand := offset + Vector3(cos(angle) * ring_r * 0.72, 2.5, sin(angle) * ring_r * 0.72)

	for i in 3:
		var spoke_a := fposmod(angle + float(i) * (TAU / 3.0) + rng.randf_range(-0.18, 0.18), TAU)
		var wall_deck := _wall_abutment(pieces, shell, rng, spoke_a, y - float(i) * 3.5, 26.0, 1.15)
		var rim_pt := offset + Vector3(cos(spoke_a) * ring_r * 0.82, 0.5, sin(spoke_a) * ring_r * 0.82)
		# Heavy causeway spoke + deep diagonal brace down into the outer wall.
		_viaduct_span(pieces, rng, wall_deck, rim_pt, 17.0, 6.8, true)
		_box_between(pieces, _wall_point(shell, spoke_a, y - 46.0, -10.0), rim_pt + Vector3(0.0, -7.0, 0.0), 14.0, 9.5)
		if i == 0:
			_monumental_plaza(pieces, rng, rim_pt + Vector3(0.0, 0.4, 0.0), _yaw_radial(spoke_a), 2.5, 0)
			primary_stand = rim_pt + Vector3(0.0, 0.9, 0.0)
		else:
			pieces.append(_piece_v(BASTION, rim_pt + Vector3(0.0, -2.0, 0.0), Vector3(0.0, _yaw_radial(spoke_a), 0.0), Vector3(2.5, 2.5, 2.5)))

	# Heavy central sanctum bridge & plaza crossing the ring's core (eliminates straight-down skydive).
	var inner_a := offset + Vector3(cos(angle + 0.55) * ring_r * 0.82, -5.0, sin(angle + 0.55) * ring_r * 0.82)
	var inner_b := offset + Vector3(cos(angle + 0.55 + PI) * ring_r * 0.82, -9.0, sin(angle + 0.55 + PI) * ring_r * 0.82)
	_viaduct_span(pieces, rng, inner_a, inner_b, 16.0, 6.0, false)
	_monumental_plaza(pieces, rng, offset + Vector3(0.0, -6.5, 0.0), _yaw_radial(angle), 3.0, 2)
	pieces.append(_piece(BROKEN_KILN, primary_stand + Vector3(4.5, 0.0, -2.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.4))

	_dress_structure(pieces, rng, primary_stand, angle, 22.0, 7)
	pieces.append(_piece(LEDGE, primary_stand + Vector3(0.0, -0.55, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.6))
	return primary_stand + Vector3(0.0, 0.5, 0.0)

func _build_spire_gorge(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bay: int) -> Vector3:
	# Jagged cathedral of colossal wall-rooted stone spires interlocked across the shaft with curved HalfPipe chutes.
	var anchors: Array[Vector3] = []
	for i in 3:
		var a := fposmod(angle + float(i) * 2.08 + rng.randf_range(-0.22, 0.22), TAU)
		var ay := y - float(i) * 7.5
		var deck := _wall_abutment(pieces, shell, rng, a, ay, rng.randf_range(34.0, 50.0), 1.2)
		anchors.append(deck)
		pieces.append(_piece_v(SPIRES[1], deck + Vector3(0.0, -26.0, 0.0), Vector3(rng.randf_range(-0.18, 0.18), _yaw_radial(a), 0.0), Vector3(2.4, 2.6, 2.4)))
		pieces.append(_piece_v(SPIRES[0], _wall_point(shell, a + 0.18, ay - 18.0, 12.0), Vector3(0.12, _yaw_radial(a), -0.18), Vector3(3.8, 1.9, 3.0)))
		pieces.append(_piece_v(ROCKS[1], deck + Vector3(0.0, -12.0, 0.0), Vector3(0.0, _yaw_radial(a), 0.0), Vector3(2.6, 2.2, 2.6)))

	# Massive central jagged rock spire island where all 3 chutes/bridges converge cleanly at its rim.
	var center := (anchors[0] + anchors[1] + anchors[2]) / 3.0 + Vector3(0.0, -5.0, 0.0)
	var rim0 := center + (anchors[0] - center).normalized() * 14.0 + Vector3(0.0, -2.5, 0.0)
	var rim1 := center + (anchors[1] - center).normalized() * 14.0 + Vector3(0.0, -2.5, 0.0)
	var rim2 := center + (anchors[2] - center).normalized() * 14.0 + Vector3(0.0, -2.5, 0.0)
	_pipe_between(pieces, anchors[0] + Vector3(0.0, -2.5, 0.0), rim0, 3.4)
	_pipe_between(pieces, rim1, anchors[1] + Vector3(0.0, -2.5, 0.0), 3.2)
	_viaduct_span(pieces, rng, anchors[2] + Vector3(0.0, -2.0, 0.0), rim2, 16.0, 6.5, false)
	_viaduct_span(pieces, rng, anchors[0] + Vector3(0.0, -8.0, 0.0), anchors[2] + Vector3(0.0, -8.0, 0.0), 13.0, 5.5, false)

	_monumental_plaza(pieces, rng, center + Vector3(0.0, 0.2, 0.0), _yaw_radial(angle), 3.3, 2)
	pieces.append(_piece_v(MASSES[bay % MASSES.size()], center + Vector3(0.0, -28.0, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.6, 2.0, 2.6)))
	pieces.append(_piece_v(RAMPS[3], center.lerp(anchors[1], 0.45) + Vector3(0.0, -4.0, 0.0), Vector3(0.0, _yaw_radial(angle + 1.0), 0.0), Vector3(7.5, 5.5, 6.0)))

	_dress_structure(pieces, rng, center, angle, 26.0, 7)
	_dress_structure(pieces, rng, anchors[0], angle, 18.0, 4)
	return center + Vector3(0.0, 0.8, 0.0)

func _build_root_canopy(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bay: int) -> Vector3:
	# Organic ancient cavern canopy: giant rock cliff overhangs & colossal roots suspending a multi-tiered stone nexus.
	var decks: Array[Vector3] = []
	for i in 3:
		var a := fposmod(angle + float(i) * 2.1 + rng.randf_range(-0.24, 0.24), TAU)
		var ay := y - float(i) * 6.5
		var d := _wall_abutment(pieces, shell, rng, a, ay, rng.randf_range(32.0, 48.0), 1.25)
		decks.append(d)
		pieces.append(_piece_v(ROOTS, _wall_point(shell, a, ay + 18.0, 10.0), Vector3(0.26, _yaw_radial(a), 0.08), Vector3(4.2, 4.6, 3.8)))
		pieces.append(_piece_v(ROOTS, d + Vector3(0.0, 10.0, 0.0), Vector3(-0.2, _yaw_radial(a + 0.5), 0.12), Vector3(3.2, 3.4, 3.2)))
		pieces.append(_piece_v(MASSES[(bay + i) % MASSES.size()], _wall_point(shell, a, ay - 14.0, 20.0), Vector3(0.05, _yaw_radial(a), 0.0), Vector3(2.2, 2.0, 2.2)))

	# Massive central root-gripped rock island wedged into all 3 overhangs.
	var hub := (decks[0] + decks[1] + decks[2]) / 3.0 + Vector3(0.0, -4.0, 0.0)
	for i in 3:
		_viaduct_span(pieces, rng, decks[i] + Vector3(0.0, -2.5, 0.0), hub + Vector3(0.0, -2.5, 0.0), 15.0, 6.0, i == 0)
		_beam_between(pieces, decks[i] + Vector3(0.0, -7.5, 0.0), hub + Vector3(0.0, -7.5, 0.0), 2.1)

	_monumental_plaza(pieces, rng, hub + Vector3(0.0, 0.3, 0.0), _yaw_radial(angle), 3.6, 0)
	pieces.append(_piece_v(BROKEN, hub + Vector3(15.0, -2.8, -10.0), Vector3(0.0, _yaw_radial(angle + 0.7), 0.0), Vector3(2.2, 2.6, 2.2)))
	pieces.append(_piece_v(ROOTS, hub + Vector3(18.0, 16.0, -12.0), Vector3(0.15, _yaw_radial(angle + 1.2), -0.15), Vector3(3.4, 3.2, 3.4)))

	_dress_structure(pieces, rng, hub, angle, 28.0, 8)
	_dress_structure(pieces, rng, decks[0], angle, 18.0, 4)
	return hub + Vector3(0.0, 0.8, 0.0)

func _build_ramparts(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bay: int) -> Vector3:
	# Twin colossal monolith towers & multi-tiered stepped rampart fortress spanning wall to wall.
	var wall_deck := _wall_abutment(pieces, shell, rng, angle, y, 28.0, 1.25)
	var inward := Vector3(-cos(angle), 0.0, -sin(angle))
	var inner_tower := wall_deck + inward * 62.0 + Vector3(0.0, -8.0, 0.0)
	var far_angle := fposmod(angle + rng.randf_range(2.4, 3.5), TAU)
	var far_deck := _wall_abutment(pieces, shell, rng, far_angle, y - 16.0, 28.0, 1.2)

	var yaw := _yaw_radial(angle)
	var tangent := Vector3(-sin(angle), 0.0, cos(angle))
	pieces.append(_piece_v(TOWER, _wall_point(shell, angle, y - 38.0, 10.0), Vector3(0.0, yaw, 0.0), Vector3(4.0, 3.2, 4.0)))
	# Flanking monolith watchtower beside the rampart deck so the landing plaza stays completely open.
	pieces.append(_piece_v(TOWER, inner_tower + tangent * 28.0 + Vector3(0.0, -40.0, 0.0), Vector3(0.0, yaw + 0.6, 0.0), Vector3(3.6, 2.8, 3.6)))
	_monumental_plaza(pieces, rng, inner_tower + Vector3(0.0, 0.4, 0.0), yaw, 3.5, 1)

	# Heavy wall-to-tower-to-wall skybridges + deep diagonal wall braces.
	_viaduct_span(pieces, rng, wall_deck, inner_tower, 20.0, 7.2, true)
	_viaduct_span(pieces, rng, inner_tower + Vector3(0.0, -2.0, 0.0), far_deck, 17.0, 6.5, true)
	_box_between(pieces, _wall_point(shell, angle + 0.36, y - 50.0, -10.0), inner_tower + Vector3(0.0, -10.0, 0.0), 15.0, 10.5)
	_box_between(pieces, _wall_point(shell, angle - 0.36, y - 50.0, -10.0), inner_tower + Vector3(0.0, -10.0, 0.0), 15.0, 10.5)

	var bridge_mid := wall_deck.lerp(inner_tower, 0.5)
	pieces.append(_piece_v(WALL, bridge_mid + Vector3(0.0, -2.5, 0.0), Vector3(0.0, yaw, 0.0), Vector3(1.3, 1.45, 1.45)))
	pieces.append(_piece_v(RAMPS[3], inner_tower + Vector3(0.0, -7.0, 0.0) + inward * 20.0, Vector3(0.0, yaw + 1.2, 0.0), Vector3(8.0, 5.5, 6.0)))
	pieces.append(_piece_v(BASTION, far_deck.lerp(inner_tower, 0.5) + Vector3(0.0, -2.5, 0.0), Vector3(0.0, _yaw_radial(far_angle), 0.0), Vector3(2.8, 2.6, 2.8)))

	_dress_structure(pieces, rng, inner_tower, angle, 28.0, 8)
	_dress_structure(pieces, rng, wall_deck, angle, 18.0, 4)
	return inner_tower + Vector3(0.0, 0.8, 0.0)

# --- Daisy-chained inter-bay descent connector (wall-rooted stepping path + guaranteed center baffle) ---

func _daisy_chain_descent(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, from_stand: Vector3, to_stand: Vector3, from_angle: float, to_angle: float, bay: int) -> void:
	var mid_y := (from_stand.y + to_stand.y) * 0.5
	var mid_angle := fposmod(from_angle + _angle_diff(from_angle, to_angle) * 0.5, TAU)
	var mid_wall_deck := _wall_abutment(pieces, shell, rng, mid_angle, mid_y, rng.randf_range(34.0, 50.0), 1.0)

	# Connect at each plaza's outer rim (14m from center) so spans fuse solidly into the drum without blocking the center stand.
	var dir_from := Vector3(mid_wall_deck.x - from_stand.x, 0.0, mid_wall_deck.z - from_stand.z)
	var from_rim := from_stand + (dir_from.normalized() * minf(14.0, dir_from.length() * 0.35) if dir_from.length() > 1.0 else Vector3.ZERO) + Vector3(0.0, -2.6, 0.0)
	var dir_to := Vector3(mid_wall_deck.x - to_stand.x, 0.0, mid_wall_deck.z - to_stand.z)
	var to_rim := to_stand + (dir_to.normalized() * minf(14.0, dir_to.length() * 0.35) if dir_to.length() > 1.0 else Vector3.ZERO) + Vector3(0.0, -2.6, 0.0)
	var mid_rim := mid_wall_deck + Vector3(0.0, -2.2, 0.0)

	match bay % 3:
		0:
			_viaduct_span(pieces, rng, from_rim, mid_rim, 13.0, 5.2, false)
			_viaduct_span(pieces, rng, mid_rim, to_rim, 13.0, 5.2, false)
		1:
			_pipe_between(pieces, from_rim + Vector3(0.0, -1.0, 0.0), mid_rim + Vector3(0.0, -0.5, 0.0), 2.8)
			_viaduct_span(pieces, rng, mid_rim, to_rim, 13.0, 5.5, false)
		_:
			_viaduct_span(pieces, rng, from_rim, mid_rim, 13.5, 5.5, false)
			pieces.append(_piece_v(RAMPS[3], mid_rim.lerp(to_rim, 0.5) + Vector3(0.0, -1.0, 0.0), Vector3(0.0, _yaw_radial(to_angle), 0.0), Vector3(7.0, 4.8, 5.5)))
			_beam_between(pieces, mid_rim + Vector3(0.0, -1.5, 0.0), to_rim + Vector3(0.0, -1.5, 0.0), 1.95)

	# Forgiving intermediate rock/slab steps along the descent line.
	var step_a := from_rim.lerp(mid_rim, 0.5)
	var step_b := mid_rim.lerp(to_rim, 0.5)
	pieces.append(_piece_v(SLAB, step_a + Vector3(0.0, 0.6, 0.0), Vector3(0.04, _yaw_radial(mid_angle), 0.0), Vector3(1.8, 1.5, 1.8)))
	pieces.append(_piece_v(LEDGE, step_b + Vector3(0.0, 0.6, 0.0), Vector3(0.0, _yaw_radial(to_angle), 0.0), Vector3(1.65, 1.65, 1.65)))

	# Wide wall-rooted central baffle shelf breaking any straight vertical skydive through the middle.
	var baffle_angle := fposmod(mid_angle + PI + rng.randf_range(-0.35, 0.35), TAU)
	var baffle_wall := _wall_point(shell, baffle_angle, mid_y - 4.0, -10.0)
	var baffle_tip := Vector3(cos(baffle_angle) * 14.0, mid_y - 7.0, sin(baffle_angle) * 14.0)
	_viaduct_span(pieces, rng, baffle_wall, baffle_tip, 16.0, 6.2, false)
	_monumental_plaza(pieces, rng, baffle_tip + Vector3(0.0, 0.2, 0.0), _yaw_radial(baffle_angle), 3.1, bay + 1)

# --- Multi-scale dressing (medium + small climbing details on every superstructure) ---

func _dress_structure(pieces: Array, rng: RandomNumberGenerator, center: Vector3, base_angle: float, spread: float, count: int) -> void:
	for i in count:
		var a := base_angle + rng.randf_range(0.0, TAU)
		var r := rng.randf_range(14.0, maxf(18.0, spread))
		var pos := center + Vector3(cos(a) * r, rng.randf_range(-5.5, 1.8), sin(a) * r)
		var roll := rng.randi_range(0, 9)
		match roll:
			0, 1:
				var p: String = DETAILS[rng.randi_range(0, DETAILS.size() - 1)]
				pieces.append(_piece_v(p, pos, Vector3(rng.randf_range(-0.18, 0.18), rng.randf_range(0.0, TAU), 0.0), Vector3(rng.randf_range(0.9, 2.2), rng.randf_range(0.9, 2.3), rng.randf_range(0.9, 2.2))))
			2:
				pieces.append(_piece_v(ROCKS[0], pos, Vector3(rng.randf_range(-0.2, 0.2), rng.randf_range(0.0, TAU), 0.0), Vector3(rng.randf_range(1.3, 2.8), rng.randf_range(1.0, 2.4), rng.randf_range(1.3, 2.8))))
			3:
				pieces.append(_piece_v(ARCHES[rng.randi_range(0, ARCHES.size() - 1)], pos + Vector3(0.0, -0.5, 0.0), Vector3(0.0, rng.randf_range(0.0, TAU), 0.0), Vector3.ONE * rng.randf_range(1.8, 3.4)))
			4:
				pieces.append(_piece_v(RAMPS[rng.randi_range(0, RAMPS.size() - 1)], pos + Vector3(0.0, -1.2, 0.0), Vector3(0.0, rng.randf_range(0.0, TAU), 0.0), Vector3(rng.randf_range(2.6, 5.2), rng.randf_range(2.0, 4.2), rng.randf_range(2.6, 4.8))))
			5:
				pieces.append(_piece_v(TALL_CUBE, pos + Vector3(0.0, -3.5, 0.0), Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(0.0, TAU), 0.0), Vector3(rng.randf_range(4.0, 10.0), rng.randf_range(3.5, 9.0), rng.randf_range(4.0, 9.0))))
			6:
				pieces.append(_piece_v(ROOTS, pos + Vector3(0.0, 5.0, 0.0), Vector3(rng.randf_range(-0.25, 0.25), rng.randf_range(0.0, TAU), 0.0), Vector3.ONE * rng.randf_range(1.3, 2.4)))
			7:
				pieces.append(_piece_v(SPIRES[0], pos + Vector3(0.0, -7.0, 0.0), Vector3(rng.randf_range(-0.22, 0.22), rng.randf_range(0.0, TAU), 0.0), Vector3(rng.randf_range(1.2, 2.4), rng.randf_range(0.55, 1.15), rng.randf_range(1.2, 2.2))))
			8:
				pieces.append(_piece_v(BROKEN, pos, Vector3(0.0, rng.randf_range(0.0, TAU), 0.0), Vector3(rng.randf_range(0.85, 1.45), rng.randf_range(1.2, 2.1), rng.randf_range(0.85, 1.45))))
			_:
				pieces.append(_piece(BROKEN_KILN, pos + Vector3(0.0, -0.4, 0.0), Vector3(0.0, rng.randf_range(0.0, TAU), 0.0), rng.randf_range(1.0, 1.6)))

func _add_checkpoint(pieces: Array, stand: Vector3, angle: float) -> Vector3:
	pieces.append(_piece(LEDGE, stand + Vector3(0.0, -0.6, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), 1.6))
	pieces.append(_piece(KILN, stand + Vector3(2.8, 0.1, 0.3), Vector3(0.0, _yaw_radial(angle), 0.0), 0.95))
	pieces.append(_piece(LIGHT, stand + Vector3(-1.8, 1.8, 0.4), Vector3.ZERO, 1.25))
	return stand + Vector3(0.0, 0.3, 0.0)

# --- Exact point-to-point structural builders ---

func _box_between(pieces: Array, a: Vector3, b: Vector3, width: float, thickness: float) -> void:
	var diff := b - a
	var length := diff.length()
	if length < 0.5:
		return
	var y_axis := diff / length
	var ref_up := Vector3.UP if absf(y_axis.dot(Vector3.UP)) < 0.96 else Vector3.FORWARD
	var x_axis := y_axis.cross(ref_up).normalized()
	var z_axis := x_axis.cross(y_axis).normalized()
	var basis := Basis(x_axis, y_axis, z_axis).orthonormalized()
	var pad := 5.0
	var origin := a - y_axis * pad
	var xform := Transform3D(basis * Basis.from_scale(Vector3(width, (length + pad * 2.0) * 0.5, thickness)), origin)
	pieces.append(_xpiece(TALL_CUBE, xform))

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
