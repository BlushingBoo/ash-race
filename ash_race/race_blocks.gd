extends RefCounted

# Procedural archetype blocks, LUT-calibrated matte triplanar materials matching Idols of Ash's
# exact 256px @ 0.07-0.095 texel density (~18-23 px/m), and physically grounded non-teal braziers.

const TEX_SIZE := 256

static var _tex_cache: Dictionary = {}
static var _mat_cache: Dictionary = {}
static var _mesh_cache: Dictionary = {}
static var _shape_cache: Dictionary = {}
static var _brazier_bowl_mesh: Mesh = null
static var _brazier_coal_mesh: Mesh = null
static var _brazier_iron_mat: StandardMaterial3D = null

# All native textures are 256x256. Calibrated to Wall_04 (scale=0.07, eff_lum=0.429) and
# Wall_05/Rock_02 (scale=0.07, eff_lum=0.326), with roughness=1.0, metallic=0.0.
const NATIVE_TEX_SPECS := {
	"native_wall_04": {"path": "res://Art/Textures/Wall_04.png", "scale": 0.070, "tint": Color(0.75, 0.75, 0.74)},
	"native_wall_05": {"path": "res://Art/Textures/Wall_05.png", "scale": 0.070, "tint": Color(0.57, 0.57, 0.57)},
	"native_rock": {"path": "res://Art/Textures/Rock.png", "scale": 0.085, "tint": Color(0.84, 0.83, 0.80)},
	"native_rock_mossy": {"path": "res://Art/Textures/Rock_Mossy_01.png", "scale": 0.080, "tint": Color(0.72, 0.75, 0.70)},
	"native_dungeon_wall": {"path": "res://Art/Textures/Dungeon_Wall_02.png", "scale": 0.085, "tint": Color(1.0, 0.99, 0.96)},
	"native_dirt": {"path": "res://Art/Textures/Dirt_Dried_01.png", "scale": 0.080, "tint": Color(0.86, 0.80, 0.70)},
	"native_tiles": {"path": "res://Art/Textures/Tiles_01.png", "scale": 0.085, "tint": Color(0.68, 0.67, 0.64)},
	"native_white_plank": {"path": "res://Art/Textures/WhiteWoodPlank_01.png", "scale": 0.095, "tint": Color(0.58, 0.55, 0.50)},
	"native_bark": {"path": "res://Art/Textures/Bark_01.png", "scale": 0.095, "tint": Color(0.68, 0.64, 0.58)},
	"native_wood_dark": {"path": "res://Art/Textures/Wood_Colorized.png", "scale": 0.092, "tint": Color(1.0, 0.96, 0.90)},
}

# 6 custom 256x256 organic seamless multi-octave textures calibrated to ~19-22 texels/m & eff_lum 0.25-0.39.
const CUSTOM_MAT_SPECS := {
	"basalt_hex": {"scale": 0.075},
	"iron_rivet": {"scale": 0.085},
	"carved_sandstone": {"scale": 0.078},
	"moss_ashlar": {"scale": 0.078},
	"timber_scaffold": {"scale": 0.088},
	"sanctum_glyph": {"scale": 0.075},
}

const ALL_BLOCK_TYPES := [
	"basalt_cluster",
	"iron_truss",
	"iron_cage_ring",
	"timber_balcony",
	"stepped_ziggurat",
	"hollow_obelisk",
	"ribbed_vault_arch",
	"timber_catwalk",
	"fluted_chute",
	"twisted_root_arch",
	"fractured_slab",
	"spiral_stair_tier",
	"brazier_pillar",
]

func get_material(mat_id: String) -> StandardMaterial3D:
	if mat_id == "":
		return null
	if _mat_cache.has(mat_id):
		return _mat_cache[mat_id]

	var mat := StandardMaterial3D.new()
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_triplanar_sharpness = 1.6
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.roughness = 1.0
	mat.metallic = 0.0

	if CUSTOM_MAT_SPECS.has(mat_id):
		var spec: Dictionary = CUSTOM_MAT_SPECS[mat_id]
		var sc: float = float(spec["scale"])
		mat.albedo_texture = _get_custom_texture(mat_id)
		mat.uv1_scale = Vector3(sc, sc, sc)
		_mat_cache[mat_id] = mat
		return mat

	if NATIVE_TEX_SPECS.has(mat_id):
		var spec: Dictionary = NATIVE_TEX_SPECS[mat_id]
		var tpath := String(spec["path"])
		if ResourceLoader.exists(tpath):
			mat.albedo_texture = load(tpath)
		var sc: float = float(spec["scale"])
		mat.uv1_scale = Vector3(sc, sc, sc)
		mat.albedo_color = spec["tint"]
		_mat_cache[mat_id] = mat
		return mat

	return null

func apply_material_override(node: Node, mat_id: String) -> void:
	if mat_id == "":
		return
	var mat := get_material(mat_id)
	if mat == null:
		return
	_apply_mat_recursive(node, mat)

func _apply_mat_recursive(node: Node, mat: StandardMaterial3D) -> void:
	if node is MeshInstance3D:
		node.material_override = mat
	for child in node.get_children():
		_apply_mat_recursive(child, mat)

func spawn_procedural_transform(block_type: String, xform: Transform3D, mat_id: String, parent: Node) -> Node3D:
	var root := _build_block_instance(block_type, mat_id)
	if root == null:
		return null
	parent.add_child(root)
	root.transform = xform
	return root

