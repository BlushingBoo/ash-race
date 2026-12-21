extends RefCounted

# Procedural archetype blocks, biome triplanar materials (custom pixel-art + native textures),
# and tasteful non-teal block accent lights for Ash Race.

const TEX_SIZE := 128

static var _tex_cache: Dictionary = {}
static var _mat_cache: Dictionary = {}
static var _mesh_cache: Dictionary = {}
static var _shape_cache: Dictionary = {}
static var _fixture_mesh: Mesh = null
static var _core_mesh: Mesh = null
static var _fixture_mat: StandardMaterial3D = null

const NATIVE_TEX_SPECS := {
	"native_metal": {"path": "res://Art/Textures/Metal.png", "scale": 0.24, "tint": Color(0.76, 0.75, 0.73), "rough": 0.68, "metal": 0.32},
	"native_wood_mossy": {"path": "res://Art/Textures/Wood_Mossy.png", "scale": 0.24, "tint": Color(0.95, 0.96, 0.92), "rough": 0.90, "metal": 0.0},
	"native_white_plank": {"path": "res://Art/Textures/WhiteWoodPlank_01.png", "scale": 0.26, "tint": Color(0.84, 0.82, 0.78), "rough": 0.86, "metal": 0.0},
	"native_rock_mossy": {"path": "res://Art/Textures/Rock_Mossy_01.png", "scale": 0.18, "tint": Color(0.92, 0.93, 0.89), "rough": 0.94, "metal": 0.0},
	"native_tiles": {"path": "res://Art/Textures/Tiles_01.png", "scale": 0.25, "tint": Color(0.82, 0.81, 0.78), "rough": 0.82, "metal": 0.0},
	"native_bark": {"path": "res://Art/Textures/Bark_01.png", "scale": 0.22, "tint": Color(0.92, 0.89, 0.84), "rough": 0.94, "metal": 0.0},
	"native_gravel": {"path": "res://Art/Textures/Gravel_02.png", "scale": 0.20, "tint": Color(0.88, 0.86, 0.83), "rough": 0.95, "metal": 0.0},
	"native_dirt": {"path": "res://Art/Textures/Dirt_Dried_01.png", "scale": 0.20, "tint": Color(0.94, 0.90, 0.84), "rough": 0.94, "metal": 0.0},
	"native_dungeon_wall": {"path": "res://Art/Textures/Dungeon_Wall_02.png", "scale": 0.22, "tint": Color(1.0, 1.0, 0.98), "rough": 0.92, "metal": 0.0},
	"native_shell": {"path": "res://Art/Textures/Shell_Colorized.png", "scale": 0.24, "tint": Color(0.88, 0.86, 0.82), "rough": 0.86, "metal": 0.0},
	"native_wall_04": {"path": "res://Art/Textures/Wall_04.png", "scale": 0.22, "tint": Color(0.82, 0.81, 0.79), "rough": 0.88, "metal": 0.0},
	"native_carpet": {"path": "res://Art/Textures/Carpet_01.png", "scale": 0.28, "tint": Color(0.84, 0.76, 0.70), "rough": 0.95, "metal": 0.0},
}

const CUSTOM_MAT_SPECS := {
	"basalt_hex": {"scale": 0.19, "rough": 0.92, "metal": 0.06},
	"iron_rivet": {"scale": 0.26, "rough": 0.64, "metal": 0.36},
	"carved_sandstone": {"scale": 0.22, "rough": 0.90, "metal": 0.0},
	"moss_ashlar": {"scale": 0.22, "rough": 0.92, "metal": 0.0},
	"timber_scaffold": {"scale": 0.25, "rough": 0.88, "metal": 0.04},
	"sanctum_glyph": {"scale": 0.22, "rough": 0.82, "metal": 0.02},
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
]

