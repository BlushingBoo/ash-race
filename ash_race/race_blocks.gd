extends RefCounted

# Watertight procedural archetype blocks & grounded non-teal braziers using strictly
# Idols of Ash's canonical native campaign textures (Wall_04, Wall_05, Wood_Colorized)
# at exact native triplanar scale (0.07), TEXTURE_FILTER_NEAREST, roughness=1.0, spec=0.0
# so every surface shares the game's signature high-frequency pixel noise in motion.

static var _mat_cache: Dictionary = {}
static var _mesh_cache: Dictionary = {}
static var _shape_cache: Dictionary = {}
static var _brazier_bowl_mesh: Mesh = null
static var _brazier_coal_mesh: Mesh = null
static var _brazier_iron_mat: Material = null
static var _dark_iron_shader: Shader = null
static var _walkable_sand_shader: Shader = null
static var _shrub_mesh_shader: Shader = null
static var _shrub_sprite_shader: Shader = null
static var _biome_shell_shader: Shader = null
static var _biome_shell_textures: Dictionary = {}
var _biome_shell_mat: ShaderMaterial = null

# Per-biome wall & inner-spike weathering styles:
# - dark: gentle linear value multiplier (0.56..0.98) calibrated to stay in the same brightness
#   family as inner level geometry (Rock_01.tres ~0.15 lin, Wall_04.tres ~0.14-0.16 lin)
# - tint: clean subtle hue tint echoing the biome's dominant material palette
# - w: [w_dark_rock (Wall_05), w_sandstone (Dirt_Dried_01), w_moss (Rock_Mossy_01), w_dungeon (reserved 0.0: never paint repeating bricks onto natural cavern outer walls)]
const BIOME_WALL_STYLES := {
	"sanctum_cloister": {"dark": 0.90, "tint": Color(0.94, 0.94, 1.00), "w": [0.36, 0.00, 0.00, 0.00]},
	"outer_abyss": {"dark": 0.72, "tint": Color(0.94, 0.86, 0.86), "w": [0.58, 0.00, 0.00, 0.00]},
	"central_monolith": {"dark": 0.70, "tint": Color(0.90, 0.86, 0.98), "w": [0.56, 0.00, 0.00, 0.00]},
	"shattered_collapse": {"dark": 0.84, "tint": Color(0.98, 0.92, 0.88), "w": [0.54, 0.14, 0.00, 0.00]},
	"root_labyrinth": {"dark": 0.82, "tint": Color(0.86, 0.97, 0.84), "w": [0.00, 0.00, 0.72, 0.00]},
	"spire_chasm": {"dark": 0.70, "tint": Color(0.95, 0.86, 0.88), "w": [0.60, 0.00, 0.00, 0.00]},
	"void_chasm": {"dark": 0.58, "tint": Color(0.84, 0.86, 0.98), "w": [0.64, 0.00, 0.00, 0.00]},
	"cantilever_shelves": {"dark": 0.92, "tint": Color(0.99, 0.95, 0.90), "w": [0.24, 0.24, 0.00, 0.00]},
	"split_canyon": {"dark": 0.84, "tint": Color(0.96, 0.90, 0.94), "w": [0.44, 0.10, 0.00, 0.00]},
	"sunken_warren": {"dark": 0.74, "tint": Color(0.94, 0.88, 0.90), "w": [0.48, 0.00, 0.18, 0.00]},
	"balcony_chasm": {"dark": 0.90, "tint": Color(0.97, 0.92, 0.93), "w": [0.34, 0.12, 0.00, 0.00]},
	"bar_spike_abyss": {"dark": 0.56, "tint": Color(0.92, 0.80, 0.82), "w": [0.72, 0.00, 0.00, 0.00]},
	"ash_dunes": {"dark": 0.96, "tint": Color(1.00, 0.94, 0.84), "w": [0.06, 0.38, 0.00, 0.00]},
	"buried_sand_shrine": {"dark": 0.92, "tint": Color(0.98, 0.90, 0.82), "w": [0.16, 0.34, 0.00, 0.00]},
	"twin_rim_canyon": {"dark": 0.86, "tint": Color(0.89, 0.97, 0.89), "w": [0.12, 0.00, 0.58, 0.00]},
	"spindle_catwalks": {"dark": 0.78, "tint": Color(0.88, 0.91, 0.98), "w": [0.54, 0.00, 0.00, 0.00]},
	"obelisk_cloister_ring": {"dark": 0.82, "tint": Color(0.91, 0.88, 0.98), "w": [0.46, 0.00, 0.10, 0.00]},
	"glacier_slide": {"dark": 0.82, "tint": Color(0.86, 0.93, 1.00), "w": [0.54, 0.00, 0.00, 0.00]},
	"corkscrew_descent": {"dark": 0.80, "tint": Color(0.95, 0.89, 0.95), "w": [0.48, 0.00, 0.00, 0.00]},
	"overhang_traverse": {"dark": 0.72, "tint": Color(0.86, 0.91, 0.98), "w": [0.60, 0.00, 0.00, 0.00]},
	"hallway_chimney": {"dark": 0.76, "tint": Color(0.91, 0.92, 0.97), "w": [0.50, 0.00, 0.00, 0.00]},
	"stairwell_gauntlet": {"dark": 0.82, "tint": Color(0.93, 0.91, 0.96), "w": [0.44, 0.00, 0.00, 0.00]},
	"chute_funnel": {"dark": 0.64, "tint": Color(0.93, 0.84, 0.86), "w": [0.66, 0.00, 0.00, 0.00]},
}