func spawn_procedural(block_type: String, pos: Vector3, rot: Vector3, scale_vec: Vector3, mat_id: String, parent: Node) -> Node3D:
	var root := _build_block_instance(block_type, mat_id)
	if root == null:
		return null
	parent.add_child(root)
	root.position = pos
	root.rotation = rot
	root.scale = scale_vec
	return root

func attach_grounded_brazier_light(parent: Node3D, light_spec: Dictionary) -> void:
	# ONLY called on physically grounded light-bearing blocks (proc:brazier_pillar & proc:iron_cage_ring).
	# Seats a recessed glowing ember bed directly INSIDE the solid stone/iron fire dish — NEVER floating in air!
	if parent == null or light_spec.is_empty():
		return
	var btype := String(parent.get_meta("proc_block", ""))
	if btype != "brazier_pillar" and btype != "iron_cage_ring":
		return

	var col: Color = light_spec.get("color", Color(1.0, 0.60, 0.22))
	# Hard guard: keep teal/cyan strictly reserved for checkpoint kilns & Pyrelights!
	if col.g > 0.45 and col.b > 0.45 and col.r < 0.35:
		col = Color(1.0, 0.60, 0.22)
	var energy: float = clampf(float(light_spec.get("energy", 2.2)), 0.8, 3.8)
	var rng_m: float = clampf(float(light_spec.get("range", 20.0)), 8.0, 28.0)

	_ensure_brazier_assets()

	var holder := Node3D.new()
	holder.name = "BiomeAccentLight"
	if btype == "brazier_pillar":
		# Seated flush inside the sculpted stone fire dish at top of brazier_pillar (y = +1.96).
		holder.position = Vector3(0.0, 1.96, 0.0)
	else:
		# Seated flush directly ON TOP OF iron_cage_ring's solid chained central iron plinth (top y = +0.60).
		holder.position = Vector3(0.0, 0.60, 0.0)
	parent.add_child(holder)

	if btype == "iron_cage_ring":
		# Solid dark-iron fire dish resting flush on the cage's central iron plinth.
		var dish := MeshInstance3D.new()
		dish.mesh = _brazier_bowl_mesh
		dish.position = Vector3(0.0, 0.24, 0.0)
		dish.material_override = _brazier_iron_mat
		dish.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(dish)

	# Recessed matte glowing coal bed (kept below LUT clip threshold so it glows warm color, NOT clipped white!).
	var coal := MeshInstance3D.new()
	coal.mesh = _brazier_coal_mesh
	coal.position = Vector3(0.0, 0.32 if btype == "iron_cage_ring" else 0.02, 0.0)
	coal.scale = Vector3(1.15, 0.42, 1.15) if btype == "iron_cage_ring" else Vector3(0.88, 0.36, 0.88)
	coal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cmat := StandardMaterial3D.new()
	cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cmat.albedo_color = Color(col.r * 0.46, col.g * 0.46, col.b * 0.46)
	coal.material_override = cmat
	holder.add_child(coal)

	var omni := OmniLight3D.new()
	omni.light_color = col
	omni.light_energy = energy
	omni.omni_range = rng_m
	omni.omni_attenuation = 1.3
	omni.shadow_enabled = false
	omni.position = Vector3(0.0, 0.95 if btype == "iron_cage_ring" else 0.55, 0.0)
	holder.add_child(omni)

func _ensure_brazier_assets() -> void:
	if _brazier_bowl_mesh != null:
		return
	var dish := CylinderMesh.new()
	dish.top_radius = 1.05
	dish.bottom_radius = 0.72
	dish.height = 0.48
	dish.radial_segments = 8
	dish.rings = 1
	_brazier_bowl_mesh = dish

	var coals := CylinderMesh.new()
	coals.top_radius = 0.72
	coals.bottom_radius = 0.58
	coals.height = 0.38
	coals.radial_segments = 8
	coals.rings = 1
	_brazier_coal_mesh = coals

	var imat := StandardMaterial3D.new()
	imat.albedo_color = Color(0.16, 0.15, 0.14)
	imat.roughness = 1.0
	imat.metallic = 0.0
	_brazier_iron_mat = imat

func _build_block_instance(block_type: String, mat_id: String) -> Node3D:
	var mesh := get_block_mesh(block_type)
	if mesh == null:
		return null
	var shape := get_block_shape(block_type)
	var body := StaticBody3D.new()
	body.name = "Proc_%s" % block_type
	body.set_meta("proc_block", block_type)
	body.collision_layer = 1
	body.collision_mask = 1

	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var use_mat_id := mat_id if mat_id != "" else _default_mat_for(block_type)
	var mat := get_material(use_mat_id)
	if mat != null:
		mi.material_override = mat
	body.add_child(mi)

	if shape != null:
		var col := CollisionShape3D.new()
		col.shape = shape
		body.add_child(col)
	return body