func get_material(mat_id: String) -> StandardMaterial3D:
	if mat_id == "":
		return null
	if _mat_cache.has(mat_id):
		return _mat_cache[mat_id]

	var mat := StandardMaterial3D.new()
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_triplanar_sharpness = 2.0
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

	if CUSTOM_MAT_SPECS.has(mat_id):
		var spec: Dictionary = CUSTOM_MAT_SPECS[mat_id]
		var sc: float = float(spec["scale"])
		mat.albedo_texture = _get_custom_texture(mat_id)
		mat.uv1_scale = Vector3(sc, sc, sc)
		mat.roughness = float(spec["rough"])
		mat.metallic = float(spec["metal"])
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
		mat.roughness = float(spec["rough"])
		mat.metallic = float(spec["metal"])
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

func attach_accent_light(parent: Node3D, light_spec: Dictionary) -> void:
	if parent == null or light_spec.is_empty():
		return
	var col: Color = light_spec.get("color", Color(1.0, 0.64, 0.24))
	# Hard guard: keep teal/cyan strictly reserved for checkpoint kilns & Pyrelights!
	if col.g > 0.45 and col.b > 0.45 and col.r < 0.35:
		col = Color(1.0, 0.64, 0.24)
	var energy: float = clampf(float(light_spec.get("energy", 2.4)), 0.6, 5.0)
	var rng_m: float = clampf(float(light_spec.get("range", 18.0)), 6.0, 32.0)
	var offset: Vector3 = light_spec.get("offset", Vector3(0.0, 1.8, 0.0))

	_ensure_fixture_assets()

	var holder := Node3D.new()
	holder.name = "BiomeAccentLight"
	holder.position = offset
	parent.add_child(holder)

	# Undo parent non-uniform scale on the tiny lamp housing so the lantern/brazier stays crisp.
	var pscale := parent.scale
	var inv := Vector3(
		1.0 / maxf(absf(pscale.x), 0.15),
		1.0 / maxf(absf(pscale.y), 0.15),
		1.0 / maxf(absf(pscale.z), 0.15)
	)
	holder.scale = inv

	var bracket := MeshInstance3D.new()
	bracket.mesh = _fixture_mesh
	bracket.material_override = _fixture_mat
	bracket.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(bracket)

	var core := MeshInstance3D.new()
	core.mesh = _core_mesh
	core.position = Vector3(0.0, 0.22, 0.0)
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cmat := StandardMaterial3D.new()
	cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cmat.albedo_color = Color(minf(col.r * 1.15, 1.0), minf(col.g * 1.15, 1.0), minf(col.b * 1.15, 1.0))
	core.material_override = cmat
	holder.add_child(core)

	var omni := OmniLight3D.new()
	omni.light_color = col
	omni.light_energy = energy
	omni.omni_range = rng_m
	omni.omni_attenuation = 1.25
	omni.shadow_enabled = false
	omni.position = Vector3(0.0, 0.45, 0.0)
	holder.add_child(omni)

func _ensure_fixture_assets() -> void:
	if _fixture_mesh != null:
		return
	var bowl := CylinderMesh.new()
	bowl.top_radius = 0.44
	bowl.bottom_radius = 0.22
	bowl.height = 0.42
	bowl.radial_segments = 6
	bowl.rings = 1
	_fixture_mesh = bowl

	var ember := SphereMesh.new()
	ember.radius = 0.28
	ember.height = 0.46
	ember.radial_segments = 6
	ember.rings = 4
	_core_mesh = ember

	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.18, 0.16, 0.15)
	fmat.roughness = 0.85
	fmat.metallic = 0.35
	_fixture_mat = fmat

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
		"iron_truss", "iron_cage_ring":
			return "iron_rivet"
		"timber_balcony", "timber_catwalk":
			return "timber_scaffold"
		"stepped_ziggurat":
			return "carved_sandstone"
		"hollow_obelisk", "ribbed_vault_arch":
			return "sanctum_glyph"
		"fluted_chute":
			return "native_metal"
		"twisted_root_arch":
			return "native_bark"
		"fractured_slab":
			return "native_dungeon_wall"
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
# DETERMINISTIC 128x128 TILEABLE PIXEL-ART TEXTURES (LUT-calibrated 0.22..0.48)
# =============================================================================