# Exact canonical campaign material resources directly from idols_of_ash.pck:
# - Wall_04.tres: metallic=0.50, detail_enabled=true (MUL Shell_Colorized @ uv2=0.02), world triplanar @ 0.07
# - Rock_02.tres: metallic=0.34, detail_enabled=true (MUL Wall_05 @ uv2), world triplanar @ 0.07
# - Wood_01.tres: native Roots.glb bark/wood material @ 0.375
const NATIVE_MAT_SPECS := {
	"wall_04": {"res": "res://Art/Textures/Wall_04.tres"},
	"wall_05": {"res": "res://Art/Textures/Rock_02.tres"},
	"wall_05_dark": {"res": "res://Art/Textures/Rock_02.tres", "tint": Color(0.42, 0.42, 0.43)},
	"roots_wood": {"res": "res://Art/Textures/Wood_01.tres", "world_triplanar": true},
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
	"core_spike",
	"core_cone_top",
	"core_shaft",
	"core_cone_bot",
]

# Shared 10-sided faceted vertex radii for proc:core_spike so race_gen.gd computes exact inner-wall attachment points.
const CORE_SPIKE_VM := [1.04, 0.94, 1.07, 0.96, 1.03, 0.93, 1.06, 0.95, 1.02, 0.97]
const CORE_SPIKE_TOP_SHOULDER := 0.18
const CORE_SPIKE_BOT_SHOULDER := -0.22

func configure_biome_shell(biome_zones: Array, top_y: float, bottom_y: float) -> ShaderMaterial:
	# Builds one smooth world-Y biome-blended ShaderMaterial shared by ALL outer cavern wall slabs
	# AND inner center spikes, masking native campaign secondary textures + organic darkness veils
	# seamlessly across biome boundaries with zero horizontal seams!
	var lut_w := 256
	var span := maxf(1.0, top_y - bottom_y)
	var default_style := {"dark": 0.94, "tint": Color(0.96, 0.96, 0.98), "w": [0.0, 0.0, 0.0, 0.0]}

	var raw_row0: Array[Color] = []
	var raw_row1: Array[Color] = []
	raw_row0.resize(lut_w)
	raw_row1.resize(lut_w)

	for i in lut_w:
		var u := float(i) / float(lut_w - 1)
		var world_y := top_y - u * span
		var depth := maxf(0.0, -world_y)
		var st: Dictionary = default_style
		for bz in biome_zones:
			var d0 := float(bz.get("start_depth", 0.0))
			var d1 := float(bz.get("end_depth", 0.0))
			if depth >= d0 and depth < d1:
				st = BIOME_WALL_STYLES.get(String(bz.get("biome", "")), default_style)
				break
			elif depth >= d1:
				st = BIOME_WALL_STYLES.get(String(bz.get("biome", "")), default_style)
		var tint: Color = st["tint"]
		var dark_m: float = clampf(float(st["dark"]), 0.52, 1.00)
		var w: Array = st["w"]
		raw_row0[i] = Color(tint.r, tint.g, tint.b, dark_m)
		raw_row1[i] = Color(float(w[0]), float(w[1]), float(w[2]), float(w[3]))

	# Smooth ~55m cross-fade across biome transitions so outer walls & multi-biome spikes morph organically!
	var blur_rad := clampi(int(round((55.0 / span) * float(lut_w) * 0.5)), 2, 12)
	var img := Image.create(lut_w, 2, false, Image.FORMAT_RGBAF)
	for i in lut_w:
		var acc0 := Color(0.0, 0.0, 0.0, 0.0)
		var acc1 := Color(0.0, 0.0, 0.0, 0.0)
		var w_sum := 0.0
		for k in range(-blur_rad, blur_rad + 1):
			var idx := clampi(i + k, 0, lut_w - 1)
			var kw := 1.0 - (absf(float(k)) / float(blur_rad + 1))
			acc0 += raw_row0[idx] * kw
			acc1 += raw_row1[idx] * kw
			w_sum += kw
		img.set_pixel(i, 0, acc0 / maxf(0.0001, w_sum))
		img.set_pixel(i, 1, acc1 / maxf(0.0001, w_sum))
	var lut_tex := ImageTexture.create_from_image(img)

	_ensure_biome_shell_resources()
	var smat := ShaderMaterial.new()
	smat.shader = _biome_shell_shader
	smat.set_shader_parameter("biome_lut", lut_tex)
	smat.set_shader_parameter("top_y", top_y)
	smat.set_shader_parameter("inv_span", 1.0 / span)
	for key in ["tex_base", "tex_detail", "tex_dark_rock", "tex_sand", "tex_moss", "tex_dungeon"]:
		if _biome_shell_textures.get(key) != null:
			smat.set_shader_parameter(key, _biome_shell_textures[key])
	_biome_shell_mat = smat
	return smat

func _ensure_biome_shell_resources() -> void:
	if _biome_shell_textures.is_empty():
		var tex_paths := {
			"tex_base": "res://Art/Textures/Wall_04.png",
			"tex_detail": "res://Art/Textures/Shell_Colorized.png",
			"tex_dark_rock": "res://Art/Textures/Wall_05.png",
			"tex_sand": "res://Art/Textures/Dirt_Dried_01.png",
			"tex_sand_floor": "res://Art/Textures/Sand_Colorized.png",
			"tex_shrub": "res://Art/Textures/Shrub_01.png",
			"tex_moss": "res://Art/Textures/Rock_Mossy_01.png",
			"tex_dungeon": "res://Art/Textures/Dungeon_Wall_04.png",
		}
		for k in tex_paths.keys():
			var p: String = tex_paths[k]
			_biome_shell_textures[k] = load(p) if ResourceLoader.exists(p) else null
	if _biome_shell_shader == null:
		var sh := Shader.new()
		sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex_base : source_color, filter_nearest, repeat_enable;