func _default_mat_for(block_type: String) -> String:
	match block_type:
		"basalt_cluster":
			return "basalt_hex"
		"iron_truss", "iron_cage_ring", "fluted_chute":
			return "iron_rivet"
		"timber_balcony", "timber_catwalk":
			return "timber_scaffold"
		"stepped_ziggurat":
			return "carved_sandstone"
		"hollow_obelisk", "ribbed_vault_arch", "brazier_pillar":
			return "sanctum_glyph"
		"twisted_root_arch":
			return "native_bark"
		"fractured_slab":
			return "native_wall_05"
		"spiral_stair_tier":
			return "native_tiles"
		_:
			return "native_wall_04"

func get_block_mesh(block_type: String) -> ArrayMesh:
	if _mesh_cache.has(block_type):
		return _mesh_cache[block_type]
	var mesh: ArrayMesh = null
	match block_type:
		"basalt_cluster":
			mesh = _make_basalt_cluster()
		"iron_truss":
			mesh = _make_iron_truss()
		"iron_cage_ring":
			mesh = _make_iron_cage_ring()
		"timber_balcony":
			mesh = _make_timber_balcony()
		"stepped_ziggurat":
			mesh = _make_stepped_ziggurat()
		"hollow_obelisk":
			mesh = _make_hollow_obelisk()
		"ribbed_vault_arch":
			mesh = _make_ribbed_vault_arch()
		"timber_catwalk":
			mesh = _make_timber_catwalk()
		"fluted_chute":
			mesh = _make_fluted_chute()
		"twisted_root_arch":
			mesh = _make_twisted_root_arch()
		"fractured_slab":
			mesh = _make_fractured_slab()
		"spiral_stair_tier":
			mesh = _make_spiral_stair_tier()
		"brazier_pillar":
			mesh = _make_brazier_pillar()
		_:
			return null
	_mesh_cache[block_type] = mesh
	return mesh

func get_block_shape(block_type: String) -> ConcavePolygonShape3D:
	if _shape_cache.has(block_type):
		return _shape_cache[block_type]
	var mesh := get_block_mesh(block_type)
	if mesh == null:
		return null
	var faces := mesh.get_faces()
	if faces.is_empty():
		return null
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	_shape_cache[block_type] = shape
	return shape

# =============================================================================
# ORGANIC 256x256 SEAMLESS MULTI-OCTAVE PIXEL-ART TEXTURES
# Exact 19-22 texels/m PSX pixelation & non-repetitive weathered tonal variation
# =============================================================================

func _hash_u32(x: int, y: int, seed_v: int) -> float:
	var n := (x * 374761393 + y * 668265263 + seed_v * 1442695041) & 0x7fffffff
	n = (n ^ (n >> 13)) * 1274126177
	n = n ^ (n >> 16)
	return float(n & 0xffff) / 65535.0

func _build_periodic_grid(period: int, seed_v: int) -> PackedFloat32Array:
	var g := PackedFloat32Array()
	g.resize(period * period)
	for y in period:
		var row := y * period
		for x in period:
			g[row + x] = _hash_u32(x, y, seed_v)
	return g

func _sample_periodic(grid: PackedFloat32Array, period: int, fx: float, fy: float) -> float:
	var gx := fx * float(period)
	var gy := fy * float(period)
	var x0 := int(floor(gx))
	var y0 := int(floor(gy))
	var tx := gx - float(x0)
	var ty := gy - float(y0)
	tx = tx * tx * (3.0 - 2.0 * tx)
	ty = ty * ty * (3.0 - 2.0 * ty)
	var mask := period - 1
	var ix0 := x0 & mask
	var iy0 := y0 & mask
	var ix1 := (x0 + 1) & mask
	var iy1 := (y0 + 1) & mask
	var r0 := iy0 * period
	var r1 := iy1 * period
	var a := grid[r0 + ix0] + (grid[r0 + ix1] - grid[r0 + ix0]) * tx
	var b := grid[r1 + ix0] + (grid[r1 + ix1] - grid[r1 + ix0]) * tx
	return a + (b - a) * ty