func _hash2(x: int, y: int, seed_v: int) -> float:
	var n := (x * 374761393 + y * 668265263 + seed_v * 1442695041) & 0x7fffffff
	n = (n ^ (n >> 13)) * 1274126177
	n = n ^ (n >> 16)
	return float(n & 0xffff) / 65535.0

func _get_custom_texture(tex_id: String) -> ImageTexture:
	if _tex_cache.has(tex_id):
		return _tex_cache[tex_id]
	var buf := PackedByteArray()
	buf.resize(TEX_SIZE * TEX_SIZE * 3)
	var idx := 0
	for y in TEX_SIZE:
		for x in TEX_SIZE:
			var c: Color
			match tex_id:
				"basalt_hex":
					c = _px_basalt_hex(x, y)
				"iron_rivet":
					c = _px_iron_rivet(x, y)
				"carved_sandstone":
					c = _px_carved_sandstone(x, y)
				"moss_ashlar":
					c = _px_moss_ashlar(x, y)
				"timber_scaffold":
					c = _px_timber_scaffold(x, y)
				_:
					c = _px_sanctum_glyph(x, y)
			buf[idx] = clampi(int(c.r * 255.0), 0, 255)
			buf[idx + 1] = clampi(int(c.g * 255.0), 0, 255)
			buf[idx + 2] = clampi(int(c.b * 255.0), 0, 255)
			idx += 3
	var img := Image.create_from_data(TEX_SIZE, TEX_SIZE, false, Image.FORMAT_RGB8, buf)
	var tex := ImageTexture.create_from_image(img)
	_tex_cache[tex_id] = tex
	return tex

func _px_basalt_hex(x: int, y: int) -> Color:
	# Dark fractured basalt columns with vertical striations & subtle ash-grey fissures.
	var col_w := 16
	var col_id := (x / col_w) % 8
	var local_x := x % col_w
	var y_off := (col_id % 2) * 16
	var local_y := (y + y_off) % 32
	var seam := local_x == 0 or local_x == col_w - 1 or local_y == 0
	var bevel := local_x == 1 or local_y == 1
	var grain := _hash2(x >> 1, y >> 1, 11) * 0.065 + _hash2(x, y >> 2, 17) * 0.045
	var base := 0.21 + float((col_id * 3) % 5) * 0.014 + grain
	if seam:
		base *= 0.45
	elif bevel:
		base += 0.045
	# Occasional pale ash vein
	if ((x * 3 + y) % 41 == 0) and _hash2(x >> 2, y >> 2, 23) > 0.72:
		base += 0.09
	return Color(base * 0.98, base * 0.99, base * 1.03)

func _px_iron_rivet(x: int, y: int) -> Color:
	# Dark riveted iron plates with weld seams & warm oxide rust speckles.
	var px := x % 32
	var py := y % 32
	var plate_id := ((x / 32) * 7 + (y / 32) * 13) % 6
	var seam := px == 0 or py == 0
	var hi := px == 1 or py == 1
	var rx := mini(absi(px - 4), absi(px - 28))
	var ry := mini(absi(py - 4), absi(py - 28))
	var is_rivet := (rx <= 1 and ry <= 1) and ((px <= 6 or px >= 26) and (py <= 6 or py >= 26))
	var n := _hash2(x, y, 31) * 0.06 + _hash2(x >> 2, y >> 2, 37) * 0.05
	var base := 0.22 + float(plate_id) * 0.010 + n
	var rust := 0.0
	if _hash2(x >> 2, y >> 2, 41) > 0.74:
		rust = 0.075
	if seam:
		return Color(0.09, 0.08, 0.08)
	if is_rivet:
		return Color(0.36, 0.33, 0.30)
	if hi:
		base += 0.04
	return Color(base + rust * 1.1, base * 0.92 + rust * 0.42, base * 0.88 + rust * 0.14)