uniform sampler2D tex_detail : source_color, filter_nearest, repeat_enable;
uniform sampler2D tex_dark_rock : source_color, filter_nearest, repeat_enable;
uniform sampler2D tex_sand : source_color, filter_nearest, repeat_enable;
uniform sampler2D tex_moss : source_color, filter_nearest, repeat_enable;
uniform sampler2D tex_dungeon : source_color, filter_nearest, repeat_enable;
uniform sampler2D biome_lut : filter_linear, repeat_disable;
uniform float top_y = 64.0;
uniform float inv_span = 0.0004;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

vec3 triplanar_rot_rgb(sampler2D t, vec3 p, vec3 w, mat2 rot, vec2 jit) {
	return textureLod(t, rot * p.zy + jit, 0.0).rgb * w.x
		 + textureLod(t, rot * p.xz + jit, 0.0).rgb * w.y
		 + textureLod(t, rot * p.xy + jit, 0.0).rgb * w.z;
}

float hash31(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

float vnoise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	float n000 = hash31(i + vec3(0.0, 0.0, 0.0));
	float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash31(i + vec3(1.0, 1.0, 1.0));
	float nx00 = mix(n000, n100, u.x);
	float nx10 = mix(n010, n110, u.x);
	float nx01 = mix(n001, n101, u.x);
	float nx11 = mix(n011, n111, u.x);
	return mix(mix(nx00, nx10, u.y), mix(nx01, nx11, u.y), u.z);
}

float fbm3(vec3 p) {
	float v = 0.0;
	v += 0.56 * vnoise3(p);
	v += 0.29 * vnoise3(p * 2.07 + vec3(19.1, 7.3, 31.7));
	v += 0.15 * vnoise3(p * 4.21 + vec3(5.7, 43.9, 13.3));
	return v;
}