func _get_custom_texture(tex_id: String) -> ImageTexture:
	if _tex_cache.has(tex_id):
		return _tex_cache[tex_id]

	var seed_base := 17
	match tex_id:
		"basalt_hex": seed_base = 101
		"iron_rivet": seed_base = 211
		"carved_sandstone": seed_base = 307
		"moss_ashlar": seed_base = 409
		"timber_scaffold": seed_base = 503
		_: seed_base = 613

	# Precompute 4 seamless periodic noise octaves (4x4, 8x8, 16x16, 32x32) for organic non-repeating look.
	var g4 := _build_periodic_grid(4, seed_base)
	var g8 := _build_periodic_grid(8, seed_base + 19)
	var g16 := _build_periodic_grid(16, seed_base + 43)
	var g32 := _build_periodic_grid(32, seed_base + 71)
	var gw := _build_periodic_grid(8, seed_base + 97)

	var buf := PackedByteArray()
	buf.resize(TEX_SIZE * TEX_SIZE * 3)
	var inv_sz := 1.0 / float(TEX_SIZE)
	var idx := 0

	for y in TEX_SIZE:
		var fy := float(y) * inv_sz
		for x in TEX_SIZE:
			var fx := float(x) * inv_sz
			var n4 := _sample_periodic(g4, 4, fx, fy)
			var n8 := _sample_periodic(g8, 8, fx, fy)
			var n16 := _sample_periodic(g16, 16, fx, fy)
			var n32 := _sample_periodic(g32, 32, fx, fy)
			var grain := _hash_u32(x, y, seed_base + 131)
			var fbm := n4 * 0.40 + n8 * 0.28 + n16 * 0.18 + n32 * 0.09 + grain * 0.05

			var r := 0.30
			var g := 0.30
			var b := 0.27

			match tex_id:
				"basalt_hex":
					# Dark fractured volcanic basalt with noise-warped vertical rock fissures & dusty ash highlights.
					var warp := (_sample_periodic(gw, 8, fx, fy) - 0.5) * 0.09
					var col_u := fposmod((fx + warp) * 5.0, 1.0)
					var crack := 1.0 if (col_u < 0.055 or col_u > 0.945) else 0.0
					var h_u := fposmod((fy + n8 * 0.14) * 3.0, 1.0)
					var h_crack := 1.0 if (h_u < 0.032 and n16 > 0.35) else 0.0
					var v := 0.18 + fbm * 0.17
					if crack > 0.5 or h_crack > 0.5:
						v *= 0.42
					elif col_u < 0.11:
						v += 0.035
					r = v * 0.98
					g = v * 0.99
					b = v * 1.02

				"iron_rivet":
					# Matte forged dark iron with broad soot patches, subtle plate seams (only 2 per 12m tile), and muted rust.
					var wx := (x + int(n8 * 4.0)) & 255
					var wy := (y + int(n8 * 4.0)) & 255
					var seam := (wx == 0 or wx == 1 or wx == 128 or wy == 0 or wy == 1 or wy == 128)
					var v := 0.17 + fbm * 0.16
					var rust := clampf((n8 * 0.65 + n16 * 0.35 - 0.54) * 2.4, 0.0, 1.0)
					if seam:
						v *= 0.45
					r = v * 1.02 + rust * 0.075
					g = v * 0.94 + rust * 0.032
					b = v * 0.88 + rust * 0.010

				"carved_sandstone":
					# Warm wind-eroded ash sandstone with undulating geological strata & broad weathered patches.
					var strata := sin((fy * 7.0 + n4 * 0.45 + n8 * 0.22) * TAU) * 0.038
					var bed := sin((fy * 19.0 + n16 * 0.3) * TAU) * 0.016
					var v := 0.28 + fbm * 0.19 + strata + bed
					var crack_y := fposmod(fy * 4.0 + n8 * 0.08, 1.0)
					if crack_y < 0.025 and n16 > 0.42:
						v *= 0.62
					r = v * 1.08
					g = v * 0.97
					b = v * 0.77

				"moss_ashlar":
					# Weathered dark catacomb stone with broad organic damp moss patches & sparse irregular fractures.
					var v := 0.20 + fbm * 0.19
					var fx_w := fx + (n8 - 0.5) * 0.06
					var fy_w := fy + (n4 - 0.5) * 0.06
					var fissure := absf(sin(fx_w * 3.0 * TAU) * sin(fy_w * 4.0 * TAU))
					if fissure < 0.035 and n16 > 0.38:
						v *= 0.48
					var moss := clampf((n4 * 0.55 + n8 * 0.30 + n16 * 0.15 - 0.50) * 2.6, 0.0, 1.0)
					r = lerpf(v * 0.98, v * 0.74, moss)
					g = lerpf(v * 0.97, v * 0.96, moss)
					b = lerpf(v * 0.87, v * 0.64, moss)

				"timber_scaffold":
					# Weathered charred rough-hewn timber planks with organic grain (NO repeating horizontal iron straps!).
					var board_v := fposmod(fy * 6.0 + (n4 - 0.5) * 0.05, 1.0)
					var board_id := int(floor(fy * 6.0)) & 7
					var board_tone := _hash_u32(board_id, 7, seed_base) * 0.055
					var wood_grain := _sample_periodic(g16, 16, fx * 0.25, fy * 1.5) * 0.075
					var v := 0.20 + board_tone + fbm * 0.14 + wood_grain
					if board_v < 0.045 or board_v > 0.955:
						v *= 0.42
					elif board_v < 0.10:
						v += 0.025
					r = v * 1.09
					g = v * 0.94
					b = v * 0.75

				_:
					# sanctum_glyph: pale warm-ash dressed cathedral limestone with subtle large-scale weathering.
					var row := int(floor(fy * 4.0))
					var bx := fposmod(fx * 3.0 + float(row % 2) * 0.5, 1.0)
					var by := fposmod(fy * 4.0, 1.0)
					var seam := (bx < 0.022 or by < 0.024) and n16 > 0.22
					var v := 0.29 + fbm * 0.18
					if seam:
						v *= 0.58
					elif bx < 0.05 or by < 0.05:
						v += 0.022
					r = v * 1.03
					g = v * 1.01
					b = v * 0.91

			buf[idx] = clampi(int(r * 255.0), 0, 255)
			buf[idx + 1] = clampi(int(g * 255.0), 0, 255)
			buf[idx + 2] = clampi(int(b * 255.0), 0, 255)
			idx += 3

	var img := Image.create_from_data(TEX_SIZE, TEX_SIZE, false, Image.FORMAT_RGB8, buf)
	var tex := ImageTexture.create_from_image(img)
	_tex_cache[tex_id] = tex
	return tex

# =============================================================================
# LOW-LEVEL OUTWARD-FACING WATERTIGHT MESH PRIMITIVES
# =============================================================================