func _px_carved_sandstone(x: int, y: int) -> Color:
	# Warm desert ochre sandstone courses with wind-eroded strata bands.
	var course_h := 16
	var row := y / course_h
	var ly := y % course_h
	var shift := (row % 2) * 16
	var lx := (x + shift) % 32
	var mortar := ly == 0 or lx == 0
	var strata := sin(float(y) * 0.35 + float((x >> 2) % 4) * 0.4) * 0.025
	var speck := _hash2(x, y, 53) * 0.06 + _hash2(x >> 2, y >> 1, 59) * 0.04
	var block_var := _hash2((x + shift) / 32, row, 61) * 0.055
	var v := 0.36 + block_var + strata + speck
	if mortar:
		v *= 0.56
	elif ly == 1:
		v += 0.035
	return Color(v * 1.12, v * 0.96, v * 0.72)

func _px_moss_ashlar(x: int, y: int) -> Color:
	# Ancient weathered catacomb ashlar blocks with damp dark moss along cracks & ledges.
	var row := y / 16
	var ly := y % 16
	var shift := (row % 2) * 12
	var lx := (x + shift) % 24
	var seam := ly == 0 or lx == 0
	var stone_var := _hash2((x + shift) / 24, row, 71) * 0.07
	var n := _hash2(x, y, 73) * 0.055
	var v := 0.25 + stone_var + n
	var moss_noise := _hash2(x >> 2, y >> 2, 79)
	var mossy := (ly <= 2 or seam) and moss_noise > 0.46
	if seam:
		return Color(0.11, 0.14, 0.10) if mossy else Color(0.10, 0.10, 0.09)
	if mossy:
		return Color(0.19 + n * 0.4, 0.28 + n * 0.7, 0.15 + n * 0.3)
	return Color(v * 0.96, v * 0.99, v * 0.89)

func _px_timber_scaffold(x: int, y: int) -> Color:
	# Charred heavy scaffold planks with horizontal wood grain & dark iron binding bands.
	var plank_h := 16
	var plank_id := y / plank_h
	var py := y % plank_h
	var grain := _hash2(x >> 3, y, 83) * 0.06 + _hash2(x, y, 89) * 0.03
	var seam := py == 0
	var is_band := (x % 64) >= 2 and (x % 64) <= 6
	if is_band:
		var bolt := py == 8 and (x % 64) == 4
		return Color(0.34, 0.31, 0.28) if bolt else Color(0.15, 0.14, 0.13)
	var v := 0.24 + float(plank_id % 3) * 0.024 + grain
	if seam:
		v *= 0.42
	elif py == 1:
		v += 0.03
	return Color(v * 1.15, v * 0.94, v * 0.72)

func _px_sanctum_glyph(x: int, y: int) -> Color:
	# Pale bone-ash dressed temple stone with recessed geometric cloister framing borders.
	var bx := x % 32
	var by := y % 32
	var outer := bx == 0 or by == 0
	var inner := ((bx == 4 or bx == 28) and by >= 4 and by <= 28) or ((by == 4 or by == 28) and bx >= 4 and bx <= 28)
	var glyph := ((bx == 16 and by >= 9 and by <= 23) or (by == 16 and bx >= 9 and bx <= 23)) and ((x / 32 + y / 32) % 2 == 0)
	var n := _hash2(x, y, 97) * 0.045 + _hash2(x >> 2, y >> 2, 101) * 0.03
	var tile_v := _hash2(x / 32, y / 32, 103) * 0.04
	var v := 0.41 + tile_v + n
	if outer:
		v *= 0.52
	elif inner or glyph:
		v *= 0.74
	elif bx == 1 or by == 1:
		v += 0.035
	return Color(v * 1.04, v * 1.01, v * 0.91)

# =============================================================================
# LOW-LEVEL OUTWARD-FACING MESH PRIMITIVES
# =============================================================================