void fragment() {
	// Ultra-sharp dominant-axis triplanar with a tiny axis bias so even exact 45-degree 12-gon facets
	// commit cleanly to one projection axis instead of 50/50 averaging — preserving raw mip-0 single-texel
	// nearest-neighbor pixel crawling identical to native Wall_04.tres / Rock_02.tres.
	vec3 an = abs(normalize(v_world_nrm)) + vec3(0.004, 0.002, 0.0);
	an /= max(max(an.x, an.y), max(an.z, 0.0001));
	vec3 w = pow(an, vec3(32.0));
	w /= dot(w, vec3(1.0));

	// True non-repeating 3D domain-warped FBM for organic rock strata & discrete per-cell UV jitter
	// (breaks up wallpaper tiling WITHOUT averaging two textures together, keeping 100% raw pixel crawl!).
	vec3 warp = vec3(
		vnoise3(v_world_pos * 0.011 + vec3(11.4, 3.2, 27.8)),
		vnoise3(v_world_pos * 0.011 + vec3(41.7, 19.5, 6.1)),
		vnoise3(v_world_pos * 0.011 + vec3(23.2, 53.1, 14.9))
	) * 1.45;
	float macro_n = fbm3(v_world_pos * vec3(0.014, 0.019, 0.014) + warp);
	float detail_n = fbm3(v_world_pos * 0.041 + warp * 0.6 + vec3(7.1, 13.7, 29.3));
	float patch_n = macro_n * 0.72 + detail_n * 0.28;

	vec3 cell_id = floor(v_world_pos * 0.052 + warp * 1.35);
	vec2 uv_jit = vec2(
		hash31(cell_id),
		hash31(cell_id + vec3(17.3, 5.1, 9.7))
	);
	float cell_ang = hash31(cell_id + vec3(71.3, 19.7, 43.1)) * 6.2831853;
	float cs = cos(cell_ang);
	float sn = sin(cell_ang);
	mat2 cell_rot = mat2(vec2(cs, -sn), vec2(sn, cs));

	vec3 p_main = v_world_pos * 0.07;
	vec3 p_det = v_world_pos * 0.055;

	vec3 base_c = triplanar_rot_rgb(tex_base, p_main, w, cell_rot, uv_jit);
	vec3 det_c = triplanar_rot_rgb(tex_detail, p_det, w, cell_rot, uv_jit * 0.5);

	float u = clamp((top_y - v_world_pos.y) * inv_span, 0.0, 1.0);
	vec4 row0 = texture(biome_lut, vec2(u, 0.25));
	vec4 row1 = texture(biome_lut, vec2(u, 0.75));
	vec3 biome_tint = row0.rgb;
	float dark_mul = clamp(row0.a, 0.52, 1.00);

	// High-contrast native SUB detail weathering matching Wall_04.tres (full single-texel dynamic range!).
	vec3 wall_col = max(base_c * 0.62 - det_c * 0.44, base_c * 0.08);

	float w_sum = row1.r + row1.g + row1.b + row1.a;
	if (w_sum > 0.005) {
		// Pick ONE crisp secondary rock texture per organic warped patch (no multi-texture averaging blur
		// and no repeating brick wallpaper!), keeping >92% of pixels pure single-sample nearest texels.
		float sel = clamp(detail_n, 0.0, 0.999) * w_sum;
		vec3 sec_raw = base_c * 0.62;
		if (sel < row1.r) {
			sec_raw = triplanar_rot_rgb(tex_dark_rock, p_main, w, cell_rot, uv_jit) * 0.46;
		} else if (sel < row1.r + row1.g) {
			sec_raw = triplanar_rot_rgb(tex_sand, v_world_pos * 0.068, w, cell_rot, uv_jit) * 0.88;
		} else if (sel < row1.r + row1.g + row1.b) {
			sec_raw = triplanar_rot_rgb(tex_moss, p_main, w, cell_rot, uv_jit) * 0.74;
		} else {
			sec_raw = triplanar_rot_rgb(tex_dark_rock, p_main * 1.12, w, cell_rot, uv_jit) * 0.52;
		}
		vec3 sec_col = max(sec_raw - det_c * 0.40, sec_raw * 0.12);
		float thresh = 1.0 - clamp(w_sum, 0.0, 0.78);
		float sec_mask = smoothstep(thresh - 0.045, thresh + 0.045, patch_n);
		wall_col = mix(wall_col, sec_col, sec_mask);
	}

	float organic_dark = clamp(dark_mul * mix(0.84, 1.06, smoothstep(0.28, 0.72, patch_n)), 0.44, 1.02);
	ALBEDO = wall_col * biome_tint * organic_dark;
	ROUGHNESS = 1.0;
	METALLIC = 0.46;
	SPECULAR = 0.0;
}
"""
		_biome_shell_shader = sh

func _get_dark_iron_material() -> ShaderMaterial:
	_ensure_biome_shell_resources()
	if _dark_iron_shader == null:
		var sh := Shader.new()
		sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex_iron : source_color, filter_nearest, repeat_enable;
uniform sampler2D tex_grit : source_color, filter_nearest, repeat_enable;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

vec3 tri_nearest(sampler2D t, vec3 p, vec3 w) {
	return textureLod(t, p.zy, 0.0).rgb * w.x
		 + textureLod(t, p.xz, 0.0).rgb * w.y
		 + textureLod(t, p.xy, 0.0).rgb * w.z;
}

void fragment() {
	// Dominant-axis mip-0 nearest sampling preserves crisp high-contrast pixel crawl on dark iron
	// U-chutes, lattice trusses, and cages without StandardMaterial3D's SUB black-crush.
	vec3 an = abs(normalize(v_world_nrm)) + vec3(0.004, 0.002, 0.0);
	an /= max(max(an.x, an.y), max(an.z, 0.0001));
	vec3 w = pow(an, vec3(32.0));
	w /= dot(w, vec3(1.0));

	vec3 base_c = tri_nearest(tex_iron, v_world_pos * 0.11, w);
	vec3 grit_c = tri_nearest(tex_grit, v_world_pos * 0.055, w);

	// Steepened iron contrast + proportionally scaled SUB keeps the dark charcoal-iron look
	// (~2.5x darker than Wall_04) with ~54% texel-to-texel contrast so metal beams & U-chutes crawl vividly.
	vec3 iron_hi = pow(max(base_c, vec3(0.0)), vec3(1.55));
	vec3 dark_iron = max(iron_hi * 0.24 - grit_c * 0.14, iron_hi * 0.015);
	ALBEDO = dark_iron * vec3(0.92, 0.94, 0.98);
	ROUGHNESS = 1.0;
	METALLIC = 0.42;
	SPECULAR = 0.0;
}
"""
		_dark_iron_shader = sh
	var smat := ShaderMaterial.new()
	smat.shader = _dark_iron_shader
	if _biome_shell_textures.get("tex_dark_rock") != null:
		smat.set_shader_parameter("tex_iron", _biome_shell_textures["tex_dark_rock"])
	if _biome_shell_textures.get("tex_detail") != null:
		smat.set_shader_parameter("tex_grit", _biome_shell_textures["tex_detail"])
	return smat

func get_walkable_sand_material() -> ShaderMaterial:
	if _mat_cache.has("_walkable_sand"):
		return _mat_cache["_walkable_sand"]
	_ensure_biome_shell_resources()
	if _walkable_sand_shader == null:
		var sh := Shader.new()
		sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex_sand : source_color, filter_nearest, repeat_enable;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	// Explicit mip-0 nearest world-triplanar at native Sand_Shelf density (0.24 tiles/m) so walkable
	// sand keeps crisp high-frequency pixel crawl and NEVER blurs out to low mips at grazing angles.
	vec3 an = abs(normalize(v_world_nrm)) + vec3(0.004, 0.002, 0.0);
	an /= max(max(an.x, an.y), max(an.z, 0.0001));
	vec3 w = pow(an, vec3(32.0));
	w /= dot(w, vec3(1.0));
	vec3 p = v_world_pos * 0.24;
	vec3 c = textureLod(tex_sand, p.zy, 0.0).rgb * w.x
		   + textureLod(tex_sand, p.xz, 0.0).rgb * w.y
		   + textureLod(tex_sand, p.xy, 0.0).rgb * w.z;
	ALBEDO = c * 0.90;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