func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, outward_hint: Vector3) -> void:
	var n := (c - a).cross(b - a)
	if n.length_squared() < 1e-10:
		return
	if n.dot(outward_hint) < 0.0:
		st.add_vertex(a)
		st.add_vertex(c)
		st.add_vertex(b)
	else:
		st.add_vertex(a)
		st.add_vertex(b)
		st.add_vertex(c)

func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, outward_hint: Vector3) -> void:
	_tri(st, a, b, c, outward_hint)
	_tri(st, a, c, d, outward_hint)

func _add_box(st: SurfaceTool, center: Vector3, size: Vector3) -> void:
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var hz := size.z * 0.5
	var p000 := center + Vector3(-hx, -hy, -hz)
	var p100 := center + Vector3(hx, -hy, -hz)
	var p010 := center + Vector3(-hx, hy, -hz)
	var p110 := center + Vector3(hx, hy, -hz)
	var p001 := center + Vector3(-hx, -hy, hz)
	var p101 := center + Vector3(hx, -hy, hz)
	var p011 := center + Vector3(-hx, hy, hz)
	var p111 := center + Vector3(hx, hy, hz)

	_quad(st, p010, p110, p111, p011, Vector3.UP)
	_quad(st, p000, p001, p101, p100, Vector3.DOWN)
	_quad(st, p100, p101, p111, p110, Vector3.RIGHT)
	_quad(st, p000, p010, p011, p001, Vector3.LEFT)
	_quad(st, p001, p011, p111, p101, Vector3.BACK)
	_quad(st, p000, p100, p110, p010, Vector3.FORWARD)

func _add_oriented_box(st: SurfaceTool, center: Vector3, basis: Basis, size: Vector3) -> void:
	var hx := basis.x * (size.x * 0.5)
	var hy := basis.y * (size.y * 0.5)
	var hz := basis.z * (size.z * 0.5)
	var p000 := center - hx - hy - hz
	var p100 := center + hx - hy - hz
	var p010 := center - hx + hy - hz
	var p110 := center + hx + hy - hz
	var p001 := center - hx - hy + hz
	var p101 := center + hx - hy + hz
	var p011 := center - hx + hy + hz
	var p111 := center + hx + hy + hz

	_quad(st, p010, p110, p111, p011, basis.y)
	_quad(st, p000, p001, p101, p100, -basis.y)
	_quad(st, p100, p101, p111, p110, basis.x)
	_quad(st, p000, p010, p011, p001, -basis.x)
	_quad(st, p001, p011, p111, p101, basis.z)
	_quad(st, p000, p100, p110, p010, -basis.z)

func _add_beam(st: SurfaceTool, a: Vector3, b: Vector3, width: float, height: float) -> void:
	var diff := b - a
	var length := diff.length()
	if length < 0.05:
		return
	var x_axis := diff / length
	var ref_up := Vector3.UP if absf(x_axis.dot(Vector3.UP)) < 0.96 else Vector3.FORWARD
	var z_axis := x_axis.cross(ref_up).normalized()
	var y_axis := z_axis.cross(x_axis).normalized()
	var basis := Basis(x_axis, y_axis, z_axis).orthonormalized()
	_add_oriented_box(st, (a + b) * 0.5, basis, Vector3(length, height, width))

func _add_prism(st: SurfaceTool, base_center: Vector3, r_bot: float, r_top: float, height: float, sides: int, yaw_offset: float = 0.0) -> void:
	var top_center := base_center + Vector3(0.0, height, 0.0)
	var bot_pts: Array[Vector3] = []
	var top_pts: Array[Vector3] = []
	for i in sides:
		var a := yaw_offset + TAU * float(i) / float(sides)
		var ca := cos(a)
		var sa := sin(a)
		bot_pts.append(base_center + Vector3(ca * r_bot, 0.0, sa * r_bot))
		top_pts.append(top_center + Vector3(ca * r_top, 0.0, sa * r_top))
	for i in sides:
		var ni := (i + 1) % sides
		var mid_angle := yaw_offset + TAU * (float(i) + 0.5) / float(sides)
		var out_dir := Vector3(cos(mid_angle), 0.0, sin(mid_angle))
		_quad(st, bot_pts[i], top_pts[i], top_pts[ni], bot_pts[ni], out_dir)
		_tri(st, top_center, top_pts[i], top_pts[ni], Vector3.UP)
		_tri(st, base_center, bot_pts[ni], bot_pts[i], Vector3.DOWN)

func _commit_mesh(st: SurfaceTool) -> ArrayMesh:
	st.generate_normals()
	return st.commit()

# =============================================================================
# 13 WATERTIGHT PROCEDURAL ARCHETYPE BLOCKS
# =============================================================================

func _make_basalt_cluster() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_prism(st, Vector3(0.0, -12.0, 0.0), 3.3, 3.0, 12.0, 6, 0.25)
	var ring := [
		[Vector2(3.4, 0.4), 2.3, 10.2],
		[Vector2(1.6, 3.2), 2.1, 8.8],
		[Vector2(-2.2, 2.8), 2.4, 9.6],
		[Vector2(-3.5, -0.5), 2.2, 10.8],
		[Vector2(-1.7, -3.3), 2.0, 8.2],
		[Vector2(2.3, -2.7), 2.5, 9.3],
	]
	for entry in ring:
		var off: Vector2 = entry[0]
		var r: float = float(entry[1])
		var h: float = float(entry[2])
		_add_prism(st, Vector3(off.x, -12.0, off.y), r * 1.08, r * 0.96, h, 6, 0.25)
	return _commit_mesh(st)