func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, outward_hint: Vector3) -> void:
	# Godot 4 SurfaceTool front-face normal is (c - a).cross(b - a). Enforce outward orientation!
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
# 12 BESPOKE PROCEDURAL ARCHETYPE BLOCKS
# =============================================================================

func _make_basalt_cluster() -> ArrayMesh:
	# 7 staggered hexagonal basalt columns with flat climbable tops (center top at y = 0.0, base at y = -12.0).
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
	# Open riveted dark-iron lattice girder along X (-10..+10), top walkable rails at y = +1.5.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half_l := 10.0
	var hw := 1.45
	var hh := 1.35
	# 4 longitudinal main chords
	for sy in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_add_box(st, Vector3(0.0, sy * hh, sz * hw), Vector3(half_l * 2.0, 0.36, 0.36))
	# 6 vertical frames + top catwalk tie-plates + side X-bracing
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
			# Top central walkway runner plank so climbers have clean footing on top of the truss
			_add_box(st, Vector3((x + nx) * 0.5, hh + 0.08, 0.0), Vector3(step * 0.92, 0.18, hw * 1.45))
			# Side diagonal bracing
			for sz in [-1.0, 1.0]:
				var z: float = float(sz) * hw
				_add_beam(st, Vector3(x, -hh, z), Vector3(nx, hh, z), 0.22, 0.24)
				_add_beam(st, Vector3(x, hh, z), Vector3(nx, -hh, z), 0.22, 0.24)
	return _commit_mesh(st)

func _make_iron_cage_ring() -> ArrayMesh:
	# Octagonal hanging iron cage shaft ring (height 14m, y = -7..+7, radius 6.5m).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := 6.5
	var sides := 8
	for i in sides:
		var a0 := TAU * float(i) / float(sides)
		var a1 := TAU * float(i + 1) / float(sides)
		var p0 := Vector3(cos(a0) * r, 0.0, sin(a0) * r)
		var p1 := Vector3(cos(a1) * r, 0.0, sin(a1) * r)
		# Top, middle, and bottom walkable octagonal ring beams
		_add_beam(st, p0 + Vector3(0.0, 6.6, 0.0), p1 + Vector3(0.0, 6.6, 0.0), 1.35, 0.85)
		_add_beam(st, p0, p1, 1.15, 0.72)
		_add_beam(st, p0 + Vector3(0.0, -6.6, 0.0), p1 + Vector3(0.0, -6.6, 0.0), 1.35, 0.85)
		# Vertical corner iron cage stanchions
		_add_box(st, p0, Vector3(0.75, 14.0, 0.75))
		# Diagonal corner brace on alternating faces
		if i % 2 == 0:
			_add_beam(st, p0 + Vector3(0.0, -6.4, 0.0), p1 + Vector3(0.0, 6.4, 0.0), 0.36, 0.36)
	# Two interior perpendicular cross-beams at mid-height + central plinth for optional brazier
	_add_beam(st, Vector3(-r, 0.0, 0.0), Vector3(r, 0.0, 0.0), 1.1, 0.65)
	_add_beam(st, Vector3(0.0, 0.0, -r), Vector3(0.0, 0.0, r), 1.1, 0.65)
	_add_box(st, Vector3(0.0, 0.15, 0.0), Vector3(2.4, 0.9, 2.4))
	return _commit_mesh(st)