"""
		_walkable_sand_shader = sh
	var smat := ShaderMaterial.new()
	smat.shader = _walkable_sand_shader
	if _biome_shell_textures.get("tex_sand_floor") != null:
		smat.set_shader_parameter("tex_sand", _biome_shell_textures["tex_sand_floor"])
	_mat_cache["_walkable_sand"] = smat
	return smat

func get_shrub_material(is_billboard: bool) -> ShaderMaterial:
	var key := "_shrub_sprite" if is_billboard else "_shrub_mesh"
	if _mat_cache.has(key):
		return _mat_cache[key]
	_ensure_biome_shell_resources()
	if is_billboard and _shrub_sprite_shader == null:
		var sh_s := Shader.new()
		sh_s.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex_shrub : source_color, filter_nearest, repeat_disable;

varying vec3 v_up_view;

void vertex() {
	vec3 scale_v = vec3(
		length(MODEL_MATRIX[0].xyz),
		length(MODEL_MATRIX[1].xyz),
		length(MODEL_MATRIX[2].xyz)
	);
	vec3 right_w = normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz));
	vec3 fwd_w = normalize(cross(right_w, vec3(0.0, 1.0, 0.0)));
	mat4 bb = mat4(
		vec4(right_w * scale_v.x, 0.0),
		vec4(0.0, scale_v.y, 0.0, 0.0),
		vec4(fwd_w * scale_v.z, 0.0),
		MODEL_MATRIX[3]
	);
	MODELVIEW_MATRIX = VIEW_MATRIX * bb;
	v_up_view = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}

void fragment() {
	vec4 tex = textureLod(tex_shrub, UV, 0.0);
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	// Upward-biased hemispherical normal + subtle metallic diffuse damping keeps bushes
	// legible and naturally shaded instead of blowing out under the player's lantern.
	NORMAL = normalize(mix(NORMAL, normalize(v_up_view), 0.62));
	ALBEDO = tex.rgb * vec3(0.76, 0.75, 0.72);
	ROUGHNESS = 1.0;
	METALLIC = 0.25;
	SPECULAR = 0.0;
}
"""
		_shrub_sprite_shader = sh_s
	elif not is_billboard and _shrub_mesh_shader == null:
		var sh_m := Shader.new()
		sh_m.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex_shrub : source_color, filter_nearest, repeat_disable;

varying vec3 v_up_view;

void vertex() {
	v_up_view = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}