func _make_iron_truss() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half_l := 10.0
	var hw := 1.45
	var hh := 1.35
	for sy in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_add_box(st, Vector3(0.0, float(sy) * hh, float(sz) * hw), Vector3(half_l * 2.0, 0.36, 0.36))
	var bays := 5
	var step := (half_l * 2.0) / float(bays)
	for i in range(bays + 1):
		var x := -half_l + float(i) * step
		_add_box(st, Vector3(x, 0.0, -hw), Vector3(0.32, hh * 2.0, 0.32))
		_add_box(st, Vector3(x, 0.0, hw), Vector3(0.32, hh * 2.0, 0.32))
		_add_box(st, Vector3(x, hh, 0.0), Vector3(0.62, 0.26, hw * 2.15))
		_add_box(st, Vector3(x, -hh, 0.0), Vector3(0.36, 0.26, hw * 2.05))
		if i < bays:
			var nx := x + step
			_add_box(st, Vector3((x + nx) * 0.5, hh + 0.08, 0.0), Vector3(step * 0.92, 0.18, hw * 1.45))
			for sz in [-1.0, 1.0]:
				var z: float = float(sz) * hw
				_add_beam(st, Vector3(x, -hh, z), Vector3(nx, hh, z), 0.22, 0.24)
				_add_beam(st, Vector3(x, hh, z), Vector3(nx, -hh, z), 0.22, 0.24)
	return _commit_mesh(st)

func _make_iron_cage_ring() -> ArrayMesh:
	# Octagonal hanging iron cage shaft ring with solid chained central brazier plinth (top at y = +0.60).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := 6.5
	var sides := 8
	for i in sides:
		var a0 := TAU * float(i) / float(sides)
		var a1 := TAU * float(i + 1) / float(sides)
		var p0 := Vector3(cos(a0) * r, 0.0, sin(a0) * r)
		var p1 := Vector3(cos(a1) * r, 0.0, sin(a1) * r)
		_add_beam(st, p0 + Vector3(0.0, 6.6, 0.0), p1 + Vector3(0.0, 6.6, 0.0), 1.35, 0.85)
		_add_beam(st, p0, p1, 1.15, 0.72)
		_add_beam(st, p0 + Vector3(0.0, -6.6, 0.0), p1 + Vector3(0.0, -6.6, 0.0), 1.35, 0.85)
		_add_box(st, p0, Vector3(0.75, 14.0, 0.75))
		if i % 2 == 0:
			_add_beam(st, p0 + Vector3(0.0, -6.4, 0.0), p1 + Vector3(0.0, 6.4, 0.0), 0.36, 0.36)
	# Cross-beams, central brazier plinth (top at y = +0.60), and 4 diagonal hanger chains to the upper ring!
	_add_beam(st, Vector3(-r, 0.0, 0.0), Vector3(r, 0.0, 0.0), 1.1, 0.65)
	_add_beam(st, Vector3(0.0, 0.0, -r), Vector3(0.0, 0.0, r), 1.1, 0.65)
	_add_box(st, Vector3(0.0, 0.15, 0.0), Vector3(2.5, 0.9, 2.5))
	for i in 4:
		var ca := float(i) * (PI * 0.5) + PI * 0.25
		_add_beam(st, Vector3(cos(ca) * 1.1, 0.55, sin(ca) * 1.1), Vector3(cos(ca) * r, 6.5, sin(ca) * r), 0.32, 0.32)
	return _commit_mesh(st)

func _make_timber_balcony() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_box(st, Vector3(0.0, -2.6, 0.3), Vector3(9.8, 6.8, 1.6))
	_add_box(st, Vector3(0.0, -0.55, 6.0), Vector3(9.2, 1.1, 12.0))
	for jx in [-3.8, -1.3, 1.3, 3.8]:
		_add_box(st, Vector3(float(jx), -1.45, 6.4), Vector3(0.65, 0.85, 13.0))
	for sx in [-3.5, 3.5]:
		_add_beam(st, Vector3(float(sx), -6.2, 0.6), Vector3(float(sx), -1.1, 10.6), 0.78, 0.82)
	_add_box(st, Vector3(0.0, 0.32, 11.65), Vector3(9.2, 0.64, 0.7))
	for px in [-4.2, -1.5, 1.5, 4.2]:
		_add_box(st, Vector3(float(px), 0.95, 11.65), Vector3(0.75, 1.4, 0.75))
	for pz in [3.5, 7.6]:
		_add_box(st, Vector3(-4.2, 0.75, float(pz)), Vector3(0.7, 1.2, 0.7))
		_add_box(st, Vector3(4.2, 0.75, float(pz)), Vector3(0.7, 1.2, 0.7))
	return _commit_mesh(st)