func _make_timber_balcony() -> ArrayMesh:
	# Cantilevered strut-braced balcony deck extending along +Z (0..12m), width 9m along X, top flush at y = 0.0.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Wall anchor header plate
	_add_box(st, Vector3(0.0, -2.6, 0.3), Vector3(9.8, 6.8, 1.6))
	# Main thick deck platform (top at y = 0.0)
	_add_box(st, Vector3(0.0, -0.55, 6.0), Vector3(9.2, 1.1, 12.0))
	# 4 longitudinal protruding timber joists beneath the deck
	for jx in [-3.8, -1.3, 1.3, 3.8]:
		_add_box(st, Vector3(jx, -1.45, 6.4), Vector3(0.65, 0.85, 13.0))
	# 2 heavy diagonal under-struts transferring load back to the cliff wall
	for sx in [-3.5, 3.5]:
		_add_beam(st, Vector3(sx, -6.2, 0.6), Vector3(sx, -1.1, 10.6), 0.78, 0.82)
	# Front & side low crenellated parapet posts + front beam curb (easy to hop over, unmistakable balcony silhouette)
	_add_box(st, Vector3(0.0, 0.32, 11.65), Vector3(9.2, 0.64, 0.7))
	for px in [-4.2, -1.5, 1.5, 4.2]:
		_add_box(st, Vector3(px, 0.95, 11.65), Vector3(0.75, 1.4, 0.75))
	for pz in [3.5, 7.6]:
		_add_box(st, Vector3(-4.2, 0.75, pz), Vector3(0.7, 1.2, 0.7))
		_add_box(st, Vector3(4.2, 0.75, pz), Vector3(0.7, 1.2, 0.7))
	return _commit_mesh(st)

func _make_stepped_ziggurat() -> ArrayMesh:
	# 3-tier monumental carved sandstone ziggurat altar plinth (base 18x18 at y=-8.0, top 10x10 at y=0.0).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_box(st, Vector3(0.0, -6.7, 0.0), Vector3(18.0, 2.6, 18.0))
	_add_box(st, Vector3(0.0, -4.0, 0.0), Vector3(14.2, 2.8, 14.2))
	_add_box(st, Vector3(0.0, -1.3, 0.0), Vector3(10.4, 2.6, 10.4))
	# 4 cardinal stepped ceremonial stairways climbing the ziggurat flanks
	for dir in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		var is_x := absf(dir.x) > 0.5
		for s in 5:
			var sy := -7.2 + float(s) * 1.45
			var dist := 9.2 - float(s) * 0.95
			var sz := Vector3(1.6, 1.45, 3.6) if is_x else Vector3(3.6, 1.45, 1.6)
			_add_box(st, dir * dist + Vector3(0.0, sy, 0.0), sz)
	# 4 corner sanctuary pedestals atop the upper rim
	for cx in [-4.5, 4.5]:
		for cz in [-4.5, 4.5]:
			_add_box(st, Vector3(cx, 0.65, cz), Vector3(1.4, 1.3, 1.4))
	return _commit_mesh(st)

func _make_hollow_obelisk() -> ArrayMesh:
	# Tapered fluted octagonal monolith obelisk (base y=-18.0..+4.0) with climbable mid-collar & broken crown.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Heavy stepped plinth base
	_add_prism(st, Vector3(0.0, -18.0, 0.0), 5.0, 4.4, 3.5, 8, PI / 8.0)
	# Lower tapered shaft
	_add_prism(st, Vector3(0.0, -14.5, 0.0), 4.0, 3.1, 9.5, 8, PI / 8.0)
	# Projecting mid-shaft climbable collar ring
	_add_prism(st, Vector3(0.0, -5.0, 0.0), 4.1, 3.9, 1.8, 8, PI / 8.0)
	# Upper tapered shaft
	_add_prism(st, Vector3(0.0, -3.2, 0.0), 3.0, 2.2, 5.8, 8, PI / 8.0)
	# Asymmetric stepped broken crown (flat landing shelf at y = +2.6 + broken fang at +4.4)
	_add_box(st, Vector3(-0.7, 3.4, 0.2), Vector3(2.2, 1.9, 2.6))
	_add_box(st, Vector3(0.9, 2.9, -0.5), Vector3(1.8, 1.0, 2.0))
	# 4 vertical projecting stone buttress ribs along the shaft
	for i in 4:
		var a := float(i) * (PI * 0.5)
		var rib_pos := Vector3(cos(a) * 3.5, -8.5, sin(a) * 3.5)
		var basis := Basis(Vector3.UP, -a)
		_add_oriented_box(st, rib_pos, basis, Vector3(1.3, 18.0, 1.0))
	return _commit_mesh(st)