void fragment() {
	vec4 tex = textureLod(tex_shrub, UV, 0.0);
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	NORMAL = normalize(mix(NORMAL, normalize(v_up_view), 0.62));
	ALBEDO = tex.rgb * vec3(0.76, 0.75, 0.72);
	ROUGHNESS = 1.0;
	METALLIC = 0.25;
	SPECULAR = 0.0;
}
"""
		_shrub_mesh_shader = sh_m
	var smat := ShaderMaterial.new()
	smat.shader = _shrub_sprite_shader if is_billboard else _shrub_mesh_shader
	if _biome_shell_textures.get("tex_shrub") != null:
		smat.set_shader_parameter("tex_shrub", _biome_shell_textures["tex_shrub"])
	_mat_cache[key] = smat
	return smat

func get_material(mat_id: String) -> Material:
	if mat_id == "":
		return null
	if mat_id == "biome_shell" and _biome_shell_mat != null:
		return _biome_shell_mat
	if not NATIVE_MAT_SPECS.has(mat_id):
		mat_id = "wall_04"
	if _mat_cache.has(mat_id):
		return _mat_cache[mat_id]

	if mat_id == "wall_05_dark":
		var iron_mat := _get_dark_iron_material()
		_mat_cache[mat_id] = iron_mat
		return iron_mat

	var spec: Dictionary = NATIVE_MAT_SPECS[mat_id]
	var rpath := String(spec["res"])
	var mat: StandardMaterial3D = null
	if ResourceLoader.exists(rpath):
		var loaded = load(rpath)
		if loaded is StandardMaterial3D:
			if spec.has("tint") or spec.has("world_triplanar"):
				mat = loaded.duplicate()
				if spec.has("tint"):
					mat.albedo_color = spec["tint"]
				if spec.get("world_triplanar", false):
					mat.uv1_triplanar = true
					mat.uv1_world_triplanar = true
			else:
				mat = loaded
	if mat == null:
		mat = StandardMaterial3D.new()
		mat.uv1_triplanar = true
		mat.uv1_world_triplanar = true
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.roughness = 1.0
		mat.metallic = 0.5
		mat.metallic_specular = 0.0
	_mat_cache[mat_id] = mat
	return mat

func apply_material_override(node: Node, mat_id: String) -> void:
	if mat_id == "":
		return
	var mat := get_material(mat_id)
	if mat == null:
		return
	_apply_mat_recursive(node, mat)

func _apply_mat_recursive(node: Node, mat: Material) -> void:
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

	var col: Color = light_spec.get("color", Color(0.76, 0.38, 0.68))
	# Hard guard: keep teal/cyan strictly reserved for checkpoint kilns & Pyrelights,
	# and keep yellowish-orange strictly reserved for health pickups!
	if col.g > 0.45 and col.b > 0.45 and col.r < 0.35:
		col = Color(0.56, 0.34, 0.92)
	elif col.r > 0.78 and col.g > 0.40 and col.b < 0.38:
		col = Color(0.86, 0.24, 0.42)
	var energy: float = clampf(float(light_spec.get("energy", 1.05)), 0.45, 1.65)
	var rng_m: float = clampf(float(light_spec.get("range", 78.0)), 36.0, 140.0)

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

	# Recessed matte glowing coal bed (kept subtle so it never mimics bright health pickups).
	var coal := MeshInstance3D.new()
	coal.mesh = _brazier_coal_mesh
	coal.position = Vector3(0.0, 0.32 if btype == "iron_cage_ring" else 0.02, 0.0)
	coal.scale = Vector3(1.15, 0.42, 1.15) if btype == "iron_cage_ring" else Vector3(0.88, 0.36, 0.88)
	coal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cmat := StandardMaterial3D.new()
	cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cmat.albedo_color = Color(col.r * 0.36, col.g * 0.36, col.b * 0.36)
	coal.material_override = cmat
	holder.add_child(coal)

	var omni := OmniLight3D.new()
	omni.name = "BiomeBrazierLight"
	omni.set_meta("light_tier", "brazier")
	omni.light_color = col
	omni.light_energy = energy
	omni.omni_range = rng_m
	omni.omni_attenuation = 0.85
	omni.shadow_enabled = false
	omni.distance_fade_enabled = true
	omni.distance_fade_begin = 750.0
	omni.distance_fade_length = 250.0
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

	_brazier_iron_mat = get_material("wall_05_dark")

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
		"basalt_cluster", "iron_truss", "iron_cage_ring", "fluted_chute":
			return "wall_05_dark"
		"fractured_slab", "brazier_pillar":
			return "wall_05"
		"twisted_root_arch":
			return "roots_wood"
		_:
			return "wall_04"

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
		"core_spike":
			mesh = _make_core_spike()
		"core_cone_top":
			mesh = _make_core_cone(true)
		"core_shaft":
			mesh = _make_core_shaft()
		"core_cone_bot":
			mesh = _make_core_cone(false)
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
# LOW-LEVEL OUTWARD-FACING WATERTIGHT MESH PRIMITIVES
# =============================================================================

func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, outward_hint: Vector3) -> void:
	var n := (c - a).cross(b - a)
	if n.length_squared() < 1e-10:
		return
	var face_n := n.normalized()
	if face_n.dot(outward_hint) < 0.0:
		face_n = -face_n
		st.set_normal(face_n)
		st.add_vertex(a)
		st.set_normal(face_n)
		st.add_vertex(c)
		st.set_normal(face_n)
		st.add_vertex(b)
	else:
		st.set_normal(face_n)
		st.add_vertex(a)
		st.set_normal(face_n)
		st.add_vertex(b)
		st.set_normal(face_n)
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
	for idx in ring.size():
		var entry = ring[idx]
		var off: Vector2 = entry[0]
		var r: float = float(entry[1])
		var h: float = float(entry[2])
		var base_y := -12.0 + float(idx + 1) * 0.16
		var yaw := 0.25 + float(idx + 1) * 0.19
		_add_prism(st, Vector3(off.x, base_y, off.y), r * 1.08, r * 0.96, h - float(idx + 1) * 0.16, 6, yaw)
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
		var raw_x := -half_l + float(i) * step
		var x := clampf(raw_x, -half_l + 0.22, half_l - 0.22)
		# Vertical posts butt cleanly inside top/bottom rails (no coplanar caps)
		_add_box(st, Vector3(x, 0.0, -hw), Vector3(0.32, (hh - 0.16) * 2.0, 0.32))
		_add_box(st, Vector3(x, 0.0, hw), Vector3(0.32, (hh - 0.16) * 2.0, 0.32))
		# Cross-ties terminate cleanly inside the rails (zero coplanar end faces with rails, posts, or braces)
		_add_box(st, Vector3(x, hh + 0.02, 0.0), Vector3(0.56, 0.24, hw * 1.94))
		_add_box(st, Vector3(x, -hh - 0.02, 0.0), Vector3(0.38, 0.24, hw * 1.94))
		if i < bays:
			var nx := clampf(raw_x + step, -half_l + 0.22, half_l - 0.22)
			# Deck plate sits cleanly proud ON TOP of the cross-ties (zero overlap with rails/ties)
			_add_box(st, Vector3((x + nx) * 0.5, hh + 0.23, 0.0), Vector3((nx - x) * 0.90, 0.16, hw * 1.50))
			for sz in [-1.0, 1.0]:
				var z: float = float(sz) * hw
				# Offset X-braces cleanly inside post thickness & separated from each other (zero Z-fighting!)
				_add_beam(st, Vector3(x, -hh + 0.18, z + 0.06), Vector3(nx, hh - 0.18, z + 0.06), 0.10, 0.22)
				_add_beam(st, Vector3(x, hh - 0.18, z - 0.06), Vector3(nx, -hh + 0.18, z - 0.06), 0.10, 0.20)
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
		# Alternate even/odd octagon chords slightly in height & Y so corner joints never have coplanar faces
		var alt_y := 0.04 if (i % 2 == 0) else -0.04
		var h_rim := 0.86 if (i % 2 == 0) else 0.78
		var h_mid := 0.74 if (i % 2 == 0) else 0.66
		var w_rim := 1.32 if (i % 2 == 0) else 1.24
		var w_mid := 1.12 if (i % 2 == 0) else 1.04
		_add_beam(st, p0 + Vector3(0.0, 6.6 + alt_y, 0.0), p1 + Vector3(0.0, 6.6 + alt_y, 0.0), w_rim, h_rim)
		_add_beam(st, p0 + Vector3(0.0, alt_y, 0.0), p1 + Vector3(0.0, alt_y, 0.0), w_mid, h_mid)
		_add_beam(st, p0 + Vector3(0.0, -6.6 + alt_y, 0.0), p1 + Vector3(0.0, -6.6 + alt_y, 0.0), w_rim, h_rim)
		_add_box(st, p0, Vector3(0.92, 14.3, 0.92))
		if i % 2 == 0:
			_add_beam(st, p0 + Vector3(0.0, -6.1, 0.0), p1 + Vector3(0.0, 6.1, 0.0), 0.34, 0.34)
	# Lapped cross-beams (separated cleanly from mid-ring & each other so zero Z-fighting!), plinth, and 4 diagonal hanger chains.
	_add_beam(st, Vector3(-r + 0.3, -0.15, 0.0), Vector3(r - 0.3, -0.15, 0.0), 1.08, 0.54)
	_add_beam(st, Vector3(0.0, 0.12, -r + 0.3), Vector3(0.0, 0.12, r - 0.3), 1.02, 0.52)
	_add_box(st, Vector3(0.0, 0.15, 0.0), Vector3(2.5, 0.9, 2.5))
	for i in 4:
		var ca := float(i) * (PI * 0.5) + PI * 0.25
		_add_beam(st, Vector3(cos(ca) * 1.1, 0.55, sin(ca) * 1.1), Vector3(cos(ca) * (r - 0.3), 6.2, sin(ca) * (r - 0.3)), 0.30, 0.30)
	return _commit_mesh(st)

func _make_timber_balcony() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_box(st, Vector3(0.0, -2.6, 0.25), Vector3(9.8, 6.8, 1.6))
	_add_box(st, Vector3(0.0, -0.55, 6.0), Vector3(9.2, 1.1, 12.0))
	for jx in [-3.8, -1.3, 1.3, 3.8]:
		_add_box(st, Vector3(float(jx), -1.48, 6.55), Vector3(0.65, 0.85, 12.5))
	for sx in [-3.5, 3.5]:
		_add_beam(st, Vector3(float(sx), -6.2, 0.6), Vector3(float(sx), -1.12, 10.6), 0.76, 0.80)
	# Overhanging stone front coping proud of deck edges so there are zero flush coplanar seams
	_add_box(st, Vector3(0.0, 0.30, 11.64), Vector3(9.38, 0.68, 0.82))
	for px in [-4.2, -1.5, 1.5, 4.2]:
		_add_box(st, Vector3(float(px), 0.96, 11.64), Vector3(0.74, 1.44, 0.92))
	for pz in [3.5, 7.6]:
		_add_box(st, Vector3(-4.26, 0.75, float(pz)), Vector3(0.74, 1.24, 0.74))
		_add_box(st, Vector3(4.26, 0.75, float(pz)), Vector3(0.74, 1.24, 0.74))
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
		_add_box(st, Vector3(0.0, 3.45, z), Vector3(2.6, 4.3, 1.8))
		_add_box(st, Vector3(0.0, 5.82, z), Vector3(3.2, 0.78, 2.3))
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
			# Alternate stepped voussoir widths along the arch so adjacent segments never share coplanar X faces!
			var side_jit := 0.04 if sign_z > 0.0 else -0.04
			var w_main := (1.52 if i % 2 == 0 else 1.38) + side_jit
			var w_rib := (0.82 if i % 2 == 0 else 0.68) + side_jit
			var h_main := 2.44 if i % 2 == 0 else 2.34
			var h_rib := 3.16 if i % 2 == 0 else 3.04
			_add_beam(st, a, b, w_main, h_main)
			_add_beam(st, a + Vector3(0.0, 0.64, 0.0), b + Vector3(0.0, 0.64, 0.0), w_rib, h_rib)
	_add_box(st, Vector3(0.0, 10.58, 0.0), Vector3(3.45, 1.56, 1.68))
	return _commit_mesh(st)

func _make_timber_catwalk() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_box(st, Vector3(0.0, -0.82, -1.85), Vector3(20.0, 0.9, 0.75))
	_add_box(st, Vector3(0.0, -0.82, 1.85), Vector3(20.0, 0.9, 0.75))
	for i in 10:
		var px := -9.0 + float(i) * 2.0
		var y_jit := 0.03 if (i % 2 == 0) else -0.02
		_add_box(st, Vector3(px, -0.22 + y_jit, 0.0), Vector3(1.86, 0.44, 5.2))
	# Inset curbs slightly in X (19.80 vs 20.0) and seat cleanly above planks so zero coplanar faces!
	_add_box(st, Vector3(0.0, 0.28, -2.44), Vector3(19.80, 0.46, 0.36))
	_add_box(st, Vector3(0.0, 0.28, 2.44), Vector3(19.80, 0.46, 0.36))
	for px in [-8.5, -2.8, 2.8, 8.5]:
		_add_box(st, Vector3(float(px), 0.88, -2.44), Vector3(0.46, 1.46, 0.46))
		_add_box(st, Vector3(float(px), 0.88, 2.44), Vector3(0.46, 1.46, 0.46))
	return _commit_mesh(st)

func _make_fluted_chute() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_box(st, Vector3(0.0, -0.45, 0.0), Vector3(20.0, 0.9, 4.4))
	for sz in [-1.0, 1.0]:
		var sign_z: float = float(sz)
		var wall_basis := Basis(Vector3.RIGHT, sign_z * 0.42)
		# Inset wall & rim lengths from floor (19.84 & 19.68 vs 20.0) so end caps never Z-fight!
		_add_oriented_box(st, Vector3(0.0, 1.05, sign_z * 2.75), wall_basis, Vector3(19.84, 2.9, 0.7))
		_add_box(st, Vector3(0.0, 2.40, sign_z * 3.45), Vector3(19.68, 0.48, 0.74))
	for i in 5:
		var rx := -8.0 + float(i) * 4.0
		_add_box(st, Vector3(rx, -0.92, 0.0), Vector3(0.86, 0.92, 6.2))
		for sz in [-1.0, 1.0]:
			var sign_z: float = float(sz)
			var rbasis := Basis(Vector3.RIGHT, sign_z * 0.42)
			_add_oriented_box(st, Vector3(rx, 1.02, sign_z * 3.18), rbasis, Vector3(0.96, 3.35, 0.92))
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

func _make_core_spike() -> ArrayMesh:
	# Watertight double-tapered 10-sided cavern core monolith (y in [-0.5, +0.5], unit radius ~1.0):
	# - Upper cone (+0.50 -> +0.18): steep unclimbable rock spire deflecting players into the outer ring.
	# - Middle shaft (+0.18 -> -0.22): sheer faceted inner cliff wall for dual-ledge climbing.
	# - Lower cone (-0.22 -> -0.50): dramatic overhanging stalactite point as the outer cavern narrows back in.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := CORE_SPIKE_VM.size()
	var top_apex := Vector3(0.0, 0.50, 0.0)
	var bot_apex := Vector3(0.0, -0.50, 0.0)
	var y_hi := CORE_SPIKE_TOP_SHOULDER
	var y_lo := CORE_SPIKE_BOT_SHOULDER

	for s in sides:
		var next_s := (s + 1) % sides
		var a0 := TAU * float(s) / float(sides)
		var a1 := TAU * float(s + 1) / float(sides)
		var r0: float = float(CORE_SPIKE_VM[s])
		var r1: float = float(CORE_SPIKE_VM[next_s])

		var p0_hi := Vector3(cos(a0) * r0, y_hi, sin(a0) * r0)
		var p1_hi := Vector3(cos(a1) * r1, y_hi, sin(a1) * r1)
		var p0_lo := Vector3(cos(a0) * r0, y_lo, sin(a0) * r0)
		var p1_lo := Vector3(cos(a1) * r1, y_lo, sin(a1) * r1)

		var mid_dir := Vector3(cos((a0 + a1) * 0.5), 0.0, sin((a0 + a1) * 0.5)).normalized()
		_tri(st, top_apex, p0_hi, p1_hi, mid_dir + Vector3(0.0, 0.35, 0.0))
		_quad(st, p0_hi, p0_lo, p1_lo, p1_hi, mid_dir)
		_tri(st, bot_apex, p1_lo, p0_lo, mid_dir + Vector3(0.0, -0.35, 0.0))
	return _commit_mesh(st)

func _make_core_cone(is_top: bool) -> ArrayMesh:
	# Modular watertight 10-sided spire cone for continuous multi-biome center spikes:
	# - is_top=true:  y in [0.0, +1.0], radius 1.0 -> 0.0 at +1.0 (steep unclimbable upper spire).
	# - is_top=false: y in [-1.0, 0.0], radius 1.0 -> 0.0 at -1.0 (overhanging stalactite point).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := CORE_SPIKE_VM.size()
	var apex := Vector3(0.0, 1.0 if is_top else -1.0, 0.0)
	var base_c := Vector3.ZERO
	for s in sides:
		var next_s := (s + 1) % sides
		var a0 := TAU * float(s) / float(sides)
		var a1 := TAU * float(s + 1) / float(sides)
		var r0: float = float(CORE_SPIKE_VM[s])
		var r1: float = float(CORE_SPIKE_VM[next_s])
		var p0 := Vector3(cos(a0) * r0, 0.0, sin(a0) * r0)
		var p1 := Vector3(cos(a1) * r1, 0.0, sin(a1) * r1)
		var mid_dir := Vector3(cos((a0 + a1) * 0.5), 0.0, sin((a0 + a1) * 0.5)).normalized()
		if is_top:
			_tri(st, apex, p0, p1, mid_dir + Vector3(0.0, 0.35, 0.0))
			_tri(st, base_c, p1, p0, Vector3.DOWN)
		else:
			_tri(st, apex, p1, p0, mid_dir + Vector3(0.0, -0.35, 0.0))
			_tri(st, base_c, p0, p1, Vector3.UP)
	return _commit_mesh(st)

func _make_core_shaft() -> ArrayMesh:
	# Modular watertight 10-sided sheer inner cliff column (y in [-0.5, +0.5]) for multi-biome ring stretches.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := CORE_SPIKE_VM.size()
	var top_c := Vector3(0.0, 0.5, 0.0)
	var bot_c := Vector3(0.0, -0.5, 0.0)
	for s in sides:
		var next_s := (s + 1) % sides
		var a0 := TAU * float(s) / float(sides)
		var a1 := TAU * float(s + 1) / float(sides)
		var r0: float = float(CORE_SPIKE_VM[s])
		var r1: float = float(CORE_SPIKE_VM[next_s])
		var p0_hi := Vector3(cos(a0) * r0, 0.5, sin(a0) * r0)
		var p1_hi := Vector3(cos(a1) * r1, 0.5, sin(a1) * r1)
		var p0_lo := Vector3(cos(a0) * r0, -0.5, sin(a0) * r0)
		var p1_lo := Vector3(cos(a1) * r1, -0.5, sin(a1) * r1)
		var mid_dir := Vector3(cos((a0 + a1) * 0.5), 0.0, sin((a0 + a1) * 0.5)).normalized()
		_quad(st, p0_hi, p0_lo, p1_lo, p1_hi, mid_dir)
		_tri(st, top_c, p0_hi, p1_hi, Vector3.UP)
		_tri(st, bot_c, p1_lo, p0_lo, Vector3.DOWN)
	return _commit_mesh(st)