func _make_stepped_ziggurat() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_box(st, Vector3(0.0, -6.7, 0.0), Vector3(18.0, 2.6, 18.0))
	_add_box(st, Vector3(0.0, -4.0, 0.0), Vector3(14.2, 2.8, 14.2))
	_add_box(st, Vector3(0.0, -1.3, 0.0), Vector3(10.4, 2.6, 10.4))
	for dir in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		var is_x := absf(dir.x) > 0.5
		for s in 5:
			var sy := -7.2 + float(s) * 1.45
			var dist := 9.2 - float(s) * 0.95
			var sz := Vector3(1.6, 1.45, 3.6) if is_x else Vector3(3.6, 1.45, 1.6)
			_add_box(st, dir * dist + Vector3(0.0, sy, 0.0), sz)
	for cx in [-4.5, 4.5]:
		for cz in [-4.5, 4.5]:
			_add_box(st, Vector3(float(cx), 0.65, float(cz)), Vector3(1.4, 1.3, 1.4))
	return _commit_mesh(st)

func _make_hollow_obelisk() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_prism(st, Vector3(0.0, -18.0, 0.0), 5.0, 4.4, 3.5, 8, PI / 8.0)
	_add_prism(st, Vector3(0.0, -14.5, 0.0), 4.0, 3.1, 9.5, 8, PI / 8.0)
	_add_prism(st, Vector3(0.0, -5.0, 0.0), 4.1, 3.9, 1.8, 8, PI / 8.0)
	_add_prism(st, Vector3(0.0, -3.2, 0.0), 3.0, 2.2, 5.8, 8, PI / 8.0)
	_add_box(st, Vector3(-0.7, 3.4, 0.2), Vector3(2.2, 1.9, 2.6))
	_add_box(st, Vector3(0.9, 2.9, -0.5), Vector3(1.8, 1.0, 2.0))
	for i in 4:
		var a := float(i) * (PI * 0.5)
		var rib_pos := Vector3(cos(a) * 3.5, -8.5, sin(a) * 3.5)
		var basis := Basis(Vector3.UP, -a)
		_add_oriented_box(st, rib_pos, basis, Vector3(1.3, 18.0, 1.0))
	return _commit_mesh(st)

func _make_ribbed_vault_arch() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sz in [-1.0, 1.0]:
		var z: float = float(sz) * 4.5
		_add_box(st, Vector3(0.0, 0.7, z), Vector3(3.4, 1.4, 2.4))
		_add_box(st, Vector3(0.0, 3.4, z), Vector3(2.6, 4.4, 1.8))
		_add_box(st, Vector3(0.0, 5.8, z), Vector3(3.2, 0.75, 2.3))
	var half_pts := [
		Vector3(0.0, 5.9, 4.5),
		Vector3(0.0, 7.6, 3.85),
		Vector3(0.0, 9.0, 2.45),
		Vector3(0.0, 10.1, 0.75),
		Vector3(0.0, 10.5, 0.0),
	]
	for sz in [-1.0, 1.0]:
		var sign_z: float = float(sz)
		for i in range(half_pts.size() - 1):
			var p0: Vector3 = half_pts[i]
			var p1: Vector3 = half_pts[i + 1]
			var a := Vector3(0.0, p0.y, p0.z * sign_z)
			var b := Vector3(0.0, p1.y, p1.z * sign_z)
			_add_beam(st, a, b, 1.45, 2.4)
			_add_beam(st, a + Vector3(0.0, 0.45, 0.0), b + Vector3(0.0, 0.45, 0.0), 0.75, 3.1)
	_add_box(st, Vector3(0.0, 10.55, 0.0), Vector3(3.3, 1.5, 1.6))
	return _commit_mesh(st)

func _make_timber_catwalk() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_box(st, Vector3(0.0, -0.75, -1.85), Vector3(20.0, 0.9, 0.75))
	_add_box(st, Vector3(0.0, -0.75, 1.85), Vector3(20.0, 0.9, 0.75))
	for i in 10:
		var px := -9.0 + float(i) * 2.0
		var y_jit := 0.03 if (i % 2 == 0) else -0.02
		_add_box(st, Vector3(px, -0.22 + y_jit, 0.0), Vector3(1.86, 0.44, 5.2))
	_add_box(st, Vector3(0.0, 0.24, -2.42), Vector3(20.0, 0.48, 0.38))
	_add_box(st, Vector3(0.0, 0.24, 2.42), Vector3(20.0, 0.48, 0.38))
	for px in [-8.5, -2.8, 2.8, 8.5]:
		_add_box(st, Vector3(float(px), 0.85, -2.42), Vector3(0.45, 1.45, 0.45))
		_add_box(st, Vector3(float(px), 0.85, 2.42), Vector3(0.45, 1.45, 0.45))
	return _commit_mesh(st)

func _make_fluted_chute() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_box(st, Vector3(0.0, -0.45, 0.0), Vector3(20.0, 0.9, 4.4))
	for sz in [-1.0, 1.0]:
		var sign_z: float = float(sz)
		var wall_basis := Basis(Vector3.RIGHT, sign_z * 0.42)
		_add_oriented_box(st, Vector3(0.0, 1.05, sign_z * 2.75), wall_basis, Vector3(20.0, 2.9, 0.7))
		_add_box(st, Vector3(0.0, 2.38, sign_z * 3.45), Vector3(20.0, 0.48, 0.72))
	for i in 5:
		var rx := -8.0 + float(i) * 4.0
		_add_box(st, Vector3(rx, -0.85, 0.0), Vector3(0.85, 0.95, 6.2))
		for sz in [-1.0, 1.0]:
			var sign_z: float = float(sz)
			var rbasis := Basis(Vector3.RIGHT, sign_z * 0.42)
			_add_oriented_box(st, Vector3(rx, 1.0, sign_z * 3.18), rbasis, Vector3(0.85, 3.3, 0.85))
	return _commit_mesh(st)