func _make_ribbed_vault_arch() -> ArrayMesh:
	# Gothic pointed ribbed vault arch spanning along Z (-5..+5), height 10.5m, thickness 3.0m along X.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sz in [-1.0, 1.0]:
		var z: float = float(sz) * 4.5
		# Plinth base + fluted pier + capital block
		_add_box(st, Vector3(0.0, 0.7, z), Vector3(3.4, 1.4, 2.4))
		_add_box(st, Vector3(0.0, 3.4, z), Vector3(2.6, 4.4, 1.8))
		_add_box(st, Vector3(0.0, 5.8, z), Vector3(3.2, 0.75, 2.3))
	# Pointed arch voussoir ribs rising from z = ±4.5, y = 6.0 to keystone crown (0, 10.4)
	var half_pts := [
		Vector3(0.0, 5.9, 4.5),
		Vector3(0.0, 7.6, 3.85),
		Vector3(0.0, 9.0, 2.45),
		Vector3(0.0, 10.1, 0.75),
		Vector3(0.0, 10.5, 0.0),
	]
	for sz in [-1.0, 1.0]:
		for i in range(half_pts.size() - 1):
			var p0: Vector3 = half_pts[i]
			var p1: Vector3 = half_pts[i + 1]
			var a := Vector3(0.0, p0.y, p0.z * sz)
			var b := Vector3(0.0, p1.y, p1.z * sz)
			_add_beam(st, a, b, 1.45, 2.4)
			# Projecting outer Gothic rib molding
			_add_beam(st, a + Vector3(0.0, 0.45, 0.0), b + Vector3(0.0, 0.45, 0.0), 0.75, 3.1)
	# Heavy sculpted keystone crown
	_add_box(st, Vector3(0.0, 10.55, 0.0), Vector3(3.3, 1.5, 1.6))
	return _commit_mesh(st)

func _make_timber_catwalk() -> ArrayMesh:
	# Planked scaffolding walkway along X (-10..+10), width 5.2m along Z, top flush at y = 0.0.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Twin heavy longitudinal stringers underneath
	_add_box(st, Vector3(0.0, -0.75, -1.85), Vector3(20.0, 0.9, 0.75))
	_add_box(st, Vector3(0.0, -0.75, 1.85), Vector3(20.0, 0.9, 0.75))
	# 10 chunky transverse walkway planks with subtle relief
	for i in 10:
		var px := -9.0 + float(i) * 2.0
		var y_jit := 0.03 if (i % 2 == 0) else -0.02
		_add_box(st, Vector3(px, -0.22 + y_jit, 0.0), Vector3(1.86, 0.44, 5.2))
	# Raised side safety curbs & periodic scaffold posts
	_add_box(st, Vector3(0.0, 0.24, -2.42), Vector3(20.0, 0.48, 0.38))
	_add_box(st, Vector3(0.0, 0.24, 2.42), Vector3(20.0, 0.48, 0.38))
	for px in [-8.5, -2.8, 2.8, 8.5]:
		_add_box(st, Vector3(px, 0.85, -2.42), Vector3(0.45, 1.45, 0.45))
		_add_box(st, Vector3(px, 0.85, 2.42), Vector3(0.45, 1.45, 0.45))
	return _commit_mesh(st)

func _make_fluted_chute() -> ArrayMesh:
	# Ribbed iron-and-stone U-trough slide chute along X (-10..+10), inner floor at y = 0.0, flared walls to y = +2.4.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Solid bottom trough floor
	_add_box(st, Vector3(0.0, -0.45, 0.0), Vector3(20.0, 0.9, 4.4))
	# Flared left & right angled chute walls
	for sz in [-1.0, 1.0]:
		var wall_basis := Basis(Vector3.RIGHT, sz * 0.42)
		_add_oriented_box(st, Vector3(0.0, 1.05, sz * 2.75), wall_basis, Vector3(20.0, 2.9, 0.7))
		# Top rolled lip rail
		_add_box(st, Vector3(0.0, 2.38, sz * 3.45), Vector3(20.0, 0.48, 0.72))
	# 5 heavy external structural hoop ribs gripping the U-trough
	for i in 5:
		var rx := -8.0 + float(i) * 4.0
		_add_box(st, Vector3(rx, -0.85, 0.0), Vector3(0.85, 0.95, 6.2))
		for sz in [-1.0, 1.0]:
			var rbasis := Basis(Vector3.RIGHT, sz * 0.42)
			_add_oriented_box(st, Vector3(rx, 1.0, sz * 3.18), rbasis, Vector3(0.85, 3.3, 0.85))
	return _commit_mesh(st)