func _make_twisted_root_arch() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var spine := [
		Vector3(-0.6, -3.0, -8.2),
		Vector3(0.4, 1.5, -7.2),
		Vector3(1.1, 5.2, -4.6),
		Vector3(0.3, 7.3, -1.2),
		Vector3(-0.9, 7.1, 2.2),
		Vector3(-0.6, 4.4, 5.4),
		Vector3(0.5, 0.6, 7.5),
		Vector3(0.9, -3.0, 8.2),
	]
	for i in range(spine.size() - 1):
		var a: Vector3 = spine[i]
		var b: Vector3 = spine[i + 1]
		var thick := 2.35 - absf(float(i) - 3.0) * 0.22
		_add_beam(st, a, b, thick, thick * 0.92)
	var braid := [
		Vector3(1.4, -2.5, -7.6),
		Vector3(-0.8, 3.2, -5.2),
		Vector3(-1.3, 6.6, -1.6),
		Vector3(1.2, 6.2, 2.6),
		Vector3(1.5, 2.2, 6.4),
		Vector3(-0.8, -2.5, 7.8),
	]
	for i in range(braid.size() - 1):
		_add_beam(st, braid[i], braid[i + 1], 1.15, 1.1)
	for sz in [-1.0, 1.0]:
		var sign_z: float = float(sz)
		var foot := Vector3(0.0, -0.5, sign_z * 7.8)
		_add_beam(st, foot, foot + Vector3(3.2, -2.8, sign_z * 2.4), 1.25, 1.2)
		_add_beam(st, foot, foot + Vector3(-3.0, -2.8, sign_z * 2.0), 1.2, 1.15)
	return _commit_mesh(st)

func _make_fractured_slab() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_oriented_box(st, Vector3(-2.6, -1.1, -0.6), Basis(Vector3.UP, 0.08), Vector3(8.4, 2.2, 9.2))
	var b2 := Basis(Vector3.FORWARD, -0.14) * Basis(Vector3.UP, -0.18)
	_add_oriented_box(st, Vector3(3.8, -1.45, 0.9), b2, Vector3(5.6, 2.1, 7.6))
	var b3 := Basis(Vector3.RIGHT, 0.22) * Basis(Vector3.UP, 0.32)
	_add_oriented_box(st, Vector3(0.6, -1.9, -4.6), b3, Vector3(5.2, 1.8, 3.8))
	_add_beam(st, Vector3(2.2, -0.8, -1.8), Vector3(9.4, -0.2, -2.6), 0.72, 0.65)
	_add_beam(st, Vector3(3.0, -1.2, 1.4), Vector3(8.8, -2.1, 2.4), 0.68, 0.60)
	_add_beam(st, Vector3(-5.5, -1.0, 2.5), Vector3(-9.6, -1.8, 4.2), 0.66, 0.58)
	return _commit_mesh(st)

func _make_spiral_stair_tier() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 10
	var r_mid := 7.5
	var tread_w := 6.2
	for i in steps:
		var t := (float(i) + 0.5) / float(steps)
		var a := t * (PI * 0.5)
		var sy := -float(i) * 1.05 - 0.85
		var pos := Vector3(cos(a) * r_mid, sy, sin(a) * r_mid)
		var basis := Basis(Vector3.UP, -a)
		_add_oriented_box(st, pos, basis, Vector3(tread_w, 1.85, 2.35))
		var outer_pos := Vector3(cos(a) * (r_mid + tread_w * 0.48), sy + 1.25, sin(a) * (r_mid + tread_w * 0.48))
		_add_oriented_box(st, outer_pos, basis, Vector3(0.75, 1.15, 2.45))
	_add_box(st, Vector3(2.4, -5.6, 2.4), Vector3(4.8, 12.2, 4.8))
	return _commit_mesh(st)

func _make_brazier_pillar() -> ArrayMesh:
	# Physically grounded solid stone brazier pedestal sunk -2.2m below floor (y=0) up to fire dish rim at y=+2.15m.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Deep foundation plinth sunk into the supporting floor so it never floats on uneven terrain
	_add_prism(st, Vector3(0.0, -2.2, 0.0), 1.45, 1.35, 2.55, 8, PI / 8.0)
	# Tapered octagonal pedestal shaft
	_add_prism(st, Vector3(0.0, 0.35, 0.0), 1.05, 0.78, 1.15, 8, PI / 8.0)
	# Flared octagonal stone fire dish cradling the coal bed at y = +1.96
	_add_prism(st, Vector3(0.0, 1.50, 0.0), 0.82, 1.25, 0.52, 8, PI / 8.0)
	# 4 corner stone crenellation prongs framing the recessed fire bowl
	for i in 4:
		var a := float(i) * (PI * 0.5) + PI * 0.25
		var p := Vector3(cos(a) * 0.96, 2.08, sin(a) * 0.96)
		_add_oriented_box(st, p, Basis(Vector3.UP, -a), Vector3(0.32, 0.48, 0.36))
	return _commit_mesh(st)