func _make_twisted_root_arch() -> ArrayMesh:
	# Low-poly faceted organic gnarled bark arch spanning along Z (-8..+8), rising to y = +7.5.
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
	# Secondary twisting root tendril braiding over the main arch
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
	# Splayed gripping root claws anchoring both feet
	for sz in [-1.0, 1.0]:
		var foot := Vector3(0.0, -0.5, sz * 7.8)
		_add_beam(st, foot, foot + Vector3(3.2, -2.8, sz * 2.4), 1.25, 1.2)
		_add_beam(st, foot, foot + Vector3(-3.0, -2.8, sz * 2.0), 1.2, 1.15)
	return _commit_mesh(st)

func _make_fractured_slab() -> ArrayMesh:
	# Cracked jagged masonry ruin slab (14x2.4x11m, top near y=0) split into 3 offset chunks + exposed beam stubs.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Main largest jagged chunk
	_add_oriented_box(st, Vector3(-2.6, -1.1, -0.6), Basis(Vector3.UP, 0.08), Vector3(8.4, 2.2, 9.2))
	# Secondary sheared chunk tilted slightly across a fissure crack
	var b2 := Basis(Vector3.FORWARD, -0.14) * Basis(Vector3.UP, -0.18)
	_add_oriented_box(st, Vector3(3.8, -1.45, 0.9), b2, Vector3(5.6, 2.1, 7.6))
	# Lower broken tooth wedge
	var b3 := Basis(Vector3.RIGHT, 0.22) * Basis(Vector3.UP, 0.32)
	_add_oriented_box(st, Vector3(0.6, -1.9, -4.6), b3, Vector3(5.2, 1.8, 3.8))
	# 3 protruding splintered girder stubs jutting out from the sheared edge
	_add_beam(st, Vector3(2.2, -0.8, -1.8), Vector3(9.4, -0.2, -2.6), 0.72, 0.65)
	_add_beam(st, Vector3(3.0, -1.2, 1.4), Vector3(8.8, -2.1, 2.4), 0.68, 0.60)
	_add_beam(st, Vector3(-5.5, -1.0, 2.5), Vector3(-9.6, -1.8, 4.2), 0.66, 0.58)
	return _commit_mesh(st)

func _make_spiral_stair_tier() -> ArrayMesh:
	# Quarter-turn (90 deg) stepped stone stairwell wrapping around (0,0,0) from angle 0 (y=0) to PI/2 (y=-10.5).
	# Inner radius 4.5m, outer radius 10.5m, 10 chunky climbable steps + outer stepped parapet curb.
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
		# Chunky overlapping masonry step tread (deep enough so steps form a solid flight with zero gaps)
		_add_oriented_box(st, pos, basis, Vector3(tread_w, 1.85, 2.35))
		# Outer stepped stone parapet curb
		var outer_pos := Vector3(cos(a) * (r_mid + tread_w * 0.48), sy + 1.25, sin(a) * (r_mid + tread_w * 0.48))
		_add_oriented_box(st, outer_pos, basis, Vector3(0.75, 1.15, 2.45))
	# Inner corner newel pier anchoring the quarter-turn
	_add_box(st, Vector3(2.4, -5.6, 2.4), Vector3(4.8, 12.2, 4.8))
	return _commit_mesh(st)
