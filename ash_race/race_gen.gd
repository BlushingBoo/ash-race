extends RefCounted

const TALL_CUBE := "res://Art/BlockoutMeshes/TallCube.glb"
const WALL := "res://Art/BlockoutMeshes/Wall.glb"
const TOWER := "res://Art/BlockoutMeshes/Tower.glb"
const HALF_PIPE := "res://Art/BlockoutMeshes/HalfPipe.glb"
const DECK := "res://Art/BlockoutMeshes/Structure_03_L.glb"
const CHAMBER := "res://Art/Chamber_Entrance.glb"
const SAND_SHELF := "res://scenes/sand_shelf.tscn"
const SHRUB_MESH := "res://Art/BlockoutMeshes/Shrub_01.glb"
const SHRUB_SPRITE := "res://scenes/Shrub_01.tscn"
const ROOTS := "res://Art/Roots.glb"
const BEAM := "res://Art/Stone_06.glb"
const LEDGE := "res://Art/Stone_03.glb"
const SLAB := "res://Art/Stone_05.glb"
const BROKEN := "res://Art/Stone_10.glb"
const KILN := "res://Art/Ancient_Kiln.glb"
const LIGHT := "res://Art/Pyrelight.tscn"

const CORPSES_STANDING := [
	"res://Art/Corpse_01.glb",
	"res://Art/Corpse_02.glb",
	"res://Art/Corpse_03.glb",
	"res://Art/Corpse_04.glb",
]
const CORPSES_FALLEN := [
	"res://Art/Corpse_05.glb",
	"res://Art/Corpse_06.glb",
]
const CORPSES := [
	"res://Art/Corpse_01.glb",
	"res://Art/Corpse_02.glb",
	"res://Art/Corpse_03.glb",
	"res://Art/Corpse_04.glb",
	"res://Art/Corpse_05.glb",
	"res://Art/Corpse_06.glb",
]

const KILN_PLANTS_S := [
	"res://Art/Plant_S_01.glb",
	"res://Art/Plant_S_02.glb",
	"res://Art/Plant_S_03.glb",
	"res://Art/Plant_S_04.glb",
]
const KILN_PLANTS_L := [
	"res://Art/Plant_L_01.glb",
	"res://Art/Plant_L_02.glb",
	"res://Art/Plant_L_03.glb",
	"res://Art/Plant_L_04.glb",
	"res://Art/Plant_L_05.glb",
	"res://Art/Plant_L_06.glb",
]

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
	"res://Art/BlockoutMeshes/Ramp4.glb",
	"res://Art/BlockoutMeshes/Ramp5.glb",
]

# Curated 100% watertight (0% open-edge) or floor-seated native Idols of Ash meshes
const CRAWL_SPACE := "res://Art/BlockoutMeshes/CrawlSpace.glb"
const DOOR := "res://Art/BlockoutMeshes/Door.glb"
const STRUCT_01_MA := "res://Art/BlockoutMeshes/Structure_01_M_A.glb"
const STRUCT_01_MB := "res://Art/BlockoutMeshes/Structure_01_M_B.glb"
const STRUCT_01_S := "res://Art/BlockoutMeshes/Structure_01_S.glb"
const STRUCT_02_LA := "res://Art/BlockoutMeshes/Structure_02_L_A.glb"
const STRUCT_02_LB := "res://Art/BlockoutMeshes/Structure_02_L_B.glb"
const BROKEN_KILN := "res://Art/Broken_Kiln.glb"
const STONE_SPHERE := "res://Art/StoneSphere.glb"
const TENT := "res://Art/Tent.glb"
const TOWER_01 := "res://Art/Tower_01.glb"
const TOWER_02 := "res://Art/Tower_02.glb"
const GHOST_TOWERS := [
	"res://Art/Ghost_Tower_01.glb",
	"res://Art/Ghost_Tower_02.glb",
	"res://Art/Ghost_Tower_03.glb",
]
const BUILDING_RECT := "res://Art/Building_Rect.glb"
const BUILDING_ROUND := "res://Art/Building_Round.glb"

# 13 watertight procedural archetype blocks built in race_blocks.gd
const PROC_BASALT := "proc:basalt_cluster"
const PROC_TRUSS := "proc:iron_truss"
const PROC_CAGE := "proc:iron_cage_ring"
const PROC_BALCONY := "proc:timber_balcony"
const PROC_ZIGGURAT := "proc:stepped_ziggurat"
const PROC_OBELISK := "proc:hollow_obelisk"
const PROC_VAULT := "proc:ribbed_vault_arch"
const PROC_CATWALK := "proc:timber_catwalk"
const PROC_CHUTE := "proc:fluted_chute"
const PROC_ROOT_ARCH := "proc:twisted_root_arch"
const PROC_SLAB := "proc:fractured_slab"
const PROC_STAIR := "proc:spiral_stair_tier"
const PROC_BRAZIER := "proc:brazier_pillar"
const PROC_CORE_SPIKE := "proc:core_spike"
const PROC_CORE_TOP := "proc:core_cone_top"
const PROC_CORE_SHAFT := "proc:core_shaft"
const PROC_CORE_BOT := "proc:core_cone_bot"

const CORE_SPIKE_VM := [1.04, 0.94, 1.07, 0.96, 1.03, 0.93, 1.06, 0.95, 1.02, 0.97]
const DECENTRAL_BIOMES := [
	"twin_rim_canyon",
	"spindle_catwalks",
	"obelisk_cloister_ring",
]
const SLANT_BIOMES := [
	"glacier_slide",
	"corkscrew_descent",
	"overhang_traverse",
]

const BIOME_DISPLAY_NAMES := {
	"sanctum_cloister": "Sanctum Cloister",
	"outer_abyss": "Outer Abyss",
	"central_monolith": "Central Monolith",
	"shattered_collapse": "Shattered Collapse",
	"root_labyrinth": "Root Labyrinth",
	"spire_chasm": "Spire Chasm",
	"void_chasm": "Void Chasm",
	"cantilever_shelves": "Cantilever Shelves",
	"split_canyon": "Split Canyon",
	"sunken_warren": "Sunken Warren",
	"balcony_chasm": "Balcony Chasm",
	"bar_spike_abyss": "Bar-Spike Abyss",
	"ash_dunes": "Ash Dunes",
	"buried_sand_shrine": "Buried Sand Shrine",
	"twin_rim_canyon": "Twin-Rim Canyon",
	"spindle_catwalks": "Spindle Catwalks",
	"obelisk_cloister_ring": "Halo Cloister",
	"glacier_slide": "Ashslide Switchback",
	"corkscrew_descent": "Corkscrew Spiral",
	"overhang_traverse": "Overhang Traverse",
	"hallway_chimney": "Hallway Chimney",
	"stairwell_gauntlet": "Stairwell Gauntlet",
	"chute_funnel": "Chute Funnel",
}

# Native .glb assets whose raw export carries a glowing teal ghost shader or dev placeholder grid.
# Only these receive canonical Wall_04/Wall_05 stone; all other native meshes keep their untouched original materials.
const NEEDS_CANONICAL_STONE_MAT := [
	"res://Art/Building_Round.glb",
	"res://Art/Building_Rect.glb",
	"res://Art/Ghost_Tower_01.glb",
	"res://Art/Ghost_Tower_02.glb",
	"res://Art/Ghost_Tower_03.glb",
	"res://Art/BlockoutMeshes/Door.glb",
	"res://Art/BlockoutMeshes/CrawlSpace.glb",
	"res://Art/BlockoutMeshes/Structure_01_M_A.glb",
	"res://Art/BlockoutMeshes/Structure_01_M_B.glb",
	"res://Art/BlockoutMeshes/Structure_01_S.glb",
	"res://Art/BlockoutMeshes/Structure_02_L_A.glb",
	"res://Art/BlockoutMeshes/Structure_02_L_B.glb",
]

# Distinct ambient biome light colors:
# - Teal/cyan stays strictly reserved for checkpoint kilns & Pyrelights!
# - Yellowish-orange/amber stays strictly reserved for health pickups & the golden finish!
const BIOME_LIGHTS := {
	"sanctum_cloister": Color(0.76, 0.74, 0.92),
	"outer_abyss": Color(0.90, 0.16, 0.24),
	"central_monolith": Color(0.58, 0.26, 0.96),
	"shattered_collapse": Color(0.88, 0.14, 0.20),
	"root_labyrinth": Color(0.36, 0.80, 0.30),
	"spire_chasm": Color(0.92, 0.14, 0.28),
	"void_chasm": Color(0.42, 0.36, 0.94),
	"cantilever_shelves": Color(0.74, 0.36, 0.82),
	"split_canyon": Color(0.84, 0.30, 0.56),
	"sunken_warren": Color(0.82, 0.22, 0.38),
	"balcony_chasm": Color(0.86, 0.38, 0.52),
	"bar_spike_abyss": Color(0.94, 0.14, 0.18),
	"ash_dunes": Color(0.84, 0.36, 0.44),
	"buried_sand_shrine": Color(0.80, 0.32, 0.58),
	"twin_rim_canyon": Color(0.46, 0.82, 0.34),
	"spindle_catwalks": Color(0.46, 0.56, 0.94),
	"obelisk_cloister_ring": Color(0.70, 0.46, 0.92),
	"glacier_slide": Color(0.38, 0.50, 0.94),
	"corkscrew_descent": Color(0.80, 0.28, 0.72),
	"overhang_traverse": Color(0.48, 0.58, 0.92),
	"hallway_chimney": Color(0.62, 0.66, 0.88),
	"stairwell_gauntlet": Color(0.72, 0.40, 0.78),
	"chute_funnel": Color(0.92, 0.16, 0.24),
}

var _active_biome: String = ""

# 20 full macro-biomes (~420-520m each) + 3 high-contrast short biomes (~175-195m each) interleaved for pacing variety.
const BIOMES := [
	"sanctum_cloister",
	"outer_abyss",
	"central_monolith",
	"shattered_collapse",
	"root_labyrinth",
	"spire_chasm",
	"void_chasm",
	"cantilever_shelves",
	"split_canyon",
	"sunken_warren",
	"balcony_chasm",
	"bar_spike_abyss",
	"ash_dunes",
	"buried_sand_shrine",
	"twin_rim_canyon",
	"spindle_catwalks",
	"obelisk_cloister_ring",
	"glacier_slide",
	"corkscrew_descent",
	"overhang_traverse",
]

const SHORT_BIOMES := [
	"hallway_chimney",
	"stairwell_gauntlet",
	"chute_funnel",
]

const BIOME_SPECS := {
	"sanctum_cloister": {"span": 420.0, "bay_mul": 0.96, "radius_mul": 0.88, "wall_ribs": 3, "dress": 5, "chaos": 0.0, "baffle_every": 2, "cp_mode": "center", "cp_count": 1, "asym": "balanced", "density": "medium", "family": "ruin"},
	"outer_abyss": {"span": 420.0, "bay_mul": 1.16, "radius_mul": 1.04, "wall_ribs": 3, "dress": 3, "chaos": 0.08, "baffle_every": 3, "cp_mode": "perimeter", "cp_count": 4, "asym": "gallery_vs_chute", "density": "sparse", "family": "abyss", "ring_ok": true},
	"central_monolith": {"span": 420.0, "bay_mul": 0.88, "radius_mul": 0.78, "wall_ribs": 2, "dress": 5, "chaos": 0.04, "baffle_every": 2, "cp_mode": "center", "cp_count": 1, "asym": "offset_core", "density": "dense", "family": "core"},
	"shattered_collapse": {"span": 420.0, "bay_mul": 1.02, "radius_mul": 0.90, "wall_ribs": 3, "dress": 5, "chaos": 0.55, "baffle_every": 2, "cp_mode": "perimeter", "cp_count": 3, "asym": "landslide_vs_scar", "density": "medium", "family": "ruin", "slant_ok": true},
	"root_labyrinth": {"span": 420.0, "bay_mul": 0.82, "radius_mul": 0.66, "wall_ribs": 5, "dress": 6, "chaos": 0.18, "baffle_every": 1, "cp_mode": "center", "cp_count": 1, "asym": "canopy_vs_drop", "density": "dense", "family": "core"},
	"spire_chasm": {"span": 420.0, "bay_mul": 1.12, "radius_mul": 0.96, "wall_ribs": 3, "dress": 4, "chaos": 0.14, "baffle_every": 2, "cp_mode": "perimeter", "cp_count": 3, "asym": "fangs_vs_chute", "density": "medium", "family": "ruin", "ring_ok": true},
	"void_chasm": {"span": 420.0, "bay_mul": 1.24, "radius_mul": 1.06, "wall_ribs": 3, "dress": 2, "chaos": 0.08, "baffle_every": 3, "cp_mode": "perimeter", "cp_count": 4, "asym": "cliff_vs_void", "density": "sparse", "family": "abyss", "ring_ok": true},
	"cantilever_shelves": {"span": 420.0, "bay_mul": 1.15, "radius_mul": 1.00, "wall_ribs": 3, "dress": 3, "chaos": 0.05, "baffle_every": 3, "cp_mode": "perimeter", "cp_count": 4, "asym": "shelves_vs_chute", "density": "sparse", "family": "ledge", "ring_ok": true, "slant_ok": true},
	"split_canyon": {"span": 420.0, "bay_mul": 1.02, "radius_mul": 0.92, "wall_ribs": 4, "dress": 4, "chaos": 0.06, "baffle_every": 2, "cp_mode": "perimeter", "cp_count": 4, "asym": "safe_vs_express", "density": "medium", "family": "ledge", "slant_ok": true},
	"sunken_warren": {"span": 420.0, "bay_mul": 0.78, "radius_mul": 0.62, "wall_ribs": 5, "dress": 5, "chaos": 0.10, "baffle_every": 1, "cp_mode": "center", "cp_count": 1, "asym": "vaults_vs_chimney", "density": "dense", "family": "core"},
	"balcony_chasm": {"span": 420.0, "bay_mul": 1.14, "radius_mul": 1.00, "wall_ribs": 3, "dress": 2, "chaos": 0.0, "baffle_every": 3, "cp_mode": "perimeter", "cp_count": 4, "asym": "balconies_vs_sheer", "density": "medium", "family": "ledge", "ring_ok": true, "slant_ok": true},
	"bar_spike_abyss": {"span": 420.0, "bay_mul": 1.14, "radius_mul": 1.02, "wall_ribs": 3, "dress": 1, "chaos": 0.04, "baffle_every": 3, "cp_mode": "perimeter", "cp_count": 3, "asym": "lattice_vs_drop", "density": "sparse", "family": "abyss", "ring_ok": true, "slant_ok": true},
	"ash_dunes": {"span": 420.0, "bay_mul": 1.04, "radius_mul": 0.92, "wall_ribs": 3, "dress": 3, "chaos": 0.06, "baffle_every": 2, "cp_mode": "perimeter", "cp_count": 3, "asym": "shelves_vs_chute", "density": "medium", "family": "sand", "ring_ok": true, "slant_ok": true},
	"buried_sand_shrine": {"span": 420.0, "bay_mul": 0.90, "radius_mul": 0.74, "wall_ribs": 3, "dress": 4, "chaos": 0.03, "baffle_every": 2, "cp_mode": "center", "cp_count": 1, "asym": "balanced", "density": "dense", "family": "sand"},
	"twin_rim_canyon": {"span": 480.0, "bay_mul": 0.94, "radius_mul": 1.20, "wall_ribs": 3, "dress": 3, "chaos": 0.08, "baffle_every": 2, "cp_mode": "perimeter", "cp_count": 4, "asym": "ring_dual", "density": "medium", "family": "ring", "decentral": true, "ring_ok": true},
	"spindle_catwalks": {"span": 480.0, "bay_mul": 0.96, "radius_mul": 1.18, "wall_ribs": 2, "dress": 2, "chaos": 0.04, "baffle_every": 2, "cp_mode": "perimeter", "cp_count": 4, "asym": "ring_dual", "density": "medium", "family": "ring", "decentral": true, "ring_ok": true},
	"obelisk_cloister_ring": {"span": 480.0, "bay_mul": 0.92, "radius_mul": 1.18, "wall_ribs": 3, "dress": 4, "chaos": 0.02, "baffle_every": 2, "cp_mode": "perimeter", "cp_count": 4, "asym": "ring_dual", "density": "dense", "family": "ring", "decentral": true, "ring_ok": true},
	"glacier_slide": {"span": 520.0, "bay_mul": 0.96, "radius_mul": 0.80, "wall_ribs": 2, "dress": 3, "chaos": 0.04, "baffle_every": 3, "cp_mode": "perimeter", "cp_count": 3, "asym": "slide_vs_roof", "density": "medium", "family": "slant", "slant": "switchback", "slant_ok": true},
	"corkscrew_descent": {"span": 520.0, "bay_mul": 0.94, "radius_mul": 0.82, "wall_ribs": 2, "dress": 3, "chaos": 0.05, "baffle_every": 3, "cp_mode": "perimeter", "cp_count": 3, "asym": "slide_vs_roof", "density": "medium", "family": "slant", "slant": "helix", "slant_ok": true},
	"overhang_traverse": {"span": 460.0, "bay_mul": 0.98, "radius_mul": 0.82, "wall_ribs": 2, "dress": 3, "chaos": 0.03, "baffle_every": 3, "cp_mode": "perimeter", "cp_count": 3, "asym": "slide_vs_roof", "density": "medium", "family": "slant", "slant": "diagonal", "slant_ok": true},
	"hallway_chimney": {"span": 195.0, "bay_mul": 0.76, "radius_mul": 0.58, "wall_ribs": 2, "dress": 2, "chaos": 0.0, "baffle_every": 4, "cp_mode": "center", "cp_count": 1, "asym": "balanced", "density": "dense", "family": "short"},
	"stairwell_gauntlet": {"span": 180.0, "bay_mul": 0.78, "radius_mul": 0.62, "wall_ribs": 2, "dress": 2, "chaos": 0.0, "baffle_every": 3, "cp_mode": "center", "cp_count": 1, "asym": "balanced", "density": "dense", "family": "short"},
	"chute_funnel": {"span": 175.0, "bay_mul": 1.00, "radius_mul": 0.64, "wall_ribs": 2, "dress": 2, "chaos": 0.06, "baffle_every": 3, "cp_mode": "perimeter", "cp_count": 3, "asym": "safe_vs_express", "density": "medium", "family": "short"},
}

const FINISH_ARENAS := [
	"sunken_rotunda",
	"colossus_ring",
	"twin_bridge_crucible",
	"root_shrine",
]

const DIFFICULTIES := {
	0: {"name": "Cinder", "depth": 6000.0, "bay": 50.5, "radius": 158.0, "cp_every": 460.0, "heals_every": 90.0, "centipede": true, "centipede_depths": [500.0, 1500.0, 2500.0, 3500.0, 4500.0, 5500.0], "fog": 0.0015},
	1: {"name": "Ash", "depth": 2500.0, "bay": 43.0, "radius": 146.0, "cp_every": 230.0, "heals_every": 75.0, "centipede": true, "centipede_depths": [500.0, 1500.0], "fog": 0.0017},
	2: {"name": "Nightmare", "depth": 4000.0, "bay": 44.5, "radius": 138.0, "cp_every": 345.0, "heals_every": 85.0, "centipede": true, "centipede_depths": [500.0, 1500.0, 2500.0, 3500.0], "fog": 0.002},
}

func difficulty_name(difficulty: int) -> String:
	var spec: Dictionary = DIFFICULTIES.get(difficulty, DIFFICULTIES[1])
	return String(spec["name"])

func length_depth(length_id: int) -> float:
	var spec: Dictionary = DIFFICULTIES.get(length_id, DIFFICULTIES[1])
	return float(spec["depth"])

func biome_display_name(biome_id: String) -> String:
	return String(BIOME_DISPLAY_NAMES.get(biome_id, biome_id.capitalize()))

func generate(seed_value: int, difficulty: int, length_id: int = -1) -> Dictionary:
	_active_biome = ""
	# Climbing difficulty picks the balance, checkpoint spacing, and finish lighting. Cave length picks the shaft itself.
	if not DIFFICULTIES.has(length_id):
		length_id = difficulty if DIFFICULTIES.has(difficulty) else 1
	var spec: Dictionary = DIFFICULTIES[length_id]
	var diff_spec: Dictionary = DIFFICULTIES.get(difficulty, DIFFICULTIES[1])
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value

	var radius: float = spec["radius"]
	var depth: float = spec["depth"]
	var base_bay: float = spec["bay"]
	var top_y := 64.0
	var finish_y := -depth - 20.0
	var bottom_y := finish_y - 8.0

	var spawn_angle := rng.randf_range(0.0, TAU)
	var finish_depth := -finish_y
	var cp_every: float = float(diff_spec.get("cp_every", 230.0))
	# Compute naive checkpoint band count for this depth, round to the nearest integer,
	# and space bands evenly so the finish line sits one extra checkpoint interval past the final band.
	var cp_band_count: int = maxi(1, roundi(finish_depth / cp_every - 1.0))
	var cp_spacing: float = finish_depth / float(cp_band_count + 1)
	var cur_axis := fposmod(spawn_angle + rng.randf_range(1.2, 2.2), TAU)
	var biome_schedule := _build_biome_schedule(rng, depth, cur_axis)

	var shell := _build_shell(rng, radius, top_y, bottom_y, biome_schedule)
	var pieces: Array = []
	var pickups: Array = []
	var checkpoints: Array = []
	var centipede_spawns: Array = []
	var ambient_lights: Array = []

	_add_visible_shell(pieces, shell)

	var spawn_stand := _add_spawn_terrace(pieces, shell, rng, spawn_angle, 0.0)
	var biome_zones: Array = []
	var seen_zones: Dictionary = {}
	var hero_built_zones: Dictionary = {}

	var y := -46.0
	var bay := 0
	var zone_cursor := 0
	var angle := cur_axis
	var last_stand := spawn_stand
	var last_angle := spawn_angle
	var next_checkpoint_idx := 1
	var last_heal_depth := 0.0
	var centipede_depths: Array = spec.get("centipede_depths", []) if bool(spec["centipede"]) else []
	var next_centipede_idx := 0

	while y > -depth + 55.0:
		var depth_now := -y
		while zone_cursor < biome_schedule.size() - 1 and depth_now >= float(biome_schedule[zone_cursor]["end_depth"]):
			zone_cursor += 1
		var zinfo: Dictionary = biome_schedule[zone_cursor]
		var zone_idx: int = int(zinfo["zone"])
		var biome: String = String(zinfo["biome"])
		var zone_axis: float = float(zinfo["axis"])
		var ring_mode: bool = bool(zinfo.get("ring_mode", false))
		var slant_mode: String = String(zinfo.get("slant_mode", ""))
		cur_axis = zone_axis
		_active_biome = biome
		var bspec: Dictionary = BIOME_SPECS[biome]
		if not seen_zones.has(zone_idx):
			seen_zones[zone_idx] = true
			biome_zones.append({
				"zone": zone_idx,
				"biome": biome,
				"display_name": biome_display_name(biome),
				"start_depth": int(zinfo["start_depth"]),
				"end_depth": int(zinfo["end_depth"]),
				"span": int(zinfo["span"]),
				"axis": zone_axis,
				"ring_mode": ring_mode,
				"slant_mode": slant_mode,
			})

		var zone_span: float = maxf(float(zinfo["span"]), 1.0)
		var zone_progress := clampf((depth_now - float(zinfo["start_depth"])) / zone_span, 0.0, 1.0)
		var hero_threshold := 0.25 if zone_span < 250.0 else (0.43 if slant_mode == "switchback" else 0.34)
		var is_hero := not hero_built_zones.has(zone_idx) and zone_progress >= hero_threshold
		if is_hero:
			hero_built_zones[zone_idx] = true

		# Keep asymmetric biomes anchored consistently around zone_axis across their span so each hemisphere
		# preserves a distinct strategic identity (dense/safe cliff vs fast/exposed chute vs sheer void).
		# In slanted/helical caverns, dynamically track the live overhanging roof / sliding floor axis!
		var drift_now := _shell_drift_at(shell, y)
		var eff_axis := atan2(drift_now.y, drift_now.x) if drift_now.length() > 0.14 else zone_axis
		var bay_angle := _pick_bay_angle(rng, biome, eff_axis, angle, bay, ring_mode, slant_mode)

		var bonus_spots: Array[Vector3] = []
		var stand: Vector3
		if is_hero:
			stand = _build_hero_landmark(pieces, shell, rng, biome, bay_angle, eff_axis, y, bay, bonus_spots)
		else:
			stand = _build_biome_bay(pieces, shell, rng, biome, bay_angle, eff_axis, y, bay, bonus_spots)

		_daisy_chain_biome(pieces, shell, rng, biome, eff_axis, last_stand, stand, last_angle, bay_angle, bay, bonus_spots)
		_sculpt_biome_walls(pieces, shell, rng, biome, eff_axis, bay_angle, y, bay, spawn_angle)

		# Occasional standalone ambient cavern lights (low intensity, broad reach) giving each biome
		# its own subtle color wash independent of landmark braziers!
		if bay % 3 == 1:
			var amb_a := fposmod(eff_axis + rng.randf_range(-0.9, 0.9), TAU)
			var amb_wr := _wall_radius(shell, amb_a, y - 6.0)
			var amb_cr := _core_radius(shell, amb_a, y - 6.0)
			var amb_r := lerpf(amb_cr, amb_wr, 0.52) if amb_cr > 2.0 else amb_wr * rng.randf_range(0.18, 0.36)
			var amb_sc := _shell_center(shell, y - 6.0)
			ambient_lights.append({
				"position": Vector3(amb_sc.x + cos(amb_a) * amb_r, y + rng.randf_range(-10.0, 12.0), amb_sc.y + sin(amb_a) * amb_r),
				"color": _biome_light_color(biome),
				"energy": rng.randf_range(0.72, 1.02),
				"range": clampf(amb_wr * 1.12, 105.0, 165.0),
			})

		# Blue Pyrelight checkpoints ONLY here (nowhere else in the world).
		# Anchor each band to its evenly-spaced target depth (nearest bay) so drift never accumulates
		# and the finish line sits one full checkpoint interval below the final band.
		if next_checkpoint_idx <= cp_band_count and depth_now >= float(next_checkpoint_idx) * cp_spacing - 0.5 * base_bay:
			_place_checkpoint_band(pieces, checkpoints, shell, rng, biome, stand, bay_angle, y, bonus_spots)
			next_checkpoint_idx += 1

		# Healing pickups stay at the same density per distance, skipping spots right next to a checkpoint kiln.
		if depth_now - last_heal_depth >= float(spec["heals_every"]):
			var heal_pt := stand + Vector3(0.0, 1.35, 0.0)
			if not _is_near_any_checkpoint(heal_pt, checkpoints, 28.0):
				pickups.append(heal_pt)
			last_heal_depth = depth_now
		_scatter_bonus_pickups(pickups, bonus_spots, checkpoints, rng, is_hero)

		while next_centipede_idx < centipede_depths.size() and depth_now >= float(centipede_depths[next_centipede_idx]):
			var target_d: float = float(centipede_depths[next_centipede_idx])
			var cent_spot := _wall_point(shell, bay_angle, -target_d, 10.0)
			centipede_spawns.append(cent_spot)
			next_centipede_idx += 1

		last_stand = stand
		last_angle = bay_angle
		angle = bay_angle

		var step := base_bay * float(bspec["bay_mul"]) * rng.randf_range(0.92, 1.08)
		if is_hero:
			step *= 1.15
		y -= step
		bay += 1

	while next_centipede_idx < centipede_depths.size():
		var target_d: float = float(centipede_depths[next_centipede_idx])
		centipede_spawns.append(_wall_point(shell, fposmod(angle + float(next_centipede_idx) * 1.1, TAU), -target_d, 10.0))
		next_centipede_idx += 1

	_active_biome = ""
	var finish_data := _add_finish_sanctuary(pieces, shell, rng, angle, finish_y, bottom_y)
	var finish: Vector3 = finish_data["center"]
	var finish_spots: Array[Vector3] = []
	_daisy_chain_biome(pieces, shell, rng, "sanctum_cloister", cur_axis, last_stand, finish + Vector3(cos(angle) * 58.0, 22.0, sin(angle) * 58.0), last_angle, angle, bay, finish_spots)

	return {
		"seed": seed_value,
		"difficulty": difficulty,
		"length": length_id,
		"name": String(DIFFICULTIES.get(difficulty, DIFFICULTIES[1])["name"]),
		"length_name": String(spec["name"]),
		"shaft_radius": radius,
		"max_radius": float(shell["max_radius"]),
		"top_y": top_y,
		"bottom_y": bottom_y,
		"finish_y": finish_y,
		"finish_position": finish,
		"finish_radius": float(finish_data["radius"]),
		"finish_arena": String(finish_data["arena"]),
		"finish_flowers": finish_data["flowers"],
		"fog": spec["fog"],
		"centipede": spec["centipede"],
		"centipede_spawns": centipede_spawns,
		"pieces": pieces,
		"ambient_lights": ambient_lights,
		"pickups": pickups,
		"checkpoints": checkpoints,
		# Climber's capsule is centered at origin (feet at -0.785); deck top sits at spawn_stand.y - 0.60, so +0.75 puts feet cleanly ~0.55m above the flat deck.
		"spawn": spawn_stand + Vector3(0.0, 0.75, 0.0),
		"biomes": biome_zones,
	}

func _pick_bay_angle(rng: RandomNumberGenerator, biome: String, zone_axis: float, prev_angle: float, bay: int, ring_mode: bool = false, slant_mode: String = "") -> float:
	if ring_mode or biome in DECENTRAL_BIOMES:
		# Spiral smoothly around the 360-degree annular ring canyon without ever jumping across the center spike!
		var dir_sign := 1.0 if int(floor(zone_axis * 10.0)) % 2 == 0 else -1.0
		return fposmod(prev_angle + dir_sign * rng.randf_range(0.62, 0.90), TAU)
	if slant_mode != "" or biome in SLANT_BIOMES:
		# Alternate cleanly between the overhanging climbable ROOF wall (zone_axis) and the opposing
		# SLIDING FLOOR wall (zone_axis + PI) so BOTH routes stay richly populated and mutually reachable!
		var side_offset := 0.0 if bay % 2 == 0 else PI
		return fposmod(zone_axis + side_offset + rng.randf_range(-0.26, 0.26), TAU)
	match biome:
		"sanctum_cloister":
			return fposmod(prev_angle + PI * 0.5 * float(rng.randi_range(1, 3)), TAU)
		"void_chasm", "cantilever_shelves", "split_canyon", "shattered_collapse", "balcony_chasm", "bar_spike_abyss":
			# Stay strongly locked to zone_axis (±0.52 rad) so the dominant hemisphere stays persistent across the zone!
			var swing := (0.38 if bay % 2 == 0 else -0.38) + rng.randf_range(-0.18, 0.18)
			return fposmod(zone_axis + swing, TAU)
		"outer_abyss", "chute_funnel":
			# Sweep deliberately along the dominant hemisphere rather than randomizing 360°.
			var arc := sin(float(bay) * 0.72) * 0.95 + rng.randf_range(-0.16, 0.16)
			return fposmod(zone_axis + arc, TAU)
		"spire_chasm":
			var offset := rng.randf_range(-0.62, 0.62)
			return fposmod(zone_axis + offset, TAU)
		"sunken_warren", "root_labyrinth":
			# Alternate cleanly left/right of zone_axis so consecutive plazas don't stack vertical columns directly on top of each other!
			var side_sign := 1.0 if bay % 2 == 0 else -1.0
			var bias := side_sign * rng.randf_range(0.45, 0.92)
			return fposmod(zone_axis + bias, TAU)
		"hallway_chimney", "stairwell_gauntlet":
			# Rotate crisp 90-degree turns per bay so enclosed chimneys and switchback stairwells spiral cleanly.
			return fposmod(zone_axis + float(bay) * (PI * 0.5), TAU)
		"twin_rim_canyon", "spindle_catwalks", "obelisk_cloister_ring":
			# Spiral smoothly around the 360-degree annular ring canyon without ever jumping across the center spike!
			var dir_sign := 1.0 if int(floor(zone_axis * 10.0)) % 2 == 0 else -1.0
			return fposmod(prev_angle + dir_sign * rng.randf_range(0.62, 0.90), TAU)
		_:
			# central_monolith: orbit the offset central spire smoothly.
			return fposmod(prev_angle + rng.randf_range(0.85, 1.45), TAU)

func _build_biome_schedule(rng: RandomNumberGenerator, total_depth: float, initial_axis: float) -> Array:
	# Weighted pseudo-random biome scheduler:
	# - Forbids immediate repeats and strongly penalizes recently visited biomes.
	# - Discourages visually similar biomes (same family) or same density tier back-to-back.
	# - Actively balances sparse vs. dense zones across the run so Jolt body counts stay in a
	#   tight, predictable band and players never hit back-to-back overly empty abyss stretches.
	# - Interleaves shorter ~175-195m palette-cleanser biomes every 2-3 full biomes.
	var schedule: Array = []
	var cursor := 0.0
	var zone_idx := 0
	var axis := initial_axis
	var full_since_short := 0
	var full_before_next_short := rng.randi_range(2, 3)

	var prev_biome := ""
	var prev_family := ""
	var prev_density := ""
	var recent_biomes: Array[String] = []
	var use_counts: Dictionary = {}
	var density_balance := 0 # >0 means run leaned sparse, <0 means run leaned dense
	var ring_streak := 0
	var zones_since_ring := 0
	var slant_streak := 0
	var zones_since_slant := 0
	var active_slant_mode := ""
	var active_slant_dir := initial_axis

	while cursor < total_depth + 420.0:
		# Don't interrupt a newly-started 1-zone ring or slant stretch with a short central biome so macro features can span 2+ biomes!
		var use_short := zone_idx > 0 and ring_streak != 1 and slant_streak != 1 and full_since_short >= full_before_next_short
		var pool: Array = SHORT_BIOMES if use_short else BIOMES
		var biome := _pick_weighted_biome(pool, rng, prev_biome, prev_family, prev_density, recent_biomes, use_counts, density_balance, ring_streak, zones_since_ring, slant_streak, zones_since_slant)

		if use_short:
			full_since_short = 0
			full_before_next_short = rng.randi_range(2, 3)
		else:
			full_since_short += 1

		var bspec: Dictionary = BIOME_SPECS[biome]
		var span: float = float(bspec.get("span", 420.0))
		var b_density: String = String(bspec.get("density", "medium"))
		var b_family: String = String(bspec.get("family", "ruin"))
		var is_decentral: bool = bool(bspec.get("decentral", false))
		var is_ring_ok: bool = bool(bspec.get("ring_ok", false))
		var native_slant: String = String(bspec.get("slant", ""))
		var is_slant_ok: bool = bool(bspec.get("slant_ok", false))

		# Decide whether this zone runs in decentral donut/ring mode OR slanted sliding-slope mode (mutually exclusive!).
		var ring_mode := false
		var slant_mode := ""
		if is_decentral:
			ring_mode = true
		elif native_slant != "":
			slant_mode = native_slant
			# Give glacier_slide / overhang_traverse occasional variety between switchback & diagonal while keeping corkscrew_descent strictly helix!
			if biome == "glacier_slide" and rng.randf() < 0.25:
				slant_mode = "diagonal"
			elif biome == "overhang_traverse" and rng.randf() < 0.45:
				slant_mode = "switchback"
		elif not use_short:
			if slant_streak > 0 and slant_streak < 2 and is_slant_ok:
				slant_mode = active_slant_mode if active_slant_mode != "" else (["switchback", "helix", "diagonal"][rng.randi_range(0, 2)])
			elif ring_streak > 0 and ring_streak < 3 and is_ring_ok:
				ring_mode = true
			elif ring_streak == 0 and slant_streak == 0 and zone_idx >= 1:
				var want_slant := is_slant_ok and rng.randf() < (0.50 if zones_since_slant >= 3 else 0.30)
				var want_ring := is_ring_ok and rng.randf() < (0.50 if zones_since_ring >= 3 else 0.30)
				if want_slant and (not want_ring or zones_since_slant >= zones_since_ring):
					slant_mode = ["switchback", "helix", "diagonal"][rng.randi_range(0, 2)]
				elif want_ring:
					ring_mode = true

		if ring_mode:
			ring_streak += 1
			zones_since_ring = 0
		else:
			ring_streak = 0
			zones_since_ring += 1

		if slant_mode != "":
			if slant_streak == 0:
				active_slant_dir = fposmod(axis + rng.randf_range(-0.6, 0.6), TAU)
			else:
				# On a chained 2nd slanted zone, pivot cleanly or keep spiraling!
				active_slant_dir = fposmod(active_slant_dir + (0.0 if slant_mode == "helix" else PI + rng.randf_range(-0.55, 0.55)), TAU)
			active_slant_mode = slant_mode
			slant_streak += 1
			zones_since_slant = 0
		else:
			slant_streak = 0
			active_slant_mode = ""
			zones_since_slant += 1

		if b_density == "sparse":
			density_balance += 1
		elif b_density == "dense":
			density_balance -= 1

		prev_biome = biome
		prev_family = b_family
		prev_density = b_density
		use_counts[biome] = int(use_counts.get(biome, 0)) + 1
		recent_biomes.append(biome)
		if recent_biomes.size() > 4:
			recent_biomes.remove_at(0)

		if zone_idx > 0:
			axis = fposmod(axis + rng.randf_range(1.55, 2.75), TAU)
		schedule.append({
			"zone": zone_idx,
			"biome": biome,
			"start_depth": cursor,
			"end_depth": cursor + span,
			"span": span,
			"axis": active_slant_dir if slant_mode != "" else axis,
			"ring_mode": ring_mode,
			"slant_mode": slant_mode,
			"slant_dir": active_slant_dir,
			"helix_sign": (1.0 if rng.randf() < 0.5 else -1.0),
		})
		cursor += span
		zone_idx += 1
	return schedule

func _pick_weighted_biome(pool: Array, rng: RandomNumberGenerator, prev_biome: String, prev_family: String, prev_density: String, recent_biomes: Array[String], use_counts: Dictionary, density_balance: int, ring_streak: int = 0, zones_since_ring: int = 0, slant_streak: int = 0, zones_since_slant: int = 0) -> String:
	var weights: Array[float] = []
	var total_weight := 0.0
	for raw_b in pool:
		var b := String(raw_b)
		if b == prev_biome:
			weights.append(0.0)
			continue
		var bspec: Dictionary = BIOME_SPECS[b]
		var b_family: String = String(bspec.get("family", "ruin"))
		var b_density: String = String(bspec.get("density", "medium"))
		var is_decentral: bool = bool(bspec.get("decentral", false))
		var is_ring_ok: bool = bool(bspec.get("ring_ok", false))
		var is_native_slant: bool = String(bspec.get("slant", "")) != ""
		var is_slant_ok: bool = bool(bspec.get("slant_ok", false))
		var w := 10.0

		# Strongly discourage repeats across a single run (especially within the last 4 zones).
		var times_used: int = int(use_counts.get(b, 0))
		if times_used > 0:
			w *= pow(0.32, float(times_used))
		if recent_biomes.has(b):
			w *= 0.08

		# Discourage visually similar or same-density biomes from appearing consecutively.
		if b_family == prev_family and not (ring_streak == 1 and b_family == "ring") and not (slant_streak == 1 and b_family == "slant"):
			w *= 0.14
		if b_density == prev_density:
			w *= 0.22

		# Ring-run & Slant-run continuity (mutually exclusive macro cave geometries!):
		if ring_streak == 1:
			if is_decentral or is_ring_ok:
				w *= 3.2
			else:
				w *= 0.35
		elif ring_streak == 2:
			if is_decentral or is_ring_ok:
				w *= 0.50
			else:
				w *= 1.8
		elif ring_streak >= 3:
			if is_decentral or is_ring_ok:
				w *= 0.16
			else:
				w *= 2.8
		elif slant_streak == 1:
			if is_native_slant or is_slant_ok:
				w *= 2.6
			elif is_decentral:
				w *= 0.30
			else:
				w *= 0.55
		elif slant_streak >= 2:
			if is_native_slant or is_slant_ok:
				w *= 0.25
			else:
				w *= 2.4
		else:
			if is_decentral:
				w *= 1.45 if zones_since_ring >= 2 else 1.15
			elif is_ring_ok and zones_since_ring >= 3:
				w *= 1.25
			if is_native_slant:
				w *= 1.65 if zones_since_slant >= 2 else 1.25
			elif is_slant_ok and zones_since_slant >= 3:
				w *= 1.25

		# Keep running sparse-vs-dense balance centered so Jolt body counts & pacing stay tight.
		if density_balance >= 1:
			if b_density == "dense":
				w *= 1.85
			elif b_density == "medium":
				w *= 1.25
			elif b_density == "sparse":
				w *= 0.30
		elif density_balance <= -1:
			if b_density == "sparse":
				w *= 1.85
			elif b_density == "medium":
				w *= 1.25
			elif b_density == "dense":
				w *= 0.30

		w = maxf(w, 0.01)
		weights.append(w)
		total_weight += w

	if total_weight <= 0.0:
		return String(pool[rng.randi_range(0, pool.size() - 1)])
	var roll := rng.randf_range(0.0, total_weight)
	var acc := 0.0
	for i in pool.size():
		acc += weights[i]
		if roll <= acc:
			return String(pool[i])
	return String(pool[pool.size() - 1])

func _is_near_any_checkpoint(pt: Vector3, checkpoints: Array, min_dist: float) -> bool:
	for cp in checkpoints:
		var kp: Vector3 = cp["kiln"] if cp is Dictionary else cp
		if pt.distance_to(kp) < min_dist:
			return true
	return false

func _scatter_bonus_pickups(pickups: Array, spots: Array[Vector3], checkpoints: Array, rng: RandomNumberGenerator, is_hero: bool) -> void:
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
		var pt := spots[idx] + Vector3(0.0, 1.35, 0.0)
		if not _is_near_any_checkpoint(pt, checkpoints, 28.0):
			pickups.append(pt)

# --- Continuous non-staircase outer cavern shell ---

func _build_shell(rng: RandomNumberGenerator, radius: float, top_y: float, bottom_y: float, biome_schedule: Array = []) -> Dictionary:
	var sides := 12
	var angles: Array[float] = []
	var vertex_mul: Array[float] = []
	var base_phase := rng.randf_range(0.0, TAU)
	var max_vm := 1.0
	for s in sides:
		var raw := base_phase + TAU * float(s) / float(sides) + rng.randf_range(-0.075, 0.075)
		angles.append(fposmod(raw, TAU))
		var vm := rng.randf_range(0.92, 1.08)
		vertex_mul.append(vm)
		max_vm = maxf(max_vm, vm)
	var pairs: Array = []
	for s in sides:
		pairs.append([angles[s], vertex_mul[s]])
	pairs.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	angles.clear()
	vertex_mul.clear()
	for p in pairs:
		angles.append(float(p[0]))
		vertex_mul.append(float(p[1]))

	# Enforce strict 2D convexity on the 12-gon cross-section so each facet's horizontal
	# width padding (+52m) always extends strictly behind neighboring facets into solid rock
	# and can never poke into the open cavern to create a corner catch-ledge.
	for _pass in 4:
		for s in sides:
			var prev_s := (s - 1 + sides) % sides
			var next_s := (s + 1) % sides
			var p_prev := Vector2(cos(angles[prev_s]) * vertex_mul[prev_s], sin(angles[prev_s]) * vertex_mul[prev_s])
			var p_next := Vector2(cos(angles[next_s]) * vertex_mul[next_s], sin(angles[next_s]) * vertex_mul[next_s])
			var dir := Vector2(cos(angles[s]), sin(angles[s]))
			var n_perp := Vector2(-dir.y, dir.x)
			var edge := p_next - p_prev
			var denom := edge.dot(n_perp)
			if absf(denom) > 0.0001:
				var u := clampf(-p_prev.dot(n_perp) / denom, 0.0, 1.0)
				var r_chord := (p_prev + edge * u).dot(dir)
				if vertex_mul[s] < r_chord * 1.025:
					vertex_mul[s] = r_chord * 1.025
	max_vm = 1.0
	for vm_v in vertex_mul:
		max_vm = maxf(max_vm, vm_v)

	# Biome-driven outer cavern radius & lateral-center (slant/switchback/helix) profile:
	# - Dense/claustrophobic biomes steeply funnel the outer cavern walls inward (<= 18° from vertical,
	#   i.e. >= 71° from horizontal — guaranteed too steep to walk, stand, or climb on!)
	# - Open abyss & ring biomes flare the walls out with variable diameters (1.12x-1.28x).
	# - Slanted biomes shift the cavern shaft laterally along diagonal, switchback (with vertical
	#   turnaround chamber), or helical corkscrew paths at ~59-63° sliding slopes (> 54° unwalkable!),
	#   with variable tunnel diameters (0.62x tight chute up to 1.06x wide overhanging cavern!).
	# - Spawn (y >= -55) and finish arena (near bottom_y) always sit at full 1.0 width.
	const MAX_INWARD_DR_PER_DH := 0.33  # >= 71.7° from horizontal for pure vertical narrowing
	const MAX_OUTWARD_DR_PER_DH := 0.45 # >= 65.8° overhang (downward-facing normal)

	var raw_knots: Array = [] # [y, mul, Vector2(cx, cz)]
	var cur_c := Vector2.ZERO
	raw_knots.append([top_y, 1.0, cur_c])
	raw_knots.append([-55.0, 1.0, cur_c])

	var finish_flare_y := bottom_y + 115.0
	var cores: Array = []
	var active_run: Dictionary = {}
	for zinfo in biome_schedule:
		var z_biome: String = String(zinfo["biome"])
		var bspec: Dictionary = BIOME_SPECS.get(z_biome, {})
		var z_ring: bool = bool(zinfo.get("ring_mode", bool(bspec.get("decentral", false))))
		var z_slant: String = String(zinfo.get("slant_mode", ""))
		var target_m: float = float(bspec.get("radius_mul", 1.0))
		if z_ring:
			# Variable outer ring diameter so some donut caverns feel tight & dramatic and others vast!
			target_m = clampf(maxf(target_m, 1.12) + rng.randf_range(-0.04, 0.12), 1.10, 1.28)
		elif z_slant != "":
			# Variable sloping-cave diameter: narrow chutes (~0.62x), mid tunnels (~0.82x), wide caverns (~1.06x)!
			var slant_width_roll := rng.randf()
			if slant_width_roll < 0.32:
				target_m = rng.randf_range(0.62, 0.74)
			elif slant_width_roll < 0.72:
				target_m = rng.randf_range(0.76, 0.90)
			else:
				target_m = rng.randf_range(0.92, 1.06)
		else:
			target_m = clampf(target_m + rng.randf_range(-0.035, 0.035), 0.56, 1.24)

		var z_top_y := -float(zinfo["start_depth"])
		var z_bot_y := -float(zinfo["end_depth"])
		if z_top_y <= finish_flare_y + 20.0:
			break
		var z_span := z_top_y - z_bot_y
		var entry_y := minf(z_top_y - minf(60.0, z_span * 0.28), -92.0)
		var exit_y := maxf(z_bot_y + minf(48.0, z_span * 0.20), finish_flare_y + 38.0)

		# Close any active ring run before a non-ring zone starts (so its center matches the vertical segment!).
		if not z_ring and not active_run.is_empty():
			_finalize_core_run(cores, active_run, radius, MAX_INWARD_DR_PER_DH, rng)
			active_run = {}

		if z_slant != "" and entry_y > exit_y + 110.0:
			var active_h := entry_y - exit_y
			var slant_dir_a: float = float(zinfo.get("slant_dir", float(zinfo["axis"])))
			# Gently bias diagonal drift back toward origin if the shaft already wandered far (> 130m).
			if cur_c.length() > 130.0 and z_slant == "diagonal":
				var to_home := atan2(-cur_c.y, -cur_c.x)
				slant_dir_a = to_home + rng.randf_range(-0.65, 0.65)
			var drift_vec := Vector2(cos(slant_dir_a), sin(slant_dir_a))
			var drift_rate := rng.randf_range(0.52, 0.60) # 59°-62.5° sliding floor slope (> 54° unwalkable!)

			# First level into the slanted tunnel's target diameter vertically so radius taper doesn't stack on top of drift.
			raw_knots.append([entry_y, target_m, cur_c])

			if z_slant == "switchback" and active_h >= 220.0:
				# Sketch 2: diagonal slide -> vertical turnaround chamber (with variable flared diameter!) -> reversed diagonal slide!
				var turn_h := clampf(active_h * 0.17, 56.0, 82.0)
				var leg_h := (active_h - turn_h) * 0.5
				var y_turn_top := entry_y - leg_h
				var y_turn_bot := y_turn_top - turn_h
				var turn_m := clampf(target_m + rng.randf_range(0.06, 0.16), 0.72, 1.14)
				var lower_m := clampf(target_m + rng.randf_range(-0.08, 0.08), 0.62, 1.06)
				var mid_c := cur_c + drift_vec * (leg_h * drift_rate)
				var end_c := mid_c - drift_vec * (leg_h * drift_rate)
				raw_knots.append([y_turn_top, turn_m, mid_c])
				raw_knots.append([y_turn_bot, turn_m, mid_c])
				raw_knots.append([exit_y, lower_m, end_c])
				cur_c = end_c
			elif z_slant == "helix" and active_h >= 200.0:
				# Circular staircase / helical corkscrew! Continuous smooth rotation of sliding floor + overhanging roof.
				var helix_sign: float = float(zinfo.get("helix_sign", 1.0))
				var turns := clampf(active_h / rng.randf_range(380.0, 460.0), 0.75, 1.25)
				var steps := clampi(int(round(turns * 8.0)), 6, 10)
				var total_ang := turns * TAU * helix_sign
				# Keep tangential drift rate |d(center)/dh| = R_helix * |dθ/dh| right at ~0.54 (61.6° sliding slope!)
				var r_helix := clampf((drift_rate * active_h) / maxf(0.5, absf(total_ang)), 36.0, 74.0)
				var start_theta := slant_dir_a - (PI * 0.5 * helix_sign)
				var pivot := cur_c - Vector2(cos(start_theta), sin(start_theta)) * r_helix
				# Pull pivot gently inward if it would orbit too far from world origin.
				if pivot.length() > 165.0:
					pivot = pivot.normalized() * 165.0
					start_theta = atan2(cur_c.y - pivot.y, cur_c.x - pivot.x)
					r_helix = clampf(cur_c.distance_to(pivot), 36.0, 74.0)
				var m_wave := rng.randf_range(-0.08, 0.08)
				for hi in range(1, steps + 1):
					var t := float(hi) / float(steps)
					var hy := lerpf(entry_y, exit_y, t)
					var th := start_theta + total_ang * t
					var hc := pivot + Vector2(cos(th), sin(th)) * r_helix
					var hm := clampf(target_m + sin(t * PI) * m_wave, 0.62, 1.08)
					raw_knots.append([hy, hm, hc])
					cur_c = hc
			else:
				# Sketch 1: clean single-direction diagonal slide shifting laterally, with optional subtle width taper!
				var end_c := cur_c + drift_vec * (active_h * drift_rate)
				var exit_m := clampf(target_m + rng.randf_range(-0.06, 0.06), 0.62, 1.06)
				raw_knots.append([exit_y, exit_m, end_c])
				cur_c = end_c
		else:
			if entry_y > exit_y + 30.0:
				raw_knots.append([entry_y, target_m, cur_c])
				raw_knots.append([exit_y, target_m, cur_c])
			elif entry_y > finish_flare_y + 25.0:
				raw_knots.append([(entry_y + exit_y) * 0.5, target_m, cur_c])

		# Merge contiguous ring_mode zones into ONE continuous multi-biome center spike at cur_c!
		if z_ring:
			var seg_top := minf(z_top_y - 8.0, -72.0)
			var seg_bot := maxf(z_bot_y + 10.0, finish_flare_y + 18.0)
			if active_run.is_empty():
				active_run = {
					"top_y": seg_top,
					"bot_y": seg_bot,
					"biomes": [z_biome],
					"center": cur_c,
					"outer_mul": target_m,
				}
			else:
				active_run["bot_y"] = minf(float(active_run["bot_y"]), seg_bot)
				active_run["outer_mul"] = minf(float(active_run["outer_mul"]), target_m)
				(active_run["biomes"] as Array).append(z_biome)
	if not active_run.is_empty():
		_finalize_core_run(cores, active_run, radius, MAX_INWARD_DR_PER_DH, rng)

	raw_knots.append([finish_flare_y, 1.0, cur_c])
	raw_knots.append([bottom_y, 1.0, cur_c])

	# Sort descending by Y and drop near-duplicate vertical knots (< 32m apart) to keep shell body count lean.
	raw_knots.sort_custom(func(a, b): return float(a[0]) > float(b[0]))
	var tier_y: Array[float] = []
	var tier_mul: Array[float] = []
	var tier_center: Array[Vector2] = []
	for kn in raw_knots:
		var ky := float(kn[0])
		var km := float(kn[1])
		var kc: Vector2 = kn[2]
		if tier_y.is_empty():
			tier_y.append(ky)
			tier_mul.append(km)
			tier_center.append(kc)
		else:
			var prev_y := tier_y[tier_y.size() - 1]
			if prev_y - ky >= 32.0:
				tier_y.append(ky)
				tier_mul.append(km)
				tier_center.append(kc)
			elif ky == bottom_y:
				tier_y[tier_y.size() - 1] = bottom_y
				tier_mul[tier_mul.size() - 1] = 1.0
				tier_center[tier_center.size() - 1] = kc

	# Enforce hard unclimbable slope limits across EVERY tier transition:
	# 1) Cap lateral drift rate <= 0.58 (~59.9° from horizontal) even after knot merging/helix clamping.
	# 2) Cap combined inward rate (drift + radius narrowing) <= 0.66 (>= 56.6° from horizontal — strictly > 54° unwalkable!).
	var max_v_r := radius * max_vm
	for k in range(0, tier_y.size() - 1):
		var dh := maxf(1.0, tier_y[k] - tier_y[k + 1])
		var dc := tier_center[k + 1] - tier_center[k]
		var max_dc := dh * 0.58
		if dc.length() > max_dc:
			var clamped_dc := dc.normalized() * max_dc
			var shift := clamped_dc - dc
			for j in range(k + 1, tier_center.size()):
				tier_center[j] += shift
	for _pass in 2:
		tier_mul[0] = 1.0
		if tier_mul.size() > 1:
			tier_mul[1] = 1.0
		tier_mul[tier_mul.size() - 1] = 1.0
		for k in range(tier_y.size() - 2, 1, -1):
			var dh := maxf(1.0, tier_y[k] - tier_y[k + 1])
			var seg_drift := (tier_center[k + 1] - tier_center[k]).length() / dh
			var inward_budget := maxf(0.0, (0.65 - seg_drift) if seg_drift > 0.08 else MAX_INWARD_DR_PER_DH)
			var max_drop := (dh * inward_budget) / max_v_r
			var max_rise := (dh * MAX_OUTWARD_DR_PER_DH) / max_v_r
			tier_mul[k] = clampf(tier_mul[k], tier_mul[k + 1] - max_rise, tier_mul[k + 1] + max_drop)
		for k in range(0, tier_y.size() - 1):
			var dh := maxf(1.0, tier_y[k] - tier_y[k + 1])
			var seg_drift := (tier_center[k + 1] - tier_center[k]).length() / dh
			var inward_budget := maxf(0.0, (0.65 - seg_drift) if seg_drift > 0.08 else MAX_INWARD_DR_PER_DH)
			var max_drop := (dh * inward_budget) / max_v_r
			var max_rise := (dh * MAX_OUTWARD_DR_PER_DH) / max_v_r
			tier_mul[k + 1] = clampf(tier_mul[k + 1], tier_mul[k] - max_drop, tier_mul[k] + max_rise)

	# Simplify nearly collinear middle knots (same radius slope AND same center drift vector) so straight spans use 1 clean slab!
	var opt_y: Array[float] = [tier_y[0]]
	var opt_m: Array[float] = [tier_mul[0]]
	var opt_c: Array[Vector2] = [tier_center[0]]
	for k in range(1, tier_y.size() - 1):
		var y_prev := opt_y[opt_y.size() - 1]
		var m_prev := opt_m[opt_m.size() - 1]
		var c_prev := opt_c[opt_c.size() - 1]
		var y_cur := tier_y[k]
		var m_cur := tier_mul[k]
		var c_cur := tier_center[k]
		var y_next := tier_y[k + 1]
		var m_next := tier_mul[k + 1]
		var c_next := tier_center[k + 1]
		var dh1 := maxf(1.0, y_prev - y_cur)
		var dh2 := maxf(1.0, y_cur - y_next)
		var s1 := (m_prev - m_cur) / dh1
		var s2 := (m_cur - m_next) / dh2
		var cd1 := (c_cur - c_prev) / dh1
		var cd2 := (c_next - c_cur) / dh2
		if absf(s1 - s2) * radius > 0.012 or (cd1 - cd2).length() > 0.025 or (y_prev - y_next) > 420.0:
			opt_y.append(y_cur)
			opt_m.append(m_cur)
			opt_c.append(c_cur)
	opt_y.append(tier_y[tier_y.size() - 1])
	opt_m.append(tier_mul[tier_mul.size() - 1])
	opt_c.append(tier_center[tier_center.size() - 1])

	var max_r := radius
	for k in opt_m.size():
		var c_len := opt_c[k].length()
		for vm in vertex_mul:
			max_r = maxf(max_r, c_len + radius * vm * opt_m[k])

	var shell := {
		"radius": radius,
		"sides": sides,
		"angles": angles,
		"vertex_mul": vertex_mul,
		"tier_y": opt_y,
		"tier_mul": opt_m,
		"tier_center": opt_c,
		"top_y": top_y,
		"bottom_y": bottom_y,
		"max_radius": max_r,
		"cores": cores,
	}
	# Re-sync each center spike's (cx, cz) to the final conditioned shaft center so it stays dead-centered!
	for core in cores:
		core["center"] = _shell_center(shell, float(core["mid_y"]))
	return shell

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

func _shell_center(shell: Dictionary, y: float) -> Vector2:
	var ys: Array = shell["tier_y"]
	var cs: Array = shell.get("tier_center", [])
	if cs.is_empty():
		return Vector2.ZERO
	if y >= float(ys[0]):
		return cs[0]
	for k in range(ys.size() - 1):
		var y0: float = ys[k]
		var y1: float = ys[k + 1]
		if y <= y0 and y >= y1:
			var t := clampf((y0 - y) / maxf(0.001, y0 - y1), 0.0, 1.0)
			return (cs[k] as Vector2).lerp(cs[k + 1] as Vector2, t)
	return cs[cs.size() - 1]

func _center_pt(shell: Dictionary, y: float) -> Vector3:
	var c := _shell_center(shell, y)
	return Vector3(c.x, y, c.y)

func _shell_drift_at(shell: Dictionary, y: float) -> Vector2:
	# Returns horizontal shaft drift per meter of descent (dc / dh):
	# - +drift points toward the OVERHANGING CLIMBABLE ROOF wall
	# - -drift points toward the SLIDING FLOOR wall!
	var ys: Array = shell["tier_y"]
	var cs: Array = shell.get("tier_center", [])
	if cs.size() < 2:
		return Vector2.ZERO
	for k in range(ys.size() - 1):
		var y0: float = ys[k]
		var y1: float = ys[k + 1]
		if y <= y0 and y >= y1:
			var dh := maxf(1.0, y0 - y1)
			return ((cs[k + 1] as Vector2) - (cs[k] as Vector2)) / dh
	return Vector2.ZERO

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
	var c := _shell_center(shell, y)
	return Vector3(c.x + cos(angle) * r, y, c.y + sin(angle) * r)

func _finalize_core_run(cores: Array, run: Dictionary, radius: float, max_inward_slope: float, rng: RandomNumberGenerator) -> void:
	var core_top_y: float = float(run["top_y"])
	var core_bot_y: float = float(run["bot_y"])
	var core_h := core_top_y - core_bot_y
	if core_h < 220.0:
		return
	var outer_mul: float = float(run.get("outer_mul", 1.18))
	# Variable diameter width per center spike: slender spire (~0.22x), mid monolith (~0.34x), or colossal core (~0.46x),
	# plus subtle organic elliptical aspect variation (0.86x..1.16x) while always leaving >= 62m navigable ring canyon!
	var width_roll := rng.randf()
	var target_ratio := rng.randf_range(0.22, 0.29) if width_roll < 0.30 else (rng.randf_range(0.30, 0.39) if width_roll < 0.72 else rng.randf_range(0.40, 0.48))
	var aspect := rng.randf_range(0.86, 1.16)
	var max_aspect := maxf(aspect, 1.0 / aspect)
	var max_clearance_r := maxf(28.0, (radius * outer_mul * 0.92 - 60.0) / (1.07 * max_aspect))
	var desired_r := clampf(radius * target_ratio, 26.0, minf(72.0, max_clearance_r))

	# Scale cone height proportionally to the widest elliptical radius so even colossal cores stay >= 71.7° unclimbable!
	var needed_top_h := (desired_r * max_aspect * 1.07) / max_inward_slope
	var max_top_h := minf(245.0, core_h * 0.38)
	var top_cone_h := clampf(maxf(needed_top_h, minf(140.0, core_h * 0.26)), 75.0, max_top_h)
	var bot_cone_h := clampf(minf(top_cone_h * 0.88, core_h * 0.30), 65.0, 195.0)
	var max_cone_r := (top_cone_h * max_inward_slope) / (1.07 * max_aspect)
	var core_r := clampf(minf(desired_r, max_cone_r), 24.0, 72.0)
	var core_rx := core_r * aspect
	var core_rz := core_r / aspect
	var core_center: Vector2 = run.get("center", Vector2.ZERO)

	var biomes_arr: Array = run["biomes"]
	cores.append({
		"biome": String(biomes_arr[0]),
		"biomes": biomes_arr,
		"top_y": core_top_y,
		"bot_y": core_bot_y,
		"shoulder_hi_y": core_top_y - top_cone_h,
		"shoulder_lo_y": core_bot_y + bot_cone_h,
		"top_cone_h": top_cone_h,
		"bot_cone_h": bot_cone_h,
		"mid_y": (core_top_y + core_bot_y) * 0.5,
		"height": core_h,
		"radius": core_r,
		"radius_x": core_rx,
		"radius_z": core_rz,
		"center": core_center,
		"yaw": rng.randf_range(0.0, TAU),
	})

func _core_at_y(shell: Dictionary, y: float) -> Dictionary:
	for c in shell.get("cores", []):
		if y <= float(c["top_y"]) and y >= float(c["bot_y"]):
			return c
	return {}

func _core_radius(shell: Dictionary, angle: float, y: float) -> float:
	var c := _core_at_y(shell, y)
	if c.is_empty():
		return 0.0
	var top_y: float = float(c["top_y"])
	var bot_y: float = float(c["bot_y"])
	var sh_hi: float = float(c.get("shoulder_hi_y", top_y - float(c["height"]) * 0.32))
	var sh_lo: float = float(c.get("shoulder_lo_y", bot_y + float(c["height"]) * 0.28))
	var prof := 1.0
	if y > sh_hi:
		prof = clampf((top_y - y) / maxf(1.0, top_y - sh_hi), 0.0, 1.0)
	elif y < sh_lo:
		prof = clampf((y - bot_y) / maxf(1.0, sh_lo - bot_y), 0.0, 1.0)
	if prof <= 0.001:
		return 0.0

	var rx: float = float(c.get("radius_x", c["radius"])) * prof
	var rz: float = float(c.get("radius_z", c["radius"])) * prof
	var sides := CORE_SPIKE_VM.size()
	var local_a := fposmod(angle + float(c["yaw"]), TAU)
	var step := TAU / float(sides)
	var seg := int(floor(local_a / step)) % sides
	var next_seg := (seg + 1) % sides
	var a0 := float(seg) * step
	var a1 := float(next_seg) * step
	var p0 := Vector2(cos(a0) * rx * float(CORE_SPIKE_VM[seg]), sin(a0) * rz * float(CORE_SPIKE_VM[seg]))
	var p1 := Vector2(cos(a1) * rx * float(CORE_SPIKE_VM[next_seg]), sin(a1) * rz * float(CORE_SPIKE_VM[next_seg]))
	var d := Vector2(cos(local_a), sin(local_a))
	var n := Vector2(-d.y, d.x)
	var edge := p1 - p0
	var denom := edge.dot(n)
	if absf(denom) < 0.0001:
		return (p0.length() + p1.length()) * 0.5
	var u := clampf(-p0.dot(n) / denom, 0.0, 1.0)
	return (p0 + edge * u).dot(d)

func _core_point(shell: Dictionary, angle: float, y: float, outset: float = 0.0) -> Vector3:
	var r := _core_radius(shell, angle, y) + outset
	var c := _core_at_y(shell, y)
	var cc: Vector2 = c.get("center", _shell_center(shell, y)) if not c.is_empty() else _shell_center(shell, y)
	return Vector3(cc.x + cos(angle) * r, y, cc.y + sin(angle) * r)

func _core_abutment(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, prominence: float, size_mul: float = 1.0, orderly: bool = false) -> Vector3:
	# Mirrors _wall_abutment on the INNER center spike cliff face: deeply embeds into the core rock and
	# cantilevers outward into the open annular ring canyon!
	var cr := _core_radius(shell, angle, y)
	var wr := _wall_radius(shell, angle, y)
	var ring_gap := maxf(24.0, wr - cr)
	if cr < 12.0:
		# Near the pointed top/bottom tip of the spike, fall back cleanly to an outer-wall ledge.
		return _wall_abutment(pieces, shell, rng, angle, y, minf(prominence + 8.0, wr * 0.34), size_mul, false, orderly)

	var eff_prom := minf(prominence, ring_gap * 0.36)
	var core_in := _core_point(shell, angle, y, -minf(12.0, cr * 0.45))
	var deck_pt := _core_point(shell, angle, y, eff_prom)
	var lower_cr := _core_radius(shell, angle, y - 34.0 * size_mul)
	var lower_in := _core_point(shell, angle, y - 34.0 * size_mul, -minf(8.0, lower_cr * 0.4)) if lower_cr >= 10.0 else core_in + Vector3(0.0, -18.0, 0.0)
	var yaw := _yaw_radial(angle + PI)

	_box_between(pieces, core_in + Vector3(0.0, -3.4, 0.0), deck_pt + Vector3(0.0, -3.4, 0.0), 17.0 * size_mul, 6.2)
	_box_between(pieces, lower_in, deck_pt + Vector3(0.0, -4.8, 0.0), 12.0 * size_mul, 7.6)
	_monumental_plaza(pieces, rng, deck_pt + Vector3(0.0, 0.25, 0.0), yaw, 2.35 * size_mul, 1 if orderly else 0, orderly)
	if not orderly:
		var rock_pos := _core_point(shell, angle, y - 7.5, -2.5)
		pieces.append(_rock_piece(ROCKS[rng.randi() % ROCKS.size()], rock_pos, _rock_tumble(rock_pos, rng), _rock_scale(Vector3(2.4, 2.6, 2.4) * size_mul, rng), rng))
	return deck_pt

func _add_visible_shell(pieces: Array, shell: Dictionary) -> void:
	var sides: int = shell["sides"]
	var angles: Array = shell["angles"]
	var vm: Array = shell["vertex_mul"]
	var ys: Array = shell["tier_y"]
	var ms: Array = shell["tier_mul"]
	var cs: Array = shell.get("tier_center", [])
	var base_r: float = shell["radius"]
	var thickness := 26.0

	for k in range(ys.size() - 1):
		var y0: float = ys[k]
		var y1: float = ys[k + 1]
		var m0: float = ms[k]
		var m1: float = ms[k + 1]
		var c0: Vector2 = cs[k] if k < cs.size() else Vector2.ZERO
		var c1: Vector2 = cs[k + 1] if k + 1 < cs.size() else Vector2.ZERO
		var dh_here := maxf(1.0, y0 - y1)
		var s_here := (m0 - m1) / dh_here
		var dc_here := (c0 - c1) / dh_here
		var s_above := s_here
		var dc_above := dc_here
		if k > 0:
			var dh_a := maxf(1.0, float(ys[k - 1]) - y0)
			s_above = (float(ms[k - 1]) - m0) / dh_a
			dc_above = ((cs[k - 1] as Vector2) - c0) / dh_a if k < cs.size() else Vector2.ZERO
		var s_below := s_here
		var dc_below := dc_here
		if k < ys.size() - 2:
			var dh_b := maxf(1.0, y1 - float(ys[k + 2]))
			s_below = (m1 - float(ms[k + 2])) / dh_b
			dc_below = (c1 - (cs[k + 2] as Vector2)) / dh_b if k + 2 < cs.size() else Vector2.ZERO

		for s in sides:
			var next_s := (s + 1) % sides
			var a0: float = angles[s]
			var a1: float = angles[next_s]
			var r0_u := base_r * float(vm[s])
			var r1_u := base_r * float(vm[next_s])
			var p0_top := Vector3(c0.x + cos(a0) * r0_u * m0, y0, c0.y + sin(a0) * r0_u * m0)
			var p1_top := Vector3(c0.x + cos(a1) * r1_u * m0, y0, c0.y + sin(a1) * r1_u * m0)
			var p0_bot := Vector3(c1.x + cos(a0) * r0_u * m1, y1, c1.y + sin(a0) * r0_u * m1)
			var p1_bot := Vector3(c1.x + cos(a1) * r1_u * m1, y1, c1.y + sin(a1) * r1_u * m1)

			# Exact coplanar parallelogram axes: top & bottom chords are parallel for any (c0, c1, m0, m1),
			# so x_axis = chord, z_axis = exact plane normal (outward), y_axis = in-plane perpendicular!
			var mid_top := (p0_top + p1_top) * 0.5
			var mid_bot := (p0_bot + p1_bot) * 0.5
			var mid_all := (mid_top + mid_bot) * 0.5
			var up_vec := mid_top - mid_bot
			var chord_top := p1_top - p0_top
			var chord_bot := p1_bot - p0_bot
			var x_axis := chord_top.normalized()
			var z_axis := x_axis.cross(up_vec).normalized()
			if z_axis.dot(Vector3(mid_top.x - c0.x, 0.0, mid_top.z - c0.y)) < 0.0:
				z_axis = -z_axis
				x_axis = -x_axis
			var y_axis := z_axis.cross(x_axis).normalized()
			if y_axis.y < 0.0:
				y_axis = -y_axis
				x_axis = -x_axis

			# Per-facet convex vs concave mitering (handles radius funnels AND slanted/switchback/helical bends cleanly!):
			# - Concave crease: extend 10.0m cleanly behind the neighboring slab's solid rock.
			# - Coplanar seam: tiny 0.5m coplanar overlap.
			# - Convex crease (e.g. inward slope -> vertical/outward wall, or vertical -> outward flare):
			#   lower slab stops flush at crease (pad_top = 0.0) while upper slab extends 0.75m past the crease
			#   (pad_bot = 0.75), burying the lower slab's upward-facing top edge cleanly behind solid rock so
			#   any tiny lip faces strictly downward (harmless overhang) and a sliding player can never catch an upward ledge!
			var n_out := Vector2(z_axis.x, z_axis.z).normalized()
			var d_facet := maxf(1.0, (Vector2(mid_top.x - c0.x, mid_top.z - c0.y).dot(n_out)) / maxf(0.001, m0))
			var f_here := s_here * d_facet + dc_here.dot(n_out)
			var f_above := s_above * d_facet + dc_above.dot(n_out)
			var f_below := s_below * d_facet + dc_below.dot(n_out)
			var pad_top := 10.0 if f_here > f_above + 0.002 else (0.5 if f_here >= f_above - 0.0001 else 0.0)
			var pad_bot := 10.0 if f_below > f_here + 0.002 else (0.5 if f_below >= f_here - 0.0001 else 0.75)

			var shear_x := absf(up_vec.dot(x_axis))
			var width := maxf(chord_top.length(), chord_bot.length()) + shear_x + 52.0
			var height_len := absf(up_vec.dot(y_axis))
			var basis := Basis(x_axis, y_axis, z_axis).orthonormalized()
			var origin := mid_all + z_axis * (thickness * 0.5) - y_axis * (height_len * 0.5 + pad_bot)
			var xform := Transform3D(basis * Basis.from_scale(Vector3(width, (height_len + pad_top + pad_bot) * 0.5, thickness)), origin)
			pieces.append(_xpiece(TALL_CUBE, xform, "biome_shell"))

	var top_y: float = shell["top_y"]
	var bottom_y: float = shell["bottom_y"]
	var max_r: float = shell["max_radius"]
	# Spawn modular double-tapered center spikes with variable elliptical diameters (only 3 StaticBody3Ds
	# even across a 1,350m continuous 3-biome ring!), plus structural shoulder braces every ~320m into the outer wall.
	for core in shell.get("cores", []):
		var sh_hi: float = float(core["shoulder_hi_y"])
		var sh_lo: float = float(core["shoulder_lo_y"])
		var top_cone_h: float = float(core["top_cone_h"])
		var bot_cone_h: float = float(core["bot_cone_h"])
		var shaft_h := maxf(10.0, sh_hi - sh_lo)
		var shaft_mid := (sh_hi + sh_lo) * 0.5
		var core_rx: float = float(core.get("radius_x", core["radius"]))
		var core_rz: float = float(core.get("radius_z", core["radius"]))
		var cc: Vector2 = core.get("center", Vector2.ZERO)
		var yaw: float = float(core["yaw"])
		pieces.append(_piece_v(PROC_CORE_TOP, Vector3(cc.x, sh_hi, cc.y), Vector3(0.0, yaw, 0.0), Vector3(core_rx, top_cone_h, core_rz), "biome_shell"))
		pieces.append(_piece_v(PROC_CORE_SHAFT, Vector3(cc.x, shaft_mid, cc.y), Vector3(0.0, yaw, 0.0), Vector3(core_rx, shaft_h, core_rz), "biome_shell"))
		pieces.append(_piece_v(PROC_CORE_BOT, Vector3(cc.x, sh_lo, cc.y), Vector3(0.0, yaw, 0.0), Vector3(core_rx, bot_cone_h, core_rz), "biome_shell"))

		var brace_count := maxi(2, int(round(shaft_h / 320.0)) + 1)
		for b_i in brace_count:
			var t := float(b_i) / float(maxi(1, brace_count - 1))
			var by := lerpf(sh_hi - 18.0, sh_lo + 18.0, t)
			var ba := fposmod(yaw + float(b_i) * (PI * 0.5), TAU)
			for side_s in [0.0, PI]:
				var sa := fposmod(ba + side_s, TAU)
				var c_in := _core_point(shell, sa, by, -10.0)
				var w_in := _wall_point(shell, sa, by - 14.0, -12.0)
				_box_between(pieces, c_in, w_in, 12.0, 8.5)

	var c_top := _shell_center(shell, top_y)
	pieces.append(_piece_v(TALL_CUBE, Vector3(c_top.x, top_y, c_top.y), Vector3.ZERO, Vector3(max_r * 2.3, 8.0, max_r * 2.3), "biome_shell"))
	for roof_i in 2:
		var roof_r := base_r * (0.28 + 0.36 * float(roof_i))
		var roof_count := 6 + roof_i * 4
		for s in roof_count:
			var ra := TAU * float(s) / float(roof_count)
			var roof_y_sep := -float((s + roof_i * 2) % 4) * 0.42
			var rpos := Vector3(c_top.x + cos(ra) * roof_r, top_y - 2.0 + roof_y_sep, c_top.y + sin(ra) * roof_r)
			pieces.append(_rock_piece(ROCKS[1], rpos, _rock_tumble(rpos), _rock_scale(Vector3(3.2, 2.4, 3.2), null, rpos)))

	var c_bot := _shell_center(shell, bottom_y)
	pieces.append(_piece_v(TALL_CUBE, Vector3(c_bot.x, bottom_y - 16.0, c_bot.y), Vector3.ZERO, Vector3(max_r * 2.3, 8.0, max_r * 2.3), "biome_shell"))
	# Keep perimeter rubble hugging the outer cavern wall so the central finish arena stays wide open and readable.
	var rim_r := base_r * 0.84
	for s in 8:
		var fa := TAU * float(s) / 8.0 + 0.2
		var fpos := Vector3(c_bot.x + cos(fa) * rim_r, bottom_y + 1.5, c_bot.y + sin(fa) * rim_r)
		pieces.append(_rock_piece(ROCKS[1], fpos, _rock_tumble(fpos), _rock_scale(Vector3(3.0, 2.8, 3.0), null, fpos)))

# --- Guaranteed-clear Spawn Overlook & Varied Central Finish Arenas (no blue Pyrelight at either!) ---

func _add_spawn_terrace(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float) -> Vector3:
	var wall_out := _wall_point(shell, angle, y, -16.0)
	var stand := _wall_point(shell, angle, y, 44.0)
	var lower_wall := _wall_point(shell, angle, y - 42.0, -10.0)
	_box_between(pieces, wall_out + Vector3(0.0, -6.5, 0.0), stand + Vector3(0.0, -6.5, 0.0), 22.0, 10.0)
	_box_between(pieces, lower_wall, stand + Vector3(0.0, -8.0, 0.0), 16.0, 11.0)
	var sp_rock := _wall_point(shell, angle, y - 16.0, -6.0)
	pieces.append(_rock_piece(ROCKS[1], sp_rock, _rock_tumble(sp_rock, rng), _rock_scale(Vector3(1.8, 1.8, 1.8), rng), rng))
	_monumental_plaza(pieces, rng, stand + Vector3(0.0, -0.15, 0.0), _yaw_radial(angle), 2.1, 1, true)
	_add_cliff_formation(pieces, shell, rng, angle + 0.85, y - 14.0, 1.3, "sanctum_cloister")
	_add_cliff_formation(pieces, shell, rng, angle - 0.85, y - 18.0, 1.3, "sanctum_cloister")
	return stand

func _add_finish_sanctuary(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, finish_y: float, bottom_y: float) -> Dictionary:
	var arena: String = FINISH_ARENAS[rng.randi_range(0, FINISH_ARENAS.size() - 1)]
	var fc := _shell_center(shell, finish_y)
	var fc3 := Vector3(fc.x, 0.0, fc.y)
	var center := Vector3(fc.x, finish_y, fc.y)
	var finish_radius := 18.0

	# Central raised circular finish dais seated cleanly onto the cavern floor (top flush at finish_y).
	pieces.append(_piece_v(TALL_CUBE, Vector3(fc.x, bottom_y - 0.2, fc.y), Vector3(0.0, angle, 0.0), Vector3(34.0, (finish_y - bottom_y) * 0.5 + 0.1, 34.0)))
	pieces.append(_piece_v(DECK, Vector3(fc.x, finish_y - 3.6, fc.y), Vector3(0.0, angle, 0.0), Vector3(3.15, 13.0, 3.15)))

	match arena:
		"sunken_rotunda":
			pieces.append(_piece_v(DECK, Vector3(fc.x, bottom_y - 0.5, fc.y), Vector3(0.0, angle + 0.4, 0.0), Vector3(6.2, 15.0, 6.2)))
			for i in 4:
				var a := fposmod(angle + float(i) * (PI * 0.5), TAU)
				var wall_pt := _wall_point(shell, a, finish_y + 18.0, -10.0)
				var rim_pt := fc3 + Vector3(cos(a) * 34.0, finish_y - 0.5, sin(a) * 34.0)
				_viaduct_span(pieces, rng, wall_pt, rim_pt, 16.0, 6.2, true, 0.0)
				_grounded_arch(pieces, ARCHES[2], fc3 + Vector3(cos(a) * 34.0, finish_y, sin(a) * 34.0), _yaw_radial(a), 16.0, 1.15)
			var temple_a := fposmod(angle + PI, TAU)
			pieces.append(_piece_v(CHAMBER, fc3 + Vector3(cos(temple_a) * 48.0, finish_y - 5.5, sin(temple_a) * 48.0), Vector3(0.0, _yaw_radial(temple_a), 0.0), Vector3(1.6, 1.6, 1.6)))
		"colossus_ring":
			for i in 6:
				var a := fposmod(angle + float(i) * (TAU / 6.0), TAU)
				var pillar_pos := fc3 + Vector3(cos(a) * 48.0, bottom_y - 2.0, sin(a) * 48.0)
				pieces.append(_piece_v(TOWER, pillar_pos, Vector3(0.0, _yaw_radial(a), 0.0), Vector3(3.0, 2.35, 3.0)))
				_box_between(pieces, _wall_point(shell, a, finish_y + 28.0, -8.0), fc3 + Vector3(cos(a) * 48.0, finish_y + 38.0, sin(a) * 48.0), 13.0, 8.0)
				pieces.append(_piece_v(RAMPS[2], fc3 + Vector3(cos(a) * 31.0, bottom_y - 0.35, sin(a) * 31.0), Vector3(0.0, _yaw_radial(a + PI), 0.0), Vector3(6.2, 4.2, 6.2)))
		"twin_bridge_crucible":
			for i in 4:
				var a := fposmod(angle + float(i) * (PI * 0.5), TAU)
				var wall_hi := _wall_point(shell, a, finish_y + 42.0, -8.0)
				var rim_pt := fc3 + Vector3(cos(a) * 24.0, finish_y + 1.0, sin(a) * 24.0)
				if i % 2 == 0:
					_pipe_between(pieces, wall_hi, rim_pt, 4.2)
				else:
					_viaduct_span(pieces, rng, _wall_point(shell, a, finish_y + 22.0, -8.0), rim_pt + Vector3(0.0, -1.0, 0.0), 14.0, 5.4, false, 0.0)
				var diag := fposmod(a + PI * 0.25, TAU)
				pieces.append(_piece_v(RAMPS[1], fc3 + Vector3(cos(diag) * 28.0, bottom_y - 0.35, sin(diag) * 28.0), Vector3(0.0, _yaw_radial(diag + PI), 0.0), Vector3(6.0, 4.2, 6.0)))
				pieces.append(_piece_v(TOWER, fc3 + Vector3(cos(diag) * 56.0, bottom_y - 2.0, sin(diag) * 56.0), Vector3(0.0, _yaw_radial(diag), 0.0), Vector3(2.8, 1.9, 2.8)))
		_:
			for i in 6:
				var a := fposmod(angle + float(i) * (TAU / 6.0), TAU)
				pieces.append(_piece_v(ROOTS, fc3 + Vector3(cos(a) * 74.0, bottom_y + 16.0, sin(a) * 74.0), Vector3(-0.14, _yaw_radial(a), 0.0), Vector3(3.8, 4.4, 3.6)))
				if i % 2 == 0:
					pieces.append(_piece_v(RAMPS[0], fc3 + Vector3(cos(a) * 30.0, bottom_y - 0.35, sin(a) * 30.0), Vector3(0.0, _yaw_radial(a + PI), 0.0), Vector3(5.8, 4.2, 5.8)))
				else:
					pieces.append(_piece_v(CORPSES_STANDING[i % CORPSES_STANDING.size()], fc3 + Vector3(cos(a) * 30.0, bottom_y + 0.1, sin(a) * 30.0), Vector3(0.0, _yaw_radial(a + PI), 0.0), Vector3(1.35, 1.35, 1.35)))
					pieces.append(_piece_v(SHRUB_MESH, fc3 + Vector3(cos(a + 0.14) * 32.0, bottom_y + 0.05, sin(a + 0.14) * 32.0), Vector3(0.0, a, 0.0), Vector3(1.6, 1.5, 1.6)))
			_viaduct_span(pieces, rng, _wall_point(shell, angle, finish_y + 24.0, -8.0), fc3 + Vector3(cos(angle) * 28.0, finish_y, sin(angle) * 28.0), 16.0, 5.8, true, 0.0)

	# Glowing flower carpet circling the central golden finish altar (0 physics bodies).
	var flowers: Array = []
	for i in 22:
		var fa := TAU * float(i) / 22.0 + rng.randf_range(-0.14, 0.14)
		var fr := rng.randf_range(4.2, 15.8)
		var use_l := (i % 2 == 0)
		var pool: Array = KILN_PLANTS_L if use_l else KILN_PLANTS_S
		flowers.append({
			"path": pool[rng.randi_range(0, pool.size() - 1)],
			"offset": Vector3(cos(fa) * fr, 0.02, sin(fa) * fr),
			"yaw": rng.randf_range(0.0, TAU),
			"scale": rng.randf_range(1.25, 2.05),
		})

	return {
		"center": center,
		"radius": finish_radius,
		"arena": arena,
		"flowers": flowers,
	}

# --- Monumental building blocks ---

func _monumental_plaza(pieces: Array, rng: RandomNumberGenerator, top_center: Vector3, yaw: float, radius_mul: float, style: int, keep_clear_top: bool = false) -> void:
	var drum_h := 9.5 * clampf(radius_mul * 0.45, 0.85, 1.4)
	var deck_sep := _micro_z_sep(top_center, 41.3, 0.12)
	pieces.append(_piece_v(DECK, top_center + Vector3(0.0, -drum_h * 0.27 - 0.05 + deck_sep, 0.0), Vector3(0.0, yaw, 0.0), Vector3(radius_mul, drum_h, radius_mul)))
	match style % 4:
		0:
			var rock_sc := _rock_scale(Vector3(radius_mul * 0.72, radius_mul * 0.62, radius_mul * 0.72), rng)
			var rock_max_r := maxf(rock_sc.x, maxf(rock_sc.y, rock_sc.z))
			var mass_sc := _rock_scale(Vector3(radius_mul * 0.48, radius_mul * 0.46, radius_mul * 0.48), rng)
			var mass_max_r := maxf(mass_sc.x, maxf(mass_sc.y, mass_sc.z))
			var rpos := top_center + Vector3(0.0, -3.2 - 13.4 * rock_max_r, 0.0)
			var mpos := top_center + Vector3(0.0, -5.0 - 13.6 * mass_max_r, 0.0)
			pieces.append(_rock_piece(ROCKS[1], rpos, _rock_tumble(rpos, rng), rock_sc, rng))
			pieces.append(_rock_piece(MASSES[rng.randi_range(0, MASSES.size() - 1)], mpos, _rock_tumble(mpos, rng), mass_sc, rng))
		1:
			pieces.append(_piece_v(TOWER, top_center + Vector3(0.0, -2.4 - 26.57 * 0.95, 0.0), Vector3(0.0, yaw, 0.0), Vector3(radius_mul * 1.10, 0.95, radius_mul * 1.10)))
			pieces.append(_piece_v(PROC_ZIGGURAT, top_center + Vector3(0.0, -4.8, 0.0), Vector3(0.0, yaw + PI * 0.25, 0.0), Vector3(radius_mul * 0.95, 1.35, radius_mul * 0.95)))
		2:
			var spike_sy := radius_mul * 0.45
			pieces.append(_piece_v(PROC_ZIGGURAT, top_center + Vector3(0.0, -5.2, 0.0), Vector3(0.0, yaw, 0.0), Vector3(radius_mul * 1.02, 1.45, radius_mul * 1.02)))
			pieces.append(_piece_v(SPIRES[1], top_center + Vector3(0.0, -3.5 - 3.6 * spike_sy, 0.0), Vector3(PI, yaw, 0.0), Vector3(radius_mul * 0.54, spike_sy, radius_mul * 0.54)))
		_:
			var root_sy := radius_mul * 0.82
			pieces.append(_piece_v(TALL_CUBE, top_center + Vector3(0.0, -2.4 - 2.0 * 11.5, 0.0), Vector3(0.0, yaw, 0.0), Vector3(radius_mul * 8.2, 11.5, radius_mul * 8.2)))
			pieces.append(_piece_v(ROOTS, top_center + Vector3(0.0, -8.5 - 6.2 * root_sy, 0.0), Vector3(0.15, yaw, 0.0), Vector3(radius_mul * 0.88, root_sy, radius_mul * 0.88)))
	if not keep_clear_top:
		pieces.append(_piece(LEDGE, top_center + Vector3(0.0, -0.8, 0.0), Vector3(0.0, yaw, 0.0), 1.55))
		if rng.randf() < 0.72:
			_dress_deck_props(pieces, rng, top_center, radius_mul * 4.4, true, 2)

func _grounded_arch(pieces: Array, mesh_path: String, center: Vector3, yaw: float, support_width: float, height_mul: float = 1.0, chaos: float = 0.0, rng: RandomNumberGenerator = null) -> void:
	# Arch*.glb spans 5.30m along local Z (outer pillar to outer pillar). Size scale.z strictly inside support_width
	# and sink the base -0.55m into the deck so arch pillars NEVER overhang or float in mid-air.
	if support_width < 8.0:
		return
	var sz := clampf((support_width * 0.80) / 5.30, 1.0, 2.95)
	var sx := clampf(sz * 1.05, 1.05, 2.6)
	var sy := clampf(sz * 1.08 * height_mul, 1.25, 3.35)
	var tilt := Vector3(0.0, yaw, 0.0)
	if chaos > 0.01 and rng != null:
		tilt = Vector3(rng.randf_range(-chaos * 0.25, chaos * 0.25), yaw + rng.randf_range(-chaos * 0.2, chaos * 0.2), rng.randf_range(-chaos * 0.25, chaos * 0.25))
	pieces.append(_piece_v(mesh_path, center + Vector3(0.0, -0.55, 0.0), tilt, Vector3(sx, sy, sz)))

func _sand_terrace(pieces: Array, rng: RandomNumberGenerator, top_center: Vector3, yaw: float, width_scale: float = 2.2, depth_scale: float = 2.2, with_props: bool = true, use_ziggurat: bool = false) -> void:
	# Sand_Shelf is 9.4m x 9.5m x 2.0m with top sand surface at local y = +1.0 (using physics_materials/Sand.tres!).
	# Place its center at top_center.y - 1.0 * sy so the sand surface sits flush at top_center.y.
	var sy := clampf((width_scale + depth_scale) * 0.38, 1.15, 2.1)
	pieces.append(_piece_v(SAND_SHELF, top_center + Vector3(0.0, -1.0 * sy, 0.0), Vector3(0.0, yaw, 0.0), Vector3(width_scale, sy, depth_scale)))
	# Grounded carved ziggurat or stone support plinth underneath so the sand terrace never looks paper-thin.
	if use_ziggurat:
		var z_w := clampf(width_scale * 0.72, 1.1, 2.6)
		var z_d := clampf(depth_scale * 0.72, 1.1, 2.6)
		pieces.append(_piece_v(PROC_ZIGGURAT, top_center + Vector3(0.0, -2.0 * sy + 0.35, 0.0), Vector3(0.0, yaw, 0.0), Vector3(z_w, 1.25, z_d)))
	else:
		pieces.append(_piece_v(TALL_CUBE, top_center + Vector3(0.0, -2.0 * sy - 4.0, 0.0), Vector3(0.0, yaw, 0.0), Vector3(width_scale * 3.8, 3.6, depth_scale * 3.8)))
	if with_props:
		_dress_deck_props(pieces, rng, top_center, minf(width_scale, depth_scale) * 3.4, true, 3)

func _dress_deck_props(pieces: Array, rng: RandomNumberGenerator, deck_top: Vector3, safe_radius: float, allow_corpses: bool = true, count: int = 3) -> void:
	# Grounded low-cost visual shrubs (0 bodies) & petrified climber idols (Corpse_01..06) placed strictly INSIDE
	# the supporting deck surface so they NEVER float in mid-air!
	var r_max := maxf(2.5, safe_radius * 0.72)
	for i in count:
		var a := rng.randf_range(0.0, TAU)
		var r := rng.randf_range(maxf(1.8, r_max * 0.32), r_max)
		var pt := deck_top + Vector3(cos(a) * r, -0.08, sin(a) * r)
		var yaw := rng.randf_range(0.0, TAU)
		if allow_corpses and i == 0 and rng.randf() < 0.72:
			var corpse: String = CORPSES[rng.randi_range(0, CORPSES.size() - 1)]
			var sc := rng.randf_range(0.95, 1.32)
			pieces.append(_piece_v(corpse, pt, Vector3(0.0, yaw, 0.0), Vector3(sc, sc, sc)))
		else:
			var use_sprite := rng.randf() < 0.45
			var sc := rng.randf_range(1.3, 2.2) if use_sprite else rng.randf_range(0.85, 1.45)
			pieces.append(_piece_v(SHRUB_SPRITE if use_sprite else SHRUB_MESH, pt, Vector3(0.0, yaw, 0.0), Vector3(sc, sc, sc)))

func _viaduct_span(pieces: Array, rng: RandomNumberGenerator, a: Vector3, b: Vector3, width: float, thickness: float, with_arches: bool = false, chaos: float = 0.0) -> void:
	_box_between(pieces, a + Vector3(0.0, -thickness * 0.5, 0.0), b + Vector3(0.0, -thickness * 0.5, 0.0), width, thickness, chaos, 5.0)
	_box_between(pieces, a + Vector3(0.0, -thickness * 1.18, 0.0), b + Vector3(0.0, -thickness * 1.18, 0.0), width * 0.56, thickness * 1.15, chaos * 0.6, 2.4)
	if with_arches and width >= 11.0:
		var diff := b - a
		var span_len := diff.length()
		var count := clampi(int(span_len / 44.0), 2, 4)
		var dir := diff.normalized()
		var arch_yaw := atan2(-dir.z, dir.x)
		for i in count:
			var t := float(i + 1) / float(count + 1)
			var pt := a.lerp(b, t)
			if chaos < 0.15 and _active_biome in ["sanctum_cloister", "sunken_warren", "split_canyon", "hallway_chimney", "central_monolith"] and i % 2 == 0:
				_vault_arch(pieces, pt, arch_yaw, width, 1.05)
			else:
				_grounded_arch(pieces, ARCHES[rng.randi_range(0, ARCHES.size() - 1)], pt, arch_yaw, width, 1.0, chaos, rng)

func _broken_end_cap(pieces: Array, rng: RandomNumberGenerator, tip: Vector3, from_pt: Vector3, scale_mul: float = 1.0) -> void:
	var dir := tip - from_pt
	var yaw := atan2(-dir.z, dir.x) if dir.length_squared() > 0.01 else rng.randf_range(0.0, TAU)
	var rot := Vector3(rng.randf_range(-0.28, 0.28), yaw + rng.randf_range(-0.35, 0.35), rng.randf_range(-0.32, 0.32))
	pieces.append(_piece_v(PROC_SLAB, tip + Vector3(0.0, -0.8, 0.0), rot, Vector3(0.95, 0.85, 0.95) * scale_mul))

func _varied_box_span(pieces: Array, rng: RandomNumberGenerator, a: Vector3, b: Vector3, width: float, thickness: float, break_chance: float = 0.58, roll_chaos: float = 0.0) -> void:
	if a.distance_to(b) < 22.0 or rng.randf() >= break_chance:
		_box_between(pieces, a, b, width, thickness, roll_chaos)
		return
	var roll := rng.randf()
	if roll < 0.52:
		# Broken off in the middle: both wall/core stubs jut outward with a dramatic sheared gap between them.
		var ta := rng.randf_range(0.24, 0.40)
		var tb := rng.randf_range(0.24, 0.40)
		var tip_a := a.lerp(b, ta) + Vector3(0.0, rng.randf_range(-1.6, 0.4), 0.0)
		var tip_b := b.lerp(a, tb) + Vector3(0.0, rng.randf_range(-1.6, 0.4), 0.0)
		_box_between(pieces, a, tip_a, width, thickness, roll_chaos, 2.0)
		_box_between(pieces, b, tip_b, width, thickness, roll_chaos, 2.0)
		if rng.randf() < 0.65:
			_broken_end_cap(pieces, rng, tip_a, a, clampf(width / 13.0, 0.75, 1.35))
	elif roll < 0.76:
		# Side-A sheared cantilever stub (far side collapsed completely).
		var tip_a := a.lerp(b, rng.randf_range(0.36, 0.60)) + Vector3(0.0, rng.randf_range(-2.4, 0.3), 0.0)
		_box_between(pieces, a, tip_a, width, thickness, roll_chaos, 2.0)
		_broken_end_cap(pieces, rng, tip_a, a, clampf(width / 13.0, 0.75, 1.35))
	else:
		# Side-B sheared cantilever stub (near side collapsed completely).
		var tip_b := b.lerp(a, rng.randf_range(0.36, 0.60)) + Vector3(0.0, rng.randf_range(-2.4, 0.3), 0.0)
		_box_between(pieces, b, tip_b, width, thickness, roll_chaos, 2.0)
		_broken_end_cap(pieces, rng, tip_b, b, clampf(width / 13.0, 0.75, 1.35))

func _varied_viaduct_span(pieces: Array, rng: RandomNumberGenerator, a: Vector3, b: Vector3, width: float, thickness: float, with_arches: bool = false, chaos: float = 0.0, break_chance: float = 0.52) -> void:
	if a.distance_to(b) < 26.0 or rng.randf() >= break_chance:
		_viaduct_span(pieces, rng, a, b, width, thickness, with_arches, chaos)
		return
	var roll := rng.randf()
	if roll < 0.54:
		var tip_a := a.lerp(b, rng.randf_range(0.25, 0.41)) + Vector3(0.0, rng.randf_range(-1.4, 0.2), 0.0)
		var tip_b := b.lerp(a, rng.randf_range(0.25, 0.41)) + Vector3(0.0, rng.randf_range(-1.4, 0.2), 0.0)
		_viaduct_span(pieces, rng, a, tip_a, width, thickness, false, maxf(chaos, 0.08))
		_viaduct_span(pieces, rng, b, tip_b, width, thickness, false, maxf(chaos, 0.08))
		_broken_end_cap(pieces, rng, tip_a, a, clampf(width / 14.0, 0.85, 1.35))
	elif roll < 0.77:
		var tip_a := a.lerp(b, rng.randf_range(0.38, 0.62)) + Vector3(0.0, rng.randf_range(-2.0, 0.2), 0.0)
		_viaduct_span(pieces, rng, a, tip_a, width, thickness, with_arches, maxf(chaos, 0.08))
		_broken_end_cap(pieces, rng, tip_a, a, clampf(width / 14.0, 0.85, 1.35))
	else:
		var tip_b := b.lerp(a, rng.randf_range(0.38, 0.62)) + Vector3(0.0, rng.randf_range(-2.0, 0.2), 0.0)
		_viaduct_span(pieces, rng, b, tip_b, width, thickness, with_arches, maxf(chaos, 0.08))
		_broken_end_cap(pieces, rng, tip_b, b, clampf(width / 14.0, 0.85, 1.35))

func _varied_truss_span(pieces: Array, rng: RandomNumberGenerator, a: Vector3, b: Vector3, cross_scale: float = 1.0, break_chance: float = 0.56) -> Array:
	# Returns every actually built segment {"a": anchored_end, "b": other_end} so callers never
	# attach cross-girders or spikes to empty air where a beam broke away.
	var built: Array = []
	if a.distance_to(b) < 20.0 or rng.randf() >= break_chance:
		_truss_between(pieces, a, b, cross_scale)
		built.append({"a": a, "b": b})
		return built
	var roll := rng.randf()
	if roll < 0.52:
		var tip_a := a.lerp(b, rng.randf_range(0.24, 0.40)) + Vector3(0.0, rng.randf_range(-2.8, -0.4), 0.0)
		var tip_b := b.lerp(a, rng.randf_range(0.24, 0.40)) + Vector3(0.0, rng.randf_range(-2.8, -0.4), 0.0)
		_truss_between(pieces, a, tip_a, cross_scale)
		_truss_between(pieces, b, tip_b, cross_scale)
		built.append({"a": a, "b": tip_a})
		built.append({"a": b, "b": tip_b})
	elif roll < 0.76:
		var tip_a := a.lerp(b, rng.randf_range(0.36, 0.60)) + Vector3(0.0, rng.randf_range(-3.5, -0.5), 0.0)
		_truss_between(pieces, a, tip_a, cross_scale)
		built.append({"a": a, "b": tip_a})
	else:
		var tip_b := b.lerp(a, rng.randf_range(0.36, 0.60)) + Vector3(0.0, rng.randf_range(-3.5, -0.5), 0.0)
		_truss_between(pieces, b, tip_b, cross_scale)
		built.append({"a": b, "b": tip_b})
	return built

func _varied_catwalk_span(pieces: Array, rng: RandomNumberGenerator, a: Vector3, b: Vector3, width_scale: float = 1.25, break_chance: float = 0.54) -> void:
	if a.distance_to(b) < 18.0 or rng.randf() >= break_chance:
		_catwalk_between(pieces, a, b, width_scale)
		return
	var roll := rng.randf()
	if roll < 0.54:
		var tip_a := a.lerp(b, rng.randf_range(0.24, 0.40)) + Vector3(0.0, rng.randf_range(-1.4, -0.2), 0.0)
		var tip_b := b.lerp(a, rng.randf_range(0.24, 0.40)) + Vector3(0.0, rng.randf_range(-1.4, -0.2), 0.0)
		_catwalk_between(pieces, a, tip_a, width_scale)
		_catwalk_between(pieces, b, tip_b, width_scale)
	elif roll < 0.77:
		var tip_a := a.lerp(b, rng.randf_range(0.38, 0.62)) + Vector3(0.0, rng.randf_range(-1.8, -0.2), 0.0)
		_catwalk_between(pieces, a, tip_a, width_scale)
	else:
		var tip_b := b.lerp(a, rng.randf_range(0.38, 0.62)) + Vector3(0.0, rng.randf_range(-1.8, -0.2), 0.0)
		_catwalk_between(pieces, b, tip_b, width_scale)

func _wall_abutment(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, prominence: float, size_mul: float = 1.0, cap_flat: bool = false, orderly: bool = false) -> Vector3:
	var local_r := _wall_radius(shell, angle, y)
	var eff_prom := minf(prominence, maxf(18.0, local_r * 0.44))
	var wall_out := _wall_point(shell, angle, y, -16.0)
	var deck_pt := _wall_point(shell, angle, y, eff_prom)
	var lower_wall := _wall_point(shell, angle, y - 42.0 * size_mul, -10.0)

	_box_between(pieces, wall_out + Vector3(0.0, -6.45, 0.0), deck_pt + Vector3(0.0, -6.45, 0.0), 23.0 * size_mul, 11.0 * size_mul)
	_box_between(pieces, lower_wall, deck_pt + Vector3(0.0, -7.85, 0.0), 16.0 * size_mul, 11.5 * size_mul, 0.0, 2.6)
	if orderly:
		_box_between(pieces, _wall_point(shell, angle, y - 48.0 * size_mul, -4.0), _wall_point(shell, angle, y + 26.0 * size_mul, 8.0), 18.0 * size_mul, 18.0 * size_mul)
	else:
		var abut_rock := _wall_point(shell, angle, y - 12.0, 2.0)
		pieces.append(_rock_piece(
			ROCKS[1],
			abut_rock,
			_rock_tumble(abut_rock, rng),
			Vector3(rng.randf_range(2.0, 3.1), rng.randf_range(2.0, 3.1), rng.randf_range(1.9, 2.9)) * size_mul,
			rng
		))
	if not cap_flat:
		_monumental_plaza(pieces, rng, deck_pt + Vector3(0.0, 0.2, 0.0), _yaw_radial(angle), 1.85 * size_mul, 1 if orderly else rng.randi_range(0, 3), true)
	return deck_pt

# --- Asymmetric, biome-specific cavern wall sculpting ---

func _add_cliff_formation(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, size_mul: float, biome: String) -> void:
	match biome:
		"sanctum_cloister":
			_box_between(pieces, _wall_point(shell, angle, y - 54.0 * size_mul, -8.0), _wall_point(shell, angle, y + 26.0 * size_mul, 10.0 * size_mul), 20.0 * size_mul, 20.0 * size_mul)
			if rng.randf() < 0.55:
				pieces.append(_piece_v(PROC_OBELISK, _wall_point(shell, angle, y + 4.0, 4.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(1.15, 1.35, 1.15) * size_mul))
			else:
				pieces.append(_piece_v(STRUCT_02_LA, _wall_point(shell, angle, y - 8.0, 6.0), Vector3(0.0, _yaw_tangent(angle), 0.0), Vector3(2.8, 3.0, 2.8) * size_mul))
		"outer_abyss":
			var p_a := _wall_point(shell, angle - 0.30, y + 6.0, 10.0)
			var p_b := _wall_point(shell, angle + 0.30, y - 14.0, 10.0)
			_box_between(pieces, p_a + Vector3(0.0, -4.5, 0.0), p_b + Vector3(0.0, -4.5, 0.0), 18.0 * size_mul, 8.5 * size_mul)
			_box_between(pieces, _wall_point(shell, angle, y - 6.0, -14.0), _wall_point(shell, angle, y - 6.0, 10.0), 16.0 * size_mul, 8.0 * size_mul)
			if rng.randf() < 0.45:
				pieces.append(_piece_v(BUILDING_RECT, _wall_point(shell, angle, y - 2.0, 4.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.6, 2.8, 2.6) * size_mul))
			else:
				var oa_r := _wall_point(shell, angle, y - 18.0, -4.0)
				pieces.append(_rock_piece(ROCKS[1], oa_r, _rock_tumble(oa_r, rng), _rock_scale(Vector3(3.4, 2.8, 3.0) * size_mul, rng), rng))
			pieces.append(_piece_v(PROC_BASALT, _wall_point(shell, angle + 0.18, y - 8.0, 4.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(1.3, 1.5, 1.3) * size_mul))
		"central_monolith":
			var cm_r := _wall_point(shell, angle, y - 8.0, -4.0)
			pieces.append(_rock_piece(ROCKS[1], cm_r, _rock_tumble(cm_r, rng), _rock_scale(Vector3(3.8, 4.2, 3.0) * size_mul, rng), rng))
			if rng.randf() < 0.55:
				pieces.append(_piece_v(PROC_OBELISK, _wall_point(shell, angle - 0.12, y - 2.0, 3.0), Vector3(0.08, _yaw_radial(angle), 0.0), Vector3(1.2, 1.5, 1.2) * size_mul))
			else:
				pieces.append(_piece_v(GHOST_TOWERS[1], _wall_point(shell, angle - 0.12, y - 28.0, 2.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(0.85, 0.95, 0.85) * size_mul))
		"shattered_collapse":
			var tilt := Vector3(rng.randf_range(-0.48, 0.48), _yaw_radial(angle) + rng.randf_range(-0.4, 0.4), rng.randf_range(-0.48, 0.48))
			var sc_r := _wall_point(shell, angle, y - 4.0, -2.0)
			pieces.append(_rock_piece(ROCKS[1], sc_r, _rock_tumble(sc_r, rng), _rock_scale(Vector3(3.6, 3.4, 3.2) * size_mul, rng), rng))
			pieces.append(_piece_v(PROC_SLAB, _wall_point(shell, angle, y - 2.0, 6.0), tilt * 0.65, Vector3(1.35, 1.3, 1.35) * size_mul))
			if rng.randf() < 0.5:
				pieces.append(_piece_v(STONE_SPHERE, _wall_point(shell, angle + 0.10, y + 2.0, 4.0), tilt, Vector3(1.6, 1.6, 1.6) * size_mul))
			else:
				pieces.append(_piece_v(BROKEN, _wall_point(shell, angle + 0.10, y + 2.0, 4.0), tilt, Vector3(1.8, 2.1, 1.8) * size_mul))
		"root_labyrinth":
			var rl_r := _wall_point(shell, angle, y, -2.0)
			pieces.append(_rock_piece(ROCKS[1], rl_r, _rock_tumble(rl_r, rng), _rock_scale(Vector3(4.0, 4.2, 3.6) * size_mul, rng), rng))
			if rng.randf() < 0.62:
				pieces.append(_piece_v(PROC_ROOT_ARCH, _wall_point(shell, angle + 0.08, y + 4.0, 4.0), Vector3(0.12, _yaw_radial(angle), 0.08), Vector3(1.5, 1.6, 1.5) * size_mul))
			else:
				pieces.append(_piece_v(ROOTS, _wall_point(shell, angle + 0.10, y + 14.0, 2.0), Vector3(0.28, _yaw_radial(angle), 0.1), Vector3(4.0, 4.4, 3.6) * size_mul))
			if rng.randf() < 0.35:
				pieces.append(_piece_v(BUILDING_ROUND, _wall_point(shell, angle - 0.12, y - 10.0, 4.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(1.6, 1.7, 1.6) * size_mul))
		"void_chasm":
			# Stark hexagonal basalt needle-spurs & gaunt spires clinging to the empty cliff face.
			if rng.randf() < 0.55:
				pieces.append(_piece_v(PROC_BASALT, _wall_point(shell, angle, y - 4.0, 5.0), Vector3(0.15, _yaw_radial(angle), 0.0), Vector3(1.15, 1.65, 1.15) * size_mul))
			else:
				pieces.append(_piece_v(SPIRES[1], _wall_point(shell, angle, y - 16.0, 4.0), Vector3(0.28, _yaw_radial(angle), 0.0), Vector3(1.8, 2.4, 1.8) * size_mul))
			var vc_r := _wall_point(shell, angle, y - 8.0, -4.0)
			pieces.append(_rock_piece(ROCKS[1], vc_r, _rock_tumble(vc_r, rng), _rock_scale(Vector3(2.6, 2.8, 2.4) * size_mul, rng), rng))
		"cantilever_shelves":
			# Strut-braced cantilevered shelves deeply embedded into the dominant cliff face.
			var inward_c := Vector3(-cos(angle), 0.0, -sin(angle))
			_balcony_at(pieces, _wall_point(shell, angle, y, -4.0), inward_c, 2.4 * size_mul, 1.75 * size_mul)
			var cs_r := _wall_point(shell, angle, y - 14.0, -4.0)
			pieces.append(_rock_piece(ROCKS[1], cs_r, _rock_tumble(cs_r, rng), _rock_scale(Vector3(3.0, 2.6, 2.8) * size_mul, rng), rng))
		"split_canyon":
			# Heavy fortified rampart ledges with turret caps & stone ramps along the canyon walls.
			_box_between(pieces, _wall_point(shell, angle, y - 42.0, -8.0), _wall_point(shell, angle, y + 18.0, 12.0), 19.0 * size_mul, 16.0 * size_mul)
			if rng.randf() < 0.5:
				pieces.append(_piece_v(TOWER_02, _wall_point(shell, angle, y + 16.0, 6.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(3.2, 3.6, 3.2) * size_mul))
			else:
				pieces.append(_piece_v(RAMPS[2], _wall_point(shell, angle, y - 4.0, 10.0), Vector3(0.0, _yaw_tangent(angle), 0.0), Vector3(5.6, 4.2, 4.8) * size_mul))
		"sunken_warren":
			# Tight overhanging vaulted niches & crawlspace alcoves closing in around the tunnel.
			_box_between(pieces, _wall_point(shell, angle - 0.24, y + 4.0, 12.0), _wall_point(shell, angle + 0.24, y - 6.0, 12.0), 20.0 * size_mul, 8.0 * size_mul)
			_box_between(pieces, _wall_point(shell, angle, y - 2.0, -14.0), _wall_point(shell, angle, y - 2.0, 12.0), 18.0 * size_mul, 8.0 * size_mul)
			if rng.randf() < 0.55:
				_vault_arch(pieces, _wall_point(shell, angle, y - 2.0, 10.0), _yaw_tangent(angle), 16.0 * size_mul, 1.05)
			else:
				pieces.append(_piece_v(CRAWL_SPACE, _wall_point(shell, angle, y - 6.0, 8.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(4.5, 4.2, 4.5) * size_mul))
		"balcony_chasm":
			# Crisp strut-braced cantilevered balconies deeply anchored into the cliff face with clean vertical separation!
			var inward_b := Vector3(-cos(angle), 0.0, -sin(angle))
			var b_a := _wall_point(shell, angle - 0.22, y + 0.18, 4.0)
			var b_b := _wall_point(shell, angle + 0.22, y + 0.18, 4.0)
			_box_between(pieces, _wall_point(shell, angle, y - 3.45, -14.0), _wall_point(shell, angle, y - 3.45, 8.0), 18.0 * size_mul, 6.0 * size_mul)
			_catwalk_between(pieces, b_a, b_b, 1.55 * size_mul)
			_balcony_at(pieces, _wall_point(shell, angle, y - 0.18, -3.0), inward_b, 1.55 * size_mul, 1.35 * size_mul)
			if rng.randf() < 0.45:
				pieces.append(_piece_v(BUILDING_RECT, _wall_point(shell, angle + 0.14, y - 3.0, 2.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.8, 3.0, 2.8) * size_mul))
		"bar_spike_abyss":
			# Riveted iron lattice trusses & dark spires jutting into the dark pit!
			_truss_between(pieces, _wall_point(shell, angle, y + 1.0, -10.0), _wall_point(shell, angle, y + 1.0, 34.0 * size_mul), 1.05 * size_mul)
			if rng.randf() < 0.5:
				pieces.append(_piece_v(STRUCT_01_MA, _wall_point(shell, angle + 0.10, y - 8.0, 6.0), Vector3(0.22, _yaw_radial(angle), 0.0), Vector3(1.2, 1.2, 1.2) * size_mul))
			else:
				pieces.append(_piece_v(SPIRES[1], _wall_point(shell, angle, y - 6.0, 5.0), Vector3(0.65, _yaw_radial(angle), 0.0), Vector3(1.6, 2.6, 1.6) * size_mul))
		"ash_dunes", "buried_sand_shrine":
			# Wall-anchored carved sandstone ziggurat sand-shelves & desert obelisks.
			var shelf_pt := _wall_point(shell, angle, y, 22.0 * size_mul)
			_box_between(pieces, _wall_point(shell, angle, y, -12.0) + Vector3(0.0, -3.2, 0.0), shelf_pt + Vector3(0.0, -3.2, 0.0), 18.0 * size_mul, 5.5)
			_sand_terrace(pieces, rng, shelf_pt + Vector3(0.0, 0.2, 0.0), _yaw_radial(angle), 1.9 * size_mul, 1.9 * size_mul, true, rng.randf() < 0.55)
			if rng.randf() < 0.35:
				pieces.append(_piece_v(PROC_OBELISK, _wall_point(shell, angle + 0.12, y + 6.0, 5.0), Vector3(0.18, _yaw_radial(angle), -0.10), Vector3(1.0, 1.15, 1.0) * size_mul))
		"hallway_chimney", "stairwell_gauntlet":
			# Crisp architectural buttresses & turret piers framing the outer shaft around the inner chimney/stairwell.
			_box_between(pieces, _wall_point(shell, angle, y - 34.0, -8.0), _wall_point(shell, angle, y + 20.0, 10.0), 15.0 * size_mul, 14.0 * size_mul)
			if rng.randf() < 0.5:
				pieces.append(_piece_v(STRUCT_01_MA, _wall_point(shell, angle, y - 2.0, 6.0), Vector3(0.0, _yaw_tangent(angle), 0.0), Vector3(1.4, 1.6, 1.4) * size_mul))
		"chute_funnel":
			# Alternating ribbed fluted chutes & steep HalfPipe wall slides anchored deeply into the cliff!
			var top_pt := _wall_point(shell, angle, y + 18.0, -6.0)
			var bot_pt := _wall_point(shell, angle, y - 28.0, 34.0)
			if rng.randf() < 0.65:
				_fluted_chute_between(pieces, top_pt, bot_pt, 1.25 * size_mul)
			else:
				_pipe_between(pieces, top_pt, bot_pt, 3.4 * size_mul)
		_:
			# spire_chasm: hexagonal basalt column clusters + gaunt ghost towers + obsidian fangs rooted into the cliff!
			if rng.randf() < 0.62:
				pieces.append(_piece_v(PROC_BASALT, _wall_point(shell, angle, y - 4.0, 4.0), Vector3(0.10, _yaw_radial(angle), 0.0), Vector3(1.5, 2.0, 1.5) * size_mul))
			else:
				pieces.append(_piece_v(SPIRES[1], _wall_point(shell, angle, y - 24.0, 3.0), Vector3(0.22, _yaw_radial(angle), 0.0), Vector3(2.2, 2.6, 2.2) * size_mul))
			if rng.randf() < 0.45:
				pieces.append(_piece_v(GHOST_TOWERS[0], _wall_point(shell, angle - 0.14, y - 24.0, 2.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(0.85, 0.95, 0.85) * size_mul))
			else:
				pieces.append(_piece_v(SPIRES[0], _wall_point(shell, angle - 0.14, y - 10.0, 4.0), Vector3(-0.24, _yaw_radial(angle), 0.16), Vector3(4.0, 1.9, 3.2) * size_mul))
			var sp_r := _wall_point(shell, angle + 0.12, y - 6.0, -4.0)
			pieces.append(_rock_piece(ROCKS[1], sp_r, _rock_tumble(sp_r, rng), _rock_scale(Vector3(3.0, 2.8, 2.6) * size_mul, rng), rng))

func _sculpt_biome_walls(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, biome: String, zone_axis: float, main_angle: float, y: float, bay: int, spawn_angle: float) -> void:
	var bspec: Dictionary = BIOME_SPECS[biome]
	var count: int = int(bspec["wall_ribs"])
	var asym: String = String(bspec["asym"])
	var strongly_asymmetric := asym in ["cliff_vs_void", "shelves_vs_chute", "landslide_vs_scar", "safe_vs_express", "gallery_vs_chute", "fangs_vs_chute", "vaults_vs_chimney", "canopy_vs_drop", "balconies_vs_sheer", "lattice_vs_drop"]

	for i in count:
		var a: float
		if strongly_asymmetric:
			# Concentrate 75% of wall sculpting on the heavy zone_axis hemisphere so the opposite cliff stays stark/sheer!
			if i < count - 1 or asym == "cliff_vs_void":
				var spread := 1.15 if asym != "cliff_vs_void" else 0.95
				a = fposmod(zone_axis + rng.randf_range(-spread, spread), TAU)
			else:
				a = fposmod(zone_axis + PI + rng.randf_range(-0.55, 0.55), TAU)
		else:
			a = fposmod(main_angle + 0.72 + float(i) * (TAU / float(maxi(count, 1))) + rng.randf_range(-0.24, 0.24), TAU)

		var fy := y - float(i) * 9.0 + rng.randf_range(-6.0, 6.0)
		if fy > -40.0 and absf(_angle_diff(a, spawn_angle)) < 0.85:
			continue
		var size_mul := rng.randf_range(1.05, 1.42)
		if strongly_asymmetric and absf(_angle_diff(a, zone_axis)) > PI * 0.55:
			size_mul *= 0.72
		_add_cliff_formation(pieces, shell, rng, a, fy, size_mul, biome)

	if biome != "central_monolith" and biome != "void_chasm" and biome != "bar_spike_abyss" and biome != "balcony_chasm":
		var strata_a := fposmod((zone_axis if strongly_asymmetric else main_angle) + rng.randf_range(-0.9, 0.9), TAU)
		if y - 22.0 <= -40.0 or absf(_angle_diff(strata_a, spawn_angle)) >= 0.85:
			var strata_r := _wall_point(shell, strata_a, y - 22.0, -4.0)
			pieces.append(_rock_piece(ROCKS[1], strata_r, _rock_tumble(strata_r, rng), _rock_scale(Vector3(4.0, 3.2, 3.2), rng), rng))

	# Whenever a center spike is active at this depth (decentral or retrofitted ring_ok biome),
	# also sculpt craggy rock formations directly onto the INNER center spike cliff face!
	if not _core_at_y(shell, y).is_empty():
		var cr := _core_radius(shell, main_angle, y)
		if cr >= 16.0:
			for ci in 2:
				var ca := fposmod(main_angle + (float(ci) * 2.1) + rng.randf_range(-0.35, 0.35), TAU)
				var cy := y - float(ci) * 14.0 + rng.randf_range(-4.0, 4.0)
				if _core_radius(shell, ca, cy) >= 14.0:
					var core_r := _core_point(shell, ca, cy, -3.5)
					pieces.append(_rock_piece(ROCKS[(bay + ci) % ROCKS.size()], core_r, _rock_tumble(core_r, rng), _rock_scale(Vector3(2.8, 3.2, 2.6), rng), rng))

	# Whenever the cavern is actively slanting (diagonal, switchback, or circular-staircase helix) —
	# for BOTH dedicated slant biomes AND retrofitted slant_ok biomes! — stamp horizontal climbable
	# shelves out of the overhanging ROOF wall AND catch steps out of the opposing SLIDING FLOOR wall!
	var drift := _shell_drift_at(shell, y)
	if drift.length() > 0.14 and biome not in SLANT_BIOMES:
		_add_slant_dual_ledges(pieces, shell, rng, y, bay, biome)

func _add_slant_dual_ledges(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, y: float, bay: int, biome: String) -> void:
	# Places staggered horizontal cantilevered climb ledges on the OVERHANGING ROOF wall (+drift)
	# and smooth braking catch shelves on the opposing SLIDING FLOOR wall (-drift), scaled to local variable diameter!
	for step_i in 2:
		var sy := y - float(step_i) * 18.0
		var dr := _shell_drift_at(shell, sy)
		if dr.length() <= 0.12:
			continue
		var roof_a := fposmod(atan2(dr.y, dr.x) + rng.randf_range(-0.32, 0.32), TAU)
		var floor_a := fposmod(atan2(-dr.y, -dr.x) + rng.randf_range(-0.32, 0.32), TAU)
		var wr_roof := _wall_radius(shell, roof_a, sy)
		var wr_floor := _wall_radius(shell, floor_a, sy)
		var roof_reach := clampf(wr_roof * rng.randf_range(0.20, 0.30), 20.0, 38.0)
		var floor_reach := clampf(wr_floor * rng.randf_range(0.16, 0.24), 16.0, 30.0)

		# Overhanging ROOF climbable horizontal ledge (embedded deep into the sloping ceiling wall).
		var r_in := _wall_point(shell, roof_a, sy, -14.0)
		var r_tip := _wall_point(shell, roof_a, sy, roof_reach)
		if biome in ["balcony_chasm", "cantilever_shelves"]:
			_balcony_at(pieces, _wall_point(shell, roof_a, sy, -6.0), Vector3(-cos(roof_a), 0.0, -sin(roof_a)), clampf(roof_reach / 11.5, 1.3, 2.3), 1.35)
		elif biome == "ash_dunes":
			_box_between(pieces, r_in + Vector3(0.0, -2.6, 0.0), r_tip + Vector3(0.0, -2.6, 0.0), 15.0, 4.8)
			_sand_terrace(pieces, rng, r_tip + Vector3(0.0, 0.15, 0.0), _yaw_radial(roof_a), 1.55, 1.55, true, false)
		elif biome == "bar_spike_abyss":
			_truss_between(pieces, r_in + Vector3(0.0, -1.6, 0.0), r_tip + Vector3(0.0, -1.6, 0.0), 1.1)
			_box_between(pieces, r_in + Vector3(0.0, -2.2, 0.0), r_tip + Vector3(0.0, -2.2, 0.0), 11.0, 3.8)
		else:
			_box_between(pieces, r_in + Vector3(0.0, -2.4, 0.0), r_tip + Vector3(0.0, -2.4, 0.0), 14.5, 4.6)

		# Opposing SLIDING FLOOR horizontal catch/braking shelf (staggered 8m vertically so both walls alternate cleanly).
		var fy := sy - 8.5
		var f_in := _wall_point(shell, floor_a, fy, -14.0)
		var f_tip := _wall_point(shell, floor_a, fy, floor_reach)
		if biome == "ash_dunes":
			_box_between(pieces, f_in + Vector3(0.0, -2.4, 0.0), f_tip + Vector3(0.0, -2.4, 0.0), 14.0, 4.4)
			_sand_terrace(pieces, rng, f_tip + Vector3(0.0, 0.1, 0.0), _yaw_radial(floor_a), 1.45, 1.35, false, false)
		else:
			_box_between(pieces, f_in + Vector3(0.0, -2.2, 0.0), f_tip + Vector3(0.0, -2.2, 0.0), 13.5, 4.2)
		if step_i == 0 and (bay % 2 == 0):
			# Angled slide rail / chute hugging the inclined floor wall down to the lower catch step.
			var f_lo := _wall_point(shell, floor_a, fy - 24.0, floor_reach * 0.85)
			_fluted_chute_between(pieces, f_tip + Vector3(0.0, -0.5, 0.0), f_lo + Vector3(0.0, -0.5, 0.0), 1.2)

# --- TWENTY HOLISTIC BIOME BAYS (17 full + 3 short palette-cleansers) ---

func _build_biome_bay(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, biome: String, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	match biome:
		"sanctum_cloister":
			return _bay_sanctum_cloister(pieces, shell, rng, angle, y, bay, bonus_spots)
		"outer_abyss":
			return _bay_outer_abyss(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"central_monolith":
			return _bay_central_monolith(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"shattered_collapse":
			return _bay_shattered_collapse(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"root_labyrinth":
			return _bay_root_labyrinth(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"void_chasm":
			return _bay_void_chasm(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"cantilever_shelves":
			return _bay_cantilever_shelves(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"split_canyon":
			return _bay_split_canyon(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"sunken_warren":
			return _bay_sunken_warren(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"balcony_chasm":
			return _bay_balcony_chasm(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"bar_spike_abyss":
			return _bay_bar_spike_abyss(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"ash_dunes":
			return _bay_ash_dunes(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"buried_sand_shrine":
			return _bay_buried_sand_shrine(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"twin_rim_canyon":
			return _bay_twin_rim_canyon(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"spindle_catwalks":
			return _bay_spindle_catwalks(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"obelisk_cloister_ring":
			return _bay_obelisk_cloister_ring(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"glacier_slide":
			return _bay_glacier_slide(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"corkscrew_descent":
			return _bay_corkscrew_descent(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"overhang_traverse":
			return _bay_overhang_traverse(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"hallway_chimney":
			return _bay_hallway_chimney(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"stairwell_gauntlet":
			return _bay_stairwell_gauntlet(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		"chute_funnel":
			return _bay_chute_funnel(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)
		_:
			return _bay_spire_chasm(pieces, shell, rng, angle, zone_axis, y, bay, bonus_spots)

func _bay_sanctum_cloister(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	var opp := fposmod(angle + PI, TAU)
	var a_deck := _wall_abutment(pieces, shell, rng, angle, y, 30.0, 1.2, false, true)
	var b_deck := _wall_abutment(pieces, shell, rng, opp, y, 30.0, 1.2, false, true)
	var mid := _center_pt(shell, y).lerp((a_deck + b_deck) * 0.5, 0.5)
	mid.y = y

	_viaduct_span(pieces, rng, a_deck, b_deck, 20.0, 7.2, true, 0.0)
	var side_a := fposmod(angle + PI * 0.5, TAU)
	var side_b := fposmod(angle - PI * 0.5, TAU)
	var s_deck := _wall_abutment(pieces, shell, rng, side_a, y, 28.0, 1.1, false, true)
	_varied_viaduct_span(pieces, rng, mid, s_deck, 16.0, 6.4, true, 0.0, 0.45)
	_varied_box_span(pieces, rng, mid + Vector3(0.0, -5.0, 0.0), _wall_point(shell, side_b, y - 34.0, -10.0), 12.0, 7.5, 0.48)

	var yaw := _yaw_radial(angle)
	_monumental_plaza(pieces, rng, mid + Vector3(0.0, 0.4, 0.0), yaw, 3.4, 1)
	var tangent := Vector3(-sin(angle), 0.0, cos(angle))
	# Flanking obelisks / towers seated directly on a solid cross-beam apron of the central plaza (never floating).
	_box_between(pieces, mid - tangent * 15.0 + Vector3(0.0, -3.5, 0.0), mid + tangent * 15.0 + Vector3(0.0, -3.5, 0.0), 10.0, 6.5)
	if bay % 2 == 0:
		pieces.append(_piece_v(PROC_OBELISK, mid + tangent * 13.0 + Vector3(0.0, 2.0, 0.0), Vector3(0.0, yaw, 0.0), Vector3(1.35, 1.75, 1.35)))
		pieces.append(_piece_v(PROC_OBELISK, mid - tangent * 13.0 + Vector3(0.0, 2.0, 0.0), Vector3(0.0, yaw + PI, 0.0), Vector3(1.35, 1.75, 1.35)))
		if bay % 4 == 0:
			_grounded_brazier(pieces, a_deck + Vector3(0.0, 0.2, 0.0), yaw, "sanctum_cloister", 2.2, 20.0)
	else:
		pieces.append(_piece_v(GHOST_TOWERS[2], mid + tangent * 13.5 + Vector3(0.0, -26.0, 0.0), Vector3(0.0, yaw, 0.0), Vector3(1.0, 1.0, 1.0)))
		pieces.append(_piece_v(TOWER, mid - tangent * 13.5 + Vector3(0.0, -26.0, 0.0), Vector3(0.0, yaw, 0.0), Vector3(2.2, 2.2, 2.2)))
	pieces.append(_piece_v(RAMPS[2], mid + Vector3(cos(side_b), 0.0, sin(side_b)) * 22.0 + Vector3(0.0, -3.5, 0.0), Vector3(0.0, _yaw_radial(side_b), 0.0), Vector3(6.5, 4.0, 5.0)))

	bonus_spots.append(a_deck + Vector3(0.0, 0.5, 0.0))
	bonus_spots.append(b_deck + Vector3(0.0, 0.5, 0.0))
	bonus_spots.append(s_deck + Vector3(0.0, 0.5, 0.0))
	_dress_structure(pieces, rng, mid, angle, 26.0, 5, 0.0)
	return mid + Vector3(0.0, 0.8, 0.0)

func _bay_outer_abyss(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# Asymmetric hollow-center perimeter climbing:
	# zone_axis hemisphere = continuous arched cliffside galleries & hanging winch cages;
	# opposite hemisphere = sparse plunging express ribbed iron chutes down a sheer cliff!
	var a_deck := _wall_abutment(pieces, shell, rng, angle, y, 26.0, 1.15)
	var arc_step := rng.randf_range(0.55, 0.82) * (1.0 if bay % 2 == 0 else -1.0)
	var b_angle := fposmod(angle + arc_step, TAU)
	var b_deck := _wall_abutment(pieces, shell, rng, b_angle, y - 16.0, 28.0, 1.1)

	var rim_a := a_deck + (b_deck - a_deck).normalized() * 12.0 + Vector3(0.0, -2.0, 0.0)
	var rim_b := b_deck + (a_deck - b_deck).normalized() * 12.0 + Vector3(0.0, -2.0, 0.0)
	_viaduct_span(pieces, rng, rim_a, rim_b, 14.5, 5.6, true, 0.05)

	# Hanging winch cage physically suspended by structural iron trusses from the gallery viaduct & cliff wall.
	if bay % 2 == 0:
		var bridge_mid := rim_a.lerp(rim_b, 0.5)
		var cage_pt := bridge_mid + Vector3(-cos(angle) * 14.0, -6.0, -sin(angle) * 14.0)
		_truss_between(pieces, bridge_mid + Vector3(0.0, -2.0, 0.0), cage_pt + Vector3(0.0, 4.0, 0.0), 0.9)
		_truss_between(pieces, _wall_point(shell, angle, y - 6.0, -8.0), cage_pt + Vector3(0.0, 4.0, 0.0), 0.9)
		var cage := _piece_v(PROC_CAGE, cage_pt, Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(1.05, 1.15, 1.05))
		if bay % 4 == 0:
			_with_light(cage, _biome_light_color("outer_abyss"), 2.3, 20.0)
		pieces.append(cage)

	# Opposite fast-chute lane: in donut/ring mode, mount the express chute directly onto the INNER center spike
	# facing the outer cliff gallery so players can zip between both walls!
	var in_ring := _core_radius(shell, angle, y) > 0.5
	var fast_a := fposmod(angle + (0.28 if bay % 2 == 0 else -0.28), TAU) if in_ring else fposmod(zone_axis + PI + rng.randf_range(-0.42, 0.42), TAU)
	var fast_top := _core_abutment(pieces, shell, rng, fast_a, y - 4.0, 20.0, 0.92) if in_ring else _wall_abutment(pieces, shell, rng, fast_a, y - 4.0, 18.0, 0.88)
	var fast_bot := _core_point(shell, fposmod(fast_a + 0.36 * (1.0 if bay % 2 == 0 else -1.0), TAU), y - 50.0, 18.0) if in_ring else _wall_point(shell, fposmod(fast_a + 0.34 * (1.0 if bay % 2 == 0 else -1.0), TAU), y - 54.0, 16.0)
	if bay % 2 == 0:
		_fluted_chute_between(pieces, fast_top + Vector3(0.0, -2.0, 0.0), fast_bot, 1.25)
	else:
		_pipe_between(pieces, fast_top + Vector3(0.0, -2.5, 0.0), fast_bot, 3.3)
	bonus_spots.append(fast_top + Vector3(0.0, 0.5, 0.0))

	if bay % 3 == 0 or in_ring:
		_truss_between(pieces, a_deck + Vector3(0.0, -1.5, 0.0), fast_top + Vector3(0.0, -1.5, 0.0), 1.1)

	_monumental_plaza(pieces, rng, a_deck + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 2.4, 0)
	bonus_spots.append(b_deck + Vector3(0.0, 0.5, 0.0))
	_dress_structure(pieces, rng, a_deck, angle, 20.0, 3, 0.06)
	return a_deck + Vector3(0.0, 0.8, 0.0)

func _bay_central_monolith(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# Colossal central spire offset ~24m toward zone_axis: alternating fluted monolith obelisks & ghost towers
	# break up the repetitive single-Tower core silhouette!
	var sc := _shell_center(shell, y)
	var core_offset := Vector3(sc.x + cos(zone_axis) * 24.0, 0.0, sc.y + sin(zone_axis) * 24.0)
	var center := core_offset + Vector3(cos(angle) * 26.0, y, sin(angle) * 26.0)
	var yaw := _yaw_radial(angle)

	if bay % 2 == 0:
		pieces.append(_piece_v(PROC_OBELISK, core_offset + Vector3(0.0, y + 6.0, 0.0), Vector3(0.0, yaw, 0.0), Vector3(3.4, 3.1, 3.4)))
		if bay % 4 == 0:
			_grounded_brazier(pieces, center + Vector3(-sin(angle) * 6.5, 0.4, cos(angle) * 6.5), yaw, "central_monolith", 2.4, 22.0)
	else:
		pieces.append(_piece_v(TOWER, core_offset + Vector3(0.0, y - 54.0, 0.0), Vector3(0.0, yaw, 0.0), Vector3(4.4, 3.0, 4.4)))
		pieces.append(_piece_v(GHOST_TOWERS[2], core_offset + Vector3(cos(angle + 1.5) * 18.0, y - 36.0, sin(angle + 1.5) * 18.0), Vector3(0.0, yaw + 0.8, 0.0), Vector3(1.1, 1.15, 1.1)))
	_monumental_plaza(pieces, rng, center + Vector3(0.0, 0.4, 0.0), yaw, 3.3, 1)

	var opp_balcony := core_offset + Vector3(-cos(angle + rng.randf_range(-0.35, 0.35)) * rng.randf_range(26.0, 34.0), y - rng.randf_range(10.0, 18.0), -sin(angle + rng.randf_range(-0.35, 0.35)) * rng.randf_range(26.0, 34.0))
	_monumental_plaza(pieces, rng, opp_balcony + Vector3(0.0, 0.3, 0.0), yaw + PI, 2.6, 2)
	_varied_viaduct_span(pieces, rng, center + Vector3(0.0, -1.5, 0.0), opp_balcony + Vector3(0.0, -1.5, 0.0), 15.0, 5.8, false, 0.0, 0.42)
	if bay % 2 == 0:
		pieces.append(_piece_v(RAMPS[3], center.lerp(opp_balcony, 0.5) + Vector3(0.0, -2.5, 0.0), Vector3(0.0, yaw + PI * 0.5, 0.0), Vector3(7.5, 5.0, 5.8)))

	# Rotating flying buttresses: vary count (2 or 3), rotate azimuth per bay, and break non-primary spokes
	# in the middle or on one side so the central monolith never turns into a repetitive vertical ladder!
	var spoke_rims: Array[Vector3] = []
	var spoke_count := 3 if (bay % 3 != 1) else 2
	var spoke_base := fposmod(zone_axis + float(bay) * 0.62 + rng.randf_range(-0.24, 0.24), TAU)
	var intact_idx := bay % spoke_count
	for i in spoke_count:
		var spread := 1.25 if spoke_count == 3 else 1.65
		var spoke_a := fposmod(spoke_base + (float(i) - float(spoke_count - 1) * 0.5) * spread + rng.randf_range(-0.18, 0.18), TAU)
		var wall_anchor := _wall_point(shell, spoke_a, y - rng.randf_range(16.0, 28.0) - float(i) * 4.0, -12.0)
		var core_rim := core_offset + Vector3(cos(spoke_a) * 24.0, y - rng.randf_range(2.0, 8.0), sin(spoke_a) * 24.0)
		if i == intact_idx:
			_box_between(pieces, wall_anchor, core_rim, 12.0, 8.0)
			var wall_deck := _wall_abutment(pieces, shell, rng, spoke_a, y - 8.0, 22.0, 1.0)
			_varied_viaduct_span(pieces, rng, core_rim + Vector3(0.0, 1.5, 0.0), wall_deck, 13.0, 5.4, true, 0.0, 0.35)
			bonus_spots.append(wall_deck + Vector3(0.0, 0.5, 0.0))
		else:
			_varied_box_span(pieces, rng, wall_anchor, core_rim, 11.5, 7.5, 0.68, 0.06)
		var mid_ring := wall_anchor.lerp(core_rim, rng.randf_range(0.38, 0.56)) + Vector3(0.0, 4.5, 0.0)
		spoke_rims.append(mid_ring)
	# Elevated perimeter catwalk (often broken into a grapple stub!) weaving between flying buttresses.
	if spoke_rims.size() >= 2:
		_varied_catwalk_span(pieces, rng, spoke_rims[0], spoke_rims[1], 1.45, 0.50)
	if spoke_rims.size() >= 3 and bay % 2 == 0:
		_varied_catwalk_span(pieces, rng, spoke_rims[1], spoke_rims[2], 1.45, 0.58)

	bonus_spots.append(opp_balcony + Vector3(0.0, 0.8, 0.0))
	_dress_structure(pieces, rng, center, angle, 26.0, 5, 0.04)
	return center + Vector3(0.0, 0.8, 0.0)

func _bay_shattered_collapse(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# Asymmetric tectonic landslide with jagged fractured slabs, bent iron trusses, and tumbled stone spheres!
	var a_deck := _wall_abutment(pieces, shell, rng, angle, y + 6.0, 42.0, 1.2)
	var b_angle := fposmod(zone_axis + rng.randf_range(-1.15, 1.15), TAU)
	if absf(_angle_diff(angle, b_angle)) < 0.45:
		b_angle = fposmod(angle + 1.1, TAU)
	var b_deck := _wall_abutment(pieces, shell, rng, b_angle, y - 16.0, 38.0, 1.15)
	var mid := a_deck.lerp(b_deck, rng.randf_range(0.42, 0.58))

	_viaduct_span(pieces, rng, a_deck, b_deck, 18.0, 6.8, true, 0.44)

	# Fallen diagonal Tower or sheared iron truss crashing from the zone_axis cliff out toward the opposite cliff scar!
	var scar_a := fposmod(zone_axis + PI + rng.randf_range(-0.5, 0.5), TAU)
	var fall_start := _wall_point(shell, angle, y + 18.0, -8.0)
	var fall_end := _wall_point(shell, scar_a, y - 34.0, 32.0)
	_fallen_tower_between(pieces, fall_start, mid.lerp(fall_end, 0.55), rng.randf_range(2.2, 2.9))
	if bay % 2 == 0:
		var scar_deck := _wall_abutment(pieces, shell, rng, scar_a, y - 22.0, 20.0, 0.9)
		_truss_between(pieces, mid + Vector3(0.0, -3.5, 0.0), scar_deck + Vector3(0.0, -1.5, 0.0), 1.15)
		bonus_spots.append(scar_deck + Vector3(0.0, 0.6, 0.0))

	for i in 3:
		var t_span := 0.25 + float(i) * 0.25
		var sp := a_deck.lerp(b_deck, t_span) + Vector3(0.0, rng.randf_range(-1.5, 1.0), 0.0)
		var rot := Vector3(rng.randf_range(-0.35, 0.35), rng.randf_range(0.0, TAU), rng.randf_range(-0.35, 0.35))
		if i == 0:
			pieces.append(_piece_v(PROC_SLAB, sp, rot, Vector3(1.35, 1.35, 1.35)))
		elif i == 1:
			pieces.append(_piece_v(STONE_SPHERE if bay % 2 == 0 else BUILDING_RECT, sp, rot, Vector3(1.5, 1.5, 1.5) if bay % 2 == 0 else Vector3(2.0, 2.0, 2.0)))
		else:
			pieces.append(_piece_v(BROKEN, sp, rot, Vector3(2.0, 2.2, 2.0)))

	_monumental_plaza(pieces, rng, mid + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 3.0, 0)
	if bay % 3 == 1:
		_grounded_brazier(pieces, a_deck + Vector3(0.0, 0.3, 0.0), _yaw_radial(angle), "shattered_collapse", 2.2, 18.0)
	bonus_spots.append(a_deck + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(b_deck + Vector3(0.0, 0.6, 0.0))
	_dress_structure(pieces, rng, mid, angle, 26.0, 5, 0.48)
	return mid + Vector3(0.0, 0.8, 0.0)

func _bay_root_labyrinth(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# Dense root canopy biased heavily toward zone_axis: gnarled procedural root arches, mossy catwalks,
	# and overgrown ancient treehouse ruins replacing repetitive Roots.glb spam!
	var decks: Array[Vector3] = []
	var offsets := [-0.85, 0.0, 0.92]
	for i in 3:
		var a := fposmod(zone_axis + float(offsets[i]) + rng.randf_range(-0.18, 0.18), TAU)
		var ay := y - float(i) * 7.0
		var d := _wall_abutment(pieces, shell, rng, a, ay, rng.randf_range(40.0, 58.0), 1.25)
		decks.append(d)
		if i % 2 == 0:
			pieces.append(_piece_v(PROC_ROOT_ARCH, d + Vector3(0.0, 0.5, 0.0), Vector3(0.0, _yaw_radial(a), 0.0), Vector3(1.55, 1.65, 1.55)))
		else:
			pieces.append(_piece_v(ROOTS, _wall_point(shell, a, ay + 18.0, 12.0), Vector3(0.28, _yaw_radial(a), 0.1), Vector3(4.2, 4.5, 4.0)))
		bonus_spots.append(d + Vector3(0.0, 0.5, 0.0))

	var hub := (decks[0] + decks[1] + decks[2]) / 3.0 + Vector3(0.0, -4.0, 0.0)
	for i in 3:
		if i == 1:
			_catwalk_between(pieces, decks[i] + Vector3(0.0, -0.5, 0.0), hub + Vector3(0.0, -0.5, 0.0), 1.65)
		else:
			_viaduct_span(pieces, rng, decks[i] + Vector3(0.0, -2.5, 0.0), hub + Vector3(0.0, -2.5, 0.0), 15.0, 5.8, i == 0, 0.12)
		_beam_between(pieces, decks[i] + Vector3(0.0, -7.5, 0.0), hub + Vector3(0.0, -7.5, 0.0), 2.1)
		var mid_shelf := decks[i].lerp(hub, 0.5) + Vector3(0.0, -1.0, 0.0)
		if i == 2:
			pieces.append(_piece_v(PROC_ROOT_ARCH, mid_shelf + Vector3(0.0, -0.4, 0.0), Vector3(0.0, _yaw_tangent(angle + float(i)), 0.0), Vector3(1.25, 1.35, 1.25)))
		else:
			pieces.append(_piece_v(BROKEN, mid_shelf + Vector3(0.0, -2.2, 0.0), Vector3(0.0, _yaw_radial(angle + float(i)), 0.0), Vector3(1.8, 2.2, 1.8)))
		if i == 1:
			bonus_spots.append(mid_shelf + Vector3(0.0, 0.8, 0.0))

	_monumental_plaza(pieces, rng, hub + Vector3(0.0, 0.3, 0.0), _yaw_radial(angle), 3.4, 0)
	# Wall-to-wall elevated root canopy crossover taking advantage of the narrowed labyrinth throat!
	var opp_root_a := fposmod(zone_axis + PI + rng.randf_range(-0.45, 0.45), TAU)
	var opp_root_pt := _wall_point(shell, opp_root_a, y - 8.0, 18.0)
	_box_between(pieces, _wall_point(shell, opp_root_a, y - 11.5, -14.0), opp_root_pt + Vector3(0.0, -3.5, 0.0), 14.0, 6.0)
	_catwalk_between(pieces, hub + Vector3(0.0, 0.2, 0.0), opp_root_pt + Vector3(0.0, 0.2, 0.0), 1.55)
	pieces.append(_piece_v(PROC_ROOT_ARCH, hub.lerp(opp_root_pt, 0.5) + Vector3(0.0, -0.5, 0.0), Vector3(0.0, _yaw_radial(opp_root_a), 0.0), Vector3(1.4, 1.5, 1.4)))
	bonus_spots.append(opp_root_pt + Vector3(0.0, 0.7, 0.0))
	if bay % 3 == 0:
		_grounded_brazier(pieces, decks[0] + Vector3(0.0, 0.3, 0.0), _yaw_radial(angle), "root_labyrinth", 2.2, 20.0)
	# Watertight ancient mossy stone dome ruin or grounded expedition tent on the hub rim
	if bay % 2 == 0:
		pieces.append(_piece_v(BUILDING_ROUND, hub + Vector3(cos(angle + 2.1) * 14.0, -1.2, sin(angle + 2.1) * 14.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(1.4, 1.4, 1.4)))
	else:
		pieces.append(_piece_v(TENT, hub + Vector3(cos(angle + 1.4) * 9.5, 0.2, sin(angle + 1.4) * 9.5), Vector3(0.0, _yaw_radial(angle + 0.5), 0.0), Vector3(1.5, 1.5, 1.5)))
	_dress_structure(pieces, rng, hub, angle, 26.0, 6, 0.18)
	return hub + Vector3(0.0, 0.8, 0.0)

func _bay_spire_chasm(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# Gothic volcanic spire cathedral: hexagonal basalt clusters, fluted obelisks, and gaunt ghost spires
	# replacing repetitive Spikes_01/02 anchors! In donut/ring mode, fangs erupt from BOTH inner & outer cliffs!
	var in_ring := _core_radius(shell, angle, y) > 0.5
	var fang_a := fposmod(angle + rng.randf_range(-0.25, 0.25), TAU) if in_ring else fposmod(zone_axis + rng.randf_range(-0.55, 0.55), TAU)
	var fang_b := fposmod(angle + (0.62 if bay % 2 == 0 else -0.62), TAU) if in_ring else fposmod(zone_axis + (1.15 if bay % 2 == 0 else -1.15), TAU)
	var chute_a := fposmod(angle + (0.28 if bay % 2 == 0 else -0.28), TAU) if in_ring else fposmod(zone_axis + PI + rng.randf_range(-0.45, 0.45), TAU)

	var d0 := _wall_abutment(pieces, shell, rng, fang_a, y, rng.randf_range(34.0, 48.0), 1.2)
	var d1 := _wall_abutment(pieces, shell, rng, fang_b, y - 10.0, rng.randf_range(30.0, 44.0), 1.15)
	var d2 := _core_abutment(pieces, shell, rng, chute_a, y - 14.0, 26.0, 1.05) if in_ring else _wall_abutment(pieces, shell, rng, chute_a, y - 18.0, 26.0, 1.0)
	var anchors: Array[Vector3] = [d0, d1, d2]
	var angs := [fang_a, fang_b, chute_a]
	for i in 3:
		if i == 0:
			pieces.append(_piece_v(PROC_BASALT, anchors[i] + Vector3(0.0, -0.4, 0.0), Vector3(0.0, _yaw_radial(angs[i]), 0.0), Vector3(1.85, 2.35, 1.85)))
			if bay % 3 == 0:
				_grounded_brazier(pieces, anchors[i] + Vector3(0.0, 0.1, 0.0), _yaw_radial(angs[i]), "spire_chasm", 2.3, 20.0)
		elif i == 1:
			pieces.append(_piece_v(PROC_OBELISK, anchors[i] + Vector3(0.0, 4.0, 0.0), Vector3(0.0, _yaw_radial(angs[i]), 0.0), Vector3(1.45, 1.8, 1.45)))
		else:
			pieces.append(_piece_v(SPIRES[1], anchors[i] + Vector3(0.0, -28.0, 0.0), Vector3(rng.randf_range(-0.18, 0.18), _yaw_radial(angs[i]), 0.0), Vector3(2.4, 2.8, 2.4)))
		bonus_spots.append(anchors[i] + Vector3(0.0, 0.5, 0.0))

	var center := (d0 * 0.45 + d1 * 0.35 + d2 * 0.20) + Vector3(0.0, -6.0, 0.0)
	if in_ring:
		var mid_r := (_core_radius(shell, angle, y - 6.0) + _wall_radius(shell, angle, y - 6.0)) * 0.5
		var sc := _shell_center(shell, y - 8.0)
		center = Vector3(sc.x + cos(angle) * mid_r, y - 8.0, sc.y + sin(angle) * mid_r)
	var rim0 := center + (d0 - center).normalized() * 14.0 + Vector3(0.0, -2.5, 0.0)
	var rim1 := center + (d1 - center).normalized() * 14.0 + Vector3(0.0, -2.5, 0.0)
	var rim2 := center + (d2 - center).normalized() * 14.0 + Vector3(0.0, -2.5, 0.0)
	_viaduct_span(pieces, rng, d0 + Vector3(0.0, -2.0, 0.0), rim0, 16.0, 6.2, false, 0.08)
	_fluted_chute_between(pieces, d1 + Vector3(0.0, -2.0, 0.0), rim1, 1.25)
	_pipe_between(pieces, rim2, d2 + Vector3(0.0, -2.5, 0.0), 3.4)

	_monumental_plaza(pieces, rng, center + Vector3(0.0, 0.2, 0.0), _yaw_radial(angle), 3.1, 2)
	pieces.append(_piece_v(PROC_BASALT, center + Vector3(0.0, -2.2, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.1, 2.4, 2.1)))
	pieces.append(_piece_v(RAMPS[3], center.lerp(d1, 0.5) + Vector3(0.0, -3.5, 0.0), Vector3(0.0, _yaw_radial(fang_b), 0.0), Vector3(7.5, 5.5, 6.0)))
	_dress_structure(pieces, rng, center, angle, 24.0, 4, 0.14)
	return center + Vector3(0.0, 0.8, 0.0)

# --- FOUR NEW BIOMES (EXPANDING SPARSITY SPECTRUM + HORIZONTAL ASYMMETRY) ---

func _bay_void_chasm(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# ULTRA-SPARSE VERTIGINOUS ABYSS with stark basalt cliff outcrops & eerie suspended iron lantern cages!
	var main_deck := _wall_abutment(pieces, shell, rng, angle, y, rng.randf_range(34.0, 52.0), 1.05)
	_monumental_plaza(pieces, rng, main_deck + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 2.3, 2)

	var in_ring := _core_radius(shell, angle, y) > 0.5
	var step_dir := 1.0 if bay % 2 == 0 else -1.0
	var side_a := fposmod(angle + step_dir * rng.randf_range(0.45, 0.72), TAU) if in_ring else fposmod(zone_axis + step_dir * rng.randf_range(0.65, 1.05), TAU)
	var side_deck := _core_abutment(pieces, shell, rng, side_a, y - 22.0, rng.randf_range(22.0, 32.0), 0.98) if in_ring else _wall_abutment(pieces, shell, rng, side_a, y - 28.0, rng.randf_range(26.0, 40.0), 0.95)
	if bay % 2 == 0:
		_truss_between(pieces, main_deck + Vector3(0.0, -1.5, 0.0), side_deck + Vector3(0.0, -1.5, 0.0), 1.05)
	else:
		_pipe_between(pieces, main_deck + Vector3(0.0, -2.5, 0.0), side_deck + Vector3(0.0, -2.5, 0.0), 3.0)
	bonus_spots.append(side_deck + Vector3(0.0, 0.5, 0.0))

	# On the far sheer void wall (or inner spike wall in ring mode!), alternate basalt spire catches & iron lantern cages!
	if bay % 2 == 0:
		var void_a := fposmod(angle - step_dir * 0.5, TAU) if in_ring else fposmod(zone_axis + PI + rng.randf_range(-0.4, 0.4), TAU)
		var spur := _core_point(shell, void_a, y - 20.0, 22.0) if in_ring else _wall_point(shell, void_a, y - 22.0, 26.0)
		var spur_root := _core_point(shell, void_a, y - 22.0, -10.0) if in_ring else _wall_point(shell, void_a, y - 24.0, -10.0)
		var bas := _piece_v(PROC_BASALT, spur + Vector3(0.0, 0.2, 0.0), Vector3(0.0, _yaw_radial(void_a), 0.0), Vector3(1.5, 2.2, 1.5))
		pieces.append(bas)
		_box_between(pieces, spur_root, spur + Vector3(0.0, -2.0, 0.0), 12.0, 6.0)
		bonus_spots.append(spur + Vector3(0.0, 1.2, 0.0))
	else:
		var cage_a := fposmod(angle + 0.35, TAU) if in_ring else fposmod(zone_axis + PI * 0.5, TAU)
		var cage_r := (_core_radius(shell, cage_a, y - 16.0) + _wall_radius(shell, cage_a, y - 16.0)) * 0.5 if in_ring else 32.0
		var sc := _shell_center(shell, y - 16.0)
		var ring_pt := Vector3(sc.x + cos(cage_a) * cage_r, y - 16.0, sc.y + sin(cage_a) * cage_r)
		_truss_between(pieces, _wall_point(shell, cage_a, y - 10.0, -10.0), ring_pt + Vector3(0.0, 4.0, 0.0), 0.95)
		_truss_between(pieces, (_core_point(shell, cage_a, y - 12.0, -8.0) if in_ring else main_deck + Vector3(0.0, -2.0, 0.0)), ring_pt + Vector3(0.0, 4.0, 0.0), 0.9)
		var cage := _piece_v(PROC_CAGE, ring_pt, Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(1.15, 1.25, 1.15))
		if bay % 3 == 1:
			_with_light(cage, _biome_light_color("void_chasm"), 2.4, 24.0)
		pieces.append(cage)

	_dress_structure(pieces, rng, main_deck, angle, 18.0, 2, 0.08)
	return main_deck + Vector3(0.0, 0.8, 0.0)

func _bay_cantilever_shelves(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# SPARSE-MEDIUM STRONGLY ASYMMETRIC:
	# Dominant cliff projects braced cantilevered timber-and-stone diving-board shelves & planked catwalks;
	# opposite cliff (or INNER center spike in ring mode!) holds opposing diving boards & fluted express chutes!
	var cr := _core_radius(shell, angle, y)
	var wr := _wall_radius(shell, angle, y)
	var in_ring := cr > 0.5
	var shelf_len := minf(rng.randf_range(76.0, 108.0), (wr - cr) * 0.48) if in_ring else rng.randf_range(76.0, 108.0)
	var wall_root := _wall_point(shell, angle, y, -16.0)
	var shelf_tip := _wall_point(shell, angle, y, shelf_len)
	var under_brace := _wall_point(shell, angle, y - 54.0, -10.0)

	_viaduct_span(pieces, rng, wall_root, shelf_tip, 20.0, 7.2, bay % 2 == 0, 0.04)
	_box_between(pieces, under_brace, wall_root.lerp(shelf_tip, 0.65) + Vector3(0.0, -7.0, 0.0), 14.0, 10.0)
	_monumental_plaza(pieces, rng, shelf_tip + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 2.7, 1)
	# Cantilevered lookout deck embedded into the nose of the diving board plaza!
	var inward_dir := Vector3(-cos(angle), 0.0, -sin(angle))
	_balcony_at(pieces, shelf_tip + inward_dir * 2.0 + Vector3(0.0, 0.4, 0.0), inward_dir, 1.35, 1.35)
	if bay % 3 == 0:
		_grounded_brazier(pieces, shelf_tip + inward_dir * 8.0 + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), "cantilever_shelves", 2.2, 20.0)

	# Flank stepping shelf extended with a planked timber catwalk & grounded stone connector ramp.
	var flank_a := fposmod(zone_axis + (0.72 if bay % 2 == 0 else -0.72), TAU)
	var flank_tip := _wall_point(shell, flank_a, y - 24.0, rng.randf_range(52.0, 76.0))
	_catwalk_between(pieces, _wall_point(shell, flank_a, y - 24.0, -10.0), flank_tip, 2.35)
	_box_between(pieces, shelf_tip + Vector3(0.0, -3.5, 0.0), flank_tip + Vector3(0.0, -3.5, 0.0), 12.0, 5.2)
	pieces.append(_piece_v(RAMPS[2], shelf_tip.lerp(flank_tip, 0.5) + Vector3(0.0, -2.5, 0.0), Vector3(0.0, _yaw_radial(flank_a), 0.0), Vector3(6.8, 4.5, 5.2)))
	bonus_spots.append(flank_tip + Vector3(0.0, 0.8, 0.0))

	# Opposite wall: steep plunging ribbed fluted iron express chute!
	var opp_a := fposmod(angle + (0.35 if bay % 2 == 0 else -0.35), TAU) if in_ring else fposmod(zone_axis + PI + rng.randf_range(-0.35, 0.35), TAU)
	var opp_top := _core_abutment(pieces, shell, rng, opp_a, y - 8.0, 26.0, 1.0) if in_ring else _wall_abutment(pieces, shell, rng, opp_a, y - 6.0, 22.0, 0.92)
	var opp_bot := _core_point(shell, fposmod(opp_a + (0.28 if bay % 2 == 0 else -0.28), TAU), y - 54.0, 20.0) if in_ring else _wall_point(shell, fposmod(opp_a + (0.28 if bay % 2 == 0 else -0.28), TAU), y - 62.0, 22.0)
	if in_ring:
		_catwalk_between(pieces, shelf_tip + Vector3(0.0, 0.2, 0.0), opp_top + Vector3(0.0, 0.2, 0.0), 1.65)
	_fluted_chute_between(pieces, opp_top + Vector3(0.0, -2.0, 0.0), opp_bot, 1.3)
	bonus_spots.append(opp_top + Vector3(0.0, 0.6, 0.0))

	_dress_structure(pieces, rng, shelf_tip, angle, 22.0, 3, 0.05)
	return shelf_tip + Vector3(0.0, 0.8, 0.0)

func _bay_split_canyon(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# TRUE TWO-LANE STRATEGIC CHOICE with distinct lane architecture & contrasting non-teal lane lighting!
	# LANE A (zone_axis): Warm torch-lit Fortified Switchback Fortress (vaulted arches, turret caps, catwalks).
	# LANE B (zone_axis + PI): Crimson ember-lit Express Abyss Chute (fluted iron chutes, basalt fang landings).
	var safe_a := fposmod(zone_axis + rng.randf_range(-0.42, 0.42), TAU)
	var safe_b := fposmod(zone_axis + (0.68 if bay % 2 == 0 else -0.68), TAU)
	var safe_hi := _wall_abutment(pieces, shell, rng, safe_a, y, 42.0, 1.25, false, true)
	var safe_lo := _wall_abutment(pieces, shell, rng, safe_b, y - 22.0, 44.0, 1.15, false, true)
	_viaduct_span(pieces, rng, safe_hi, safe_lo, 18.0, 6.6, true, 0.0)
	pieces.append(_piece_v(RAMPS[2], safe_hi.lerp(safe_lo, 0.5) + Vector3(0.0, -1.5, 0.0), Vector3(0.0, _yaw_radial(safe_b), 0.0), Vector3(6.8, 4.4, 5.4)))
	_monumental_plaza(pieces, rng, safe_hi + Vector3(0.0, 0.4, 0.0), _yaw_radial(safe_a), 2.8, 1)
	pieces.append(_piece_v(TOWER_01, safe_hi + Vector3(cos(safe_a) * 8.0, 0.3, sin(safe_a) * 8.0), Vector3(0.0, _yaw_radial(safe_a), 0.0), Vector3(2.8, 3.0, 2.8)))
	if bay % 3 == 0:
		_grounded_brazier(pieces, safe_lo + Vector3(0.0, 0.2, 0.0), _yaw_radial(safe_b), "split_canyon", 2.2, 20.0)
	bonus_spots.append(safe_lo + Vector3(0.0, 0.6, 0.0))

	# Express Lane on the opposite canyon wall: ribbed fluted chutes + hexagonal basalt spire landings!
	var exp_a := fposmod(zone_axis + PI + rng.randf_range(-0.36, 0.36), TAU)
	var exp_b := fposmod(exp_a + (0.45 if bay % 2 == 0 else -0.45), TAU)
	var exp_hi := _wall_abutment(pieces, shell, rng, exp_a, y + 4.0, 24.0, 0.92)
	var exp_lo := _wall_point(shell, exp_b, y - 48.0, 26.0)
	_fluted_chute_between(pieces, exp_hi + Vector3(0.0, -2.0, 0.0), exp_lo, 1.32)
	pieces.append(_piece_v(PROC_BASALT, exp_lo + Vector3(0.0, 0.2, 0.0), Vector3(0.0, _yaw_radial(exp_b), 0.0), Vector3(1.6, 2.2, 1.6)))
	if bay % 3 == 1:
		_grounded_brazier(pieces, exp_hi + Vector3(0.0, 0.2, 0.0), _yaw_radial(exp_a), "split_canyon", 2.2, 20.0, Color(0.94, 0.14, 0.22))
	bonus_spots.append(exp_hi + Vector3(0.0, 0.6, 0.0))

	# Crossover catwalk spanning the central canyon chasm — alternates full bridge, center-broken gap, and sheared stubs!
	if bay % 2 == 0 or rng.randf() < 0.35:
		_varied_catwalk_span(pieces, rng, safe_hi + Vector3(0.0, 0.12, 0.0), exp_hi + Vector3(0.0, 0.12, 0.0), 1.9, 0.55)

	# First-Kiln-style narrow cliffside rescue ledges along left & right flanks (irregular spacing & skipped tiers to avoid ladder rhythm).
	for flank_sign in [-1.0, 1.0]:
		var flank_base := fposmod(zone_axis + float(flank_sign) * (PI * 0.5), TAU)
		var skip_tier := rng.randi_range(0, 2)
		for tier in 3:
			if tier == skip_tier and (bay + int(flank_sign > 0.0)) % 2 == 0:
				continue
			var zig := rng.randf_range(0.14, 0.34) * (1.0 if ((bay + tier) % 2 == 0) else -1.0)
			var la := fposmod(flank_base + zig, TAU)
			var ly := y - 5.0 - float(tier) * rng.randf_range(13.5, 18.5) + rng.randf_range(-3.0, 3.0)
			var jut := rng.randf_range(9.5, 16.5)
			var wall_in := _wall_point(shell, la, ly - 1.8, -12.0)
			var shelf_out := _wall_point(shell, la, ly - 1.8, jut)
			_box_between(pieces, wall_in, shelf_out, 6.2, 3.2, 0.04, 2.5)
			# Narrow tangential lip along the cliff face so the climber has a readable foothold to traverse onto.
			var lip_a := _wall_point(shell, fposmod(la - 0.10, TAU), ly - 1.5, jut * 0.72)
			var lip_b := _wall_point(shell, fposmod(la + 0.10, TAU), ly - 2.1, jut * 0.72)
			_box_between(pieces, lip_a, lip_b, 4.4, 2.6, 0.03, 1.8)
			if (bay + tier) % 2 == 0:
				var cant_r := _wall_point(shell, la, ly - 5.5, -2.0)
				pieces.append(_rock_piece(ROCKS[1], cant_r, _rock_tumble(cant_r, rng), _rock_scale(Vector3(2.2, 1.9, 2.0), rng), rng))

	_dress_structure(pieces, rng, safe_hi, safe_a, 24.0, 4, 0.06)
	return safe_hi + Vector3(0.0, 0.8, 0.0)

func _bay_sunken_warren(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# ULTRA-DENSE CLAUSTROPHOBIC VAULTED CATACOMBS with ribbed vault arches, sunken dome vaults, and fractured rubble!
	var a0 := fposmod(zone_axis - 0.75, TAU)
	var a1 := fposmod(zone_axis, TAU)
	var a2 := fposmod(zone_axis + 0.80, TAU)
	var d0 := _wall_abutment(pieces, shell, rng, a0, y + 4.0, 46.0, 1.25, false, true)
	var d1 := _wall_abutment(pieces, shell, rng, a1, y - 4.0, 54.0, 1.3, false, true)
	var d2 := _wall_abutment(pieces, shell, rng, a2, y - 10.0, 46.0, 1.25, false, true)
	var hub := (d0 + d1 + d2) / 3.0 + Vector3(0.0, -2.0, 0.0)

	_viaduct_span(pieces, rng, d0, hub, 18.0, 6.8, true, 0.05)
	_viaduct_span(pieces, rng, d1, hub, 18.0, 6.8, true, 0.05)
	_viaduct_span(pieces, rng, d2, hub, 16.0, 6.4, true, 0.05)

	# Overhead vaulted lintel slabs + ribbed Gothic arches + upper mezzanine gallery creating tight multi-story catacombs!
	var roof_a := d0.lerp(hub, 0.5) + Vector3(0.0, 14.0, 0.0)
	var roof_b := d2.lerp(hub, 0.5) + Vector3(0.0, 14.0, 0.0)
	_box_between(pieces, roof_a, roof_b, 20.0, 5.5, 0.06)
	_vault_arch(pieces, d0.lerp(hub, 0.45), _yaw_radial(a0), 17.0, 1.05)
	_vault_arch(pieces, d2.lerp(hub, 0.45), _yaw_radial(a2), 15.5, 1.02)
	# Upper catacomb mezzanine bridge linking the d0 & d2 flanks above the main viaducts.
	_catwalk_between(pieces, d0 + Vector3(0.0, 0.35, 0.0), d2 + Vector3(0.0, 0.35, 0.0), 1.45)
	if bay % 3 == 0:
		_grounded_brazier(pieces, d0 + Vector3(0.0, 0.2, 0.0), _yaw_radial(a0), "sunken_warren", 2.2, 18.0)
	pieces.append(_piece_v(STRUCT_01_MB, d1.lerp(d2, 0.5) + Vector3(0.0, 0.5, 0.0), Vector3(0.0, _yaw_tangent(a2), 0.0), Vector3(2.2, 2.4, 2.2)))

	# Opposite side: fractured caved-in masonry slabs & flanking crawlspace catwalk guarding the tight drop-chimney.
	var chim_a := fposmod(zone_axis + PI, TAU)
	var chim_wall := _wall_point(shell, chim_a, y - 16.0, -8.0)
	var chim_tip := chim_wall.lerp(hub, 0.55)
	_viaduct_span(pieces, rng, hub + Vector3(0.0, -4.0, 0.0), chim_tip, 14.0, 6.0, false, 0.12)
	pieces.append(_piece_v(PROC_SLAB, chim_tip + Vector3(0.0, -2.0, 0.0), Vector3(0.18, _yaw_radial(chim_a), -0.14), Vector3(1.15, 1.1, 1.15)))
	var side_alc_a := fposmod(chim_a + (0.65 if bay % 2 == 0 else -0.65), TAU)
	var side_alc_pt := _wall_point(shell, side_alc_a, y - 18.0, 14.0)
	_box_between(pieces, _wall_point(shell, side_alc_a, y - 21.0, -12.0), side_alc_pt + Vector3(0.0, -3.0, 0.0), 12.0, 5.2)
	_catwalk_between(pieces, chim_tip + Vector3(0.0, -0.5, 0.0), side_alc_pt, 1.35)

	_monumental_plaza(pieces, rng, hub + Vector3(0.0, 0.4, 0.0), _yaw_radial(a1), 3.4, 1)
	if bay % 2 == 1:
		pieces.append(_piece_v(BROKEN_KILN, hub + Vector3(cos(a1 + 1.1) * 9.0, 0.2, sin(a1 + 1.1) * 9.0), Vector3(0.0, _yaw_radial(a1), 0.0), Vector3(0.95, 0.95, 0.95)))
	bonus_spots.append(d0 + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(d2 + Vector3(0.0, 0.6, 0.0))
	_dress_structure(pieces, rng, hub, a1, 24.0, 5, 0.10)
	return hub + Vector3(0.0, 0.8, 0.0)

func _bay_balcony_chasm(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# GEOMETRIC BALCONY CHASM:
	# Curved cliffside gallery of strut-braced balconies deeply rooted into the real cavern wall,
	# linked along their outer tips by slightly stepped planked catwalks (zero dangling struts, zero Z-fighting!).
	# In donut/ring mode, pairs the outer curved balcony gallery with an opposing INNER center-spike balcony!
	var in_ring := _core_radius(shell, angle, y) > 0.5
	var base_a := angle if in_ring else zone_axis
	var a_start := fposmod(base_a - 0.65 + (0.20 if bay % 2 == 0 else -0.14), TAU)
	var arc_span := rng.randf_range(0.95, 1.25) if in_ring else rng.randf_range(1.15, 1.55)
	var a_end := fposmod(a_start + arc_span, TAU)
	var p_start := _wall_point(shell, a_start, y, 18.0)
	var p_end := _wall_point(shell, a_end, y - 7.2, 18.0)
	var wall_s := _wall_point(shell, a_start, y, -14.0)
	var wall_e := _wall_point(shell, a_end, y - 7.2, -14.0)

	# Anchor both ends into the outer cavern wall with crisp stone balcony decks seated below catwalk planks.
	_box_between(pieces, wall_s + Vector3(0.0, -3.55, 0.0), p_start + Vector3(0.0, -3.55, 0.0), 18.0, 6.4)
	_box_between(pieces, wall_e + Vector3(0.0, -3.55, 0.0), p_end + Vector3(0.0, -3.55, 0.0), 18.0, 6.4)

	# Root every balcony directly INTO the curved outer cavern wall along the arc, stepping gently down,
	# and bridge consecutive balcony tips with raised planked catwalks (+0.22m proud so zero coplanar Z-clash!).
	var tooth_count := rng.randi_range(2, 4)
	var prev_tip := p_start
	var mid_tip := p_start.lerp(p_end, 0.5)
	for i in tooth_count:
		var t := float(i + 1) / float(tooth_count + 1)
		var ai := fposmod(a_start + arc_span * t, TAU)
		var yi := y - 7.2 * t + rng.randf_range(-1.4, 1.4)
		var inward_i := Vector3(-cos(ai), 0.0, -sin(ai))
		var len_sc := rng.randf_range(1.45, 1.85) if i % 2 == 0 else rng.randf_range(1.12, 1.42)
		var wall_anchor := _wall_point(shell, ai, yi, -4.0)
		_balcony_at(pieces, wall_anchor, inward_i, len_sc, 1.25)
		var tip_pt := wall_anchor + inward_i * (10.5 * len_sc)
		_varied_catwalk_span(pieces, rng, prev_tip + Vector3(0.0, 0.22, 0.0), tip_pt + Vector3(0.0, 0.22, 0.0), 1.65, 0.30)
		if i == 1:
			mid_tip = tip_pt
			if bay % 3 == 0:
				_grounded_brazier(pieces, wall_anchor + inward_i * (6.5 * len_sc), atan2(inward_i.x, inward_i.z), "balcony_chasm", 2.2, 20.0)
		prev_tip = tip_pt
	_catwalk_between(pieces, prev_tip + Vector3(0.0, 0.22, 0.0), p_end + Vector3(0.0, 0.22, 0.0), 1.65)

	# Recessed cliffside watchhouse / doorway alcove flanking the starting terrace.
	var well_a := fposmod(a_start - 0.14, TAU)
	var well_pt := _wall_point(shell, well_a, y - 4.0, 4.0)
	var well_yaw := _yaw_radial(well_a)
	if bay % 2 == 0:
		pieces.append(_piece_v(BUILDING_RECT, well_pt + Vector3(0.0, -2.0, 0.0), Vector3(0.0, well_yaw, 0.0), Vector3(3.2, 3.2, 3.2)))
	else:
		pieces.append(_piece_v(DOOR, p_start + Vector3(cos(a_start) * 4.0, 0.0, sin(a_start) * 4.0), Vector3(0.0, _yaw_radial(a_start), 0.0), Vector3(3.2, 3.0, 3.2)))
	var hi_balc_pt := _wall_point(shell, a_start, y + 9.5, -4.0)
	_box_between(pieces, p_start + Vector3(0.0, -2.0, 0.0), _wall_point(shell, a_start, y + 9.5, 4.0), 8.0, 8.0)
	_balcony_at(pieces, hi_balc_pt, Vector3(-cos(a_start), 0.0, -sin(a_start)), 1.45, 1.15)

	# Opposite sheer chasm wall (or INNER center spike cliff in ring mode!): strut-braced lookout balcony & skywalk!
	var opp_deck: Vector3
	if in_ring:
		var inner_a := fposmod(a_start + arc_span * 0.55, TAU)
		var inner_out := Vector3(cos(inner_a), 0.0, sin(inner_a))
		opp_deck = _core_point(shell, inner_a, y - 16.0, 18.0)
		_box_between(pieces, _core_point(shell, inner_a, y - 16.0, -10.0) + Vector3(0.0, -3.45, 0.0), opp_deck + Vector3(0.0, -3.45, 0.0), 14.0, 5.8)
		_balcony_at(pieces, _core_point(shell, inner_a, y - 16.0, -3.0), inner_out, 1.55, 1.2)
		_catwalk_between(pieces, p_end + Vector3(0.0, 0.22, 0.0), opp_deck + Vector3(0.0, 0.22, 0.0), 1.65)
	else:
		var opp_a := fposmod(zone_axis + PI + rng.randf_range(-0.45, 0.45), TAU)
		opp_deck = _wall_point(shell, opp_a, y - 18.0, 22.0)
		var opp_inward := Vector3(-cos(opp_a), 0.0, -sin(opp_a))
		_box_between(pieces, _wall_point(shell, opp_a, y - 18.0, -14.0) + Vector3(0.0, -3.45, 0.0), opp_deck + Vector3(0.0, -3.45, 0.0), 15.0, 6.0)
		_balcony_at(pieces, _wall_point(shell, opp_a, y - 18.0, -3.0), opp_inward, 1.65, 1.25)
		if bay % 2 == 0:
			_varied_catwalk_span(pieces, rng, p_end + Vector3(0.0, 0.22, 0.0), opp_deck + Vector3(0.0, 0.22, 0.0), 1.65, 0.55)

	bonus_spots.append(p_end + Vector3(0.0, 0.5, 0.0))
	bonus_spots.append(opp_deck + Vector3(0.0, 0.5, 0.0))
	bonus_spots.append(mid_tip + Vector3(0.0, 0.5, 0.0))
	return p_start + Vector3(0.0, 0.6, 0.0)

func _bay_bar_spike_abyss(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# IRON LATTICE & SPIKE ABYSS:
	# Open riveted dark-iron lattice trusses, hanging octagonal iron cage rings, and dark structural
	# metal spans crisscrossing the void — replacing monotonous bare TallCube bars!
	var in_ring := _core_radius(shell, angle, y) > 0.5
	var a0 := angle
	var a1 := fposmod(angle + 0.55, TAU) if in_ring else fposmod(angle + PI + rng.randf_range(-0.42, 0.42), TAU)
	var a2 := fposmod(angle - 0.42, TAU) if in_ring else fposmod(angle + PI * 0.52 + rng.randf_range(-0.25, 0.25), TAU)
	var a3 := fposmod(angle + 0.22, TAU) if in_ring else fposmod(a2 + PI + rng.randf_range(-0.35, 0.35), TAU)

	var perch := _wall_point(shell, a0, y, 22.0)
	_box_between(pieces, _wall_point(shell, a0, y, -14.0) + Vector3(0.0, -2.4, 0.0), perch + Vector3(0.0, -2.4, 0.0), 12.0, 4.8)

	# Primary crisscrossing riveted iron lattice trusses: regularly broken in the middle or sheared off on one side
	# so the pit reads as collapsed industrial wreckage rather than a repeating full-beam ladder!
	var bar1_a := _wall_point(shell, a0, y - 2.0, -8.0)
	var bar1_b := _core_point(shell, a1, y - rng.randf_range(10.0, 20.0), -8.0) if in_ring else _wall_point(shell, a1, y - rng.randf_range(12.0, 24.0), -8.0)
	var bar2_a := _wall_point(shell, a2, y - rng.randf_range(10.0, 20.0), -8.0)
	var bar2_b := _core_point(shell, a3, y - rng.randf_range(24.0, 36.0), -8.0) if in_ring else _wall_point(shell, a3, y - rng.randf_range(28.0, 42.0), -8.0)
	var segs1 := _varied_truss_span(pieces, rng, bar1_a, bar1_b, 1.15, 0.48)
	var segs2 := _varied_truss_span(pieces, rng, bar2_a, bar2_b, 1.05, 0.68)

	# Diagonal cross-girder anchored directly ON actual built segments of bar1 & bar2 (never floating in air!).
	if bay % 3 != 2 and not segs1.is_empty() and not segs2.is_empty():
		var s1: Dictionary = segs1[0]
		var s2: Dictionary = segs2[segs2.size() - 1]
		var cross_a: Vector3 = (s1["a"] as Vector3).lerp(s1["b"], rng.randf_range(0.30, 0.68))
		var cross_b: Vector3 = (s2["a"] as Vector3).lerp(s2["b"], rng.randf_range(0.30, 0.68))
		if cross_a.distance_to(cross_b) >= 14.0:
			_varied_truss_span(pieces, rng, cross_a, cross_b, 0.9, 0.62)

	var col_a := fposmod(angle + 0.15, TAU) if in_ring else fposmod(zone_axis + float(bay) * 1.35 + rng.randf_range(-0.3, 0.3), TAU)
	var col_r := (_core_radius(shell, col_a, y - 18.0) + _wall_radius(shell, col_a, y - 18.0)) * 0.5 if in_ring else rng.randf_range(24.0, 46.0)
	var col_sc := _shell_center(shell, y - 18.0)
	var col_pos := Vector3(col_sc.x + cos(col_a) * col_r, y - rng.randf_range(14.0, 24.0), col_sc.y + sin(col_a) * col_r)
	if bay % 2 == 0:
		_truss_between(pieces, _wall_point(shell, col_a, y - 12.0, -10.0), col_pos + Vector3(0.0, 6.0, 0.0), 0.95)
		var brace_anchor: Vector3 = _core_point(shell, col_a, y - 14.0, -8.0) if in_ring else _wall_point(shell, fposmod(col_a + rng.randf_range(1.15, 1.85), TAU), y - 14.0, -10.0)
		_varied_truss_span(pieces, rng, brace_anchor, col_pos + Vector3(0.0, 6.0, 0.0), 0.9, 0.50)
		var cage := _piece_v(PROC_CAGE, col_pos, Vector3(0.0, _yaw_radial(a0), 0.0), Vector3(1.25, rng.randf_range(1.6, 2.4), 1.25))
		if bay % 4 == 0:
			_with_light(cage, _biome_light_color("bar_spike_abyss"), 2.5, 22.0)
		pieces.append(cage)
	else:
		# Alternate bays feature a broken wall-cantilevered spire bastion instead of another hanging cage!
		_box_between(pieces, _wall_point(shell, col_a, col_pos.y - 2.0, -12.0), col_pos, 10.5, 4.6)
		pieces.append(_piece_v(PROC_BASALT, col_pos + Vector3(0.0, -2.0, 0.0), Vector3(rng.randf_range(-0.22, 0.22), _yaw_radial(col_a), rng.randf_range(-0.18, 0.18)), Vector3(1.35, 1.85, 1.35)))

	# Sharp geometric spikes & cantilevered iron girder spurs mounted strictly onto existing truss segments!
	var all_segs: Array = []
	all_segs.append_array(segs1)
	all_segs.append_array(segs2)
	for i in 4:
		if all_segs.is_empty():
			break
		var seg: Dictionary = all_segs[i % all_segs.size()]
		var t := rng.randf_range(0.28, 0.82)
		var sp_pt: Vector3 = (seg["a"] as Vector3).lerp(seg["b"], t)
		var sp_a := a0 + float(i) * 1.57
		var sp_yaw := _yaw_radial(sp_a)
		if i % 2 == 0:
			pieces.append(_piece_v(SPIRES[i % 2], sp_pt + Vector3(0.0, -1.5, 0.0), Vector3(rng.randf_range(-0.55, 0.55), sp_yaw, rng.randf_range(-0.35, 0.35)), Vector3(1.5, 2.2, 1.5)))
		else:
			pieces.append(_piece_v(STRUCT_01_MA, sp_pt + Vector3(0.0, -0.5, 0.0), Vector3(0.0, sp_yaw, 0.0), Vector3(1.1, 1.1, 1.1)))

	var opp_perch := _wall_point(shell, a1, y - 16.0, 20.0)
	_box_between(pieces, _wall_point(shell, a1, y - 16.0, -14.0) + Vector3(0.0, -2.4, 0.0), opp_perch + Vector3(0.0, -2.4, 0.0), 11.0, 4.6)
	bonus_spots.append(opp_perch + Vector3(0.0, 0.5, 0.0))
	if not segs1.is_empty():
		var bseg: Dictionary = segs1[0]
		bonus_spots.append((bseg["a"] as Vector3).lerp(bseg["b"], 0.45) + Vector3(0.0, 2.0, 0.0))
	return perch + Vector3(0.0, 0.6, 0.0)

func _bay_ash_dunes(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# SAND BIOME 1: ASH DUNES — cascading wide sand shelves seated on carved sandstone ziggurat plinths,
	# desert expedition tents, weathered decorative kilns, and tilted wind-scoured obelisks!
	# In donut/ring mode, opposing dune terraces also step down the INNER center monolith cliff!
	var in_ring := _core_radius(shell, angle, y) > 0.5
	var base_a := angle if in_ring else zone_axis
	var a_hi := fposmod(base_a - 0.50 + rng.randf_range(-0.10, 0.10), TAU)
	var a_mid := fposmod(base_a + rng.randf_range(-0.12, 0.12), TAU)
	var a_lo := fposmod(base_a + 0.54 + rng.randf_range(-0.10, 0.10), TAU)

	var p_hi := _wall_point(shell, a_hi, y + 6.0, 34.0)
	var p_mid := _wall_point(shell, a_mid, y - 6.0, 56.0)
	var p_lo := _wall_point(shell, a_lo, y - 20.0, 36.0)

	_box_between(pieces, _wall_point(shell, a_hi, y + 6.0, -14.0) + Vector3(0.0, -3.5, 0.0), p_hi + Vector3(0.0, -3.5, 0.0), 22.0, 6.2)
	_sand_terrace(pieces, rng, p_hi, _yaw_radial(a_hi), 2.5, 2.3, true, true)

	_box_between(pieces, _wall_point(shell, a_mid, y - 6.0, -14.0) + Vector3(0.0, -3.5, 0.0), p_mid + Vector3(0.0, -3.5, 0.0), 24.0, 6.5)
	_sand_terrace(pieces, rng, p_mid, _yaw_radial(a_mid), 2.9, 2.7, true, true)
	# Desert nomad tent or tilted buried sandstone obelisk on the main dune shelf!
	if bay % 2 == 0:
		pieces.append(_piece_v(TENT, p_mid + Vector3(cos(a_mid + 1.2) * 8.5, 0.1, sin(a_mid + 1.2) * 8.5), Vector3(0.0, _yaw_radial(a_mid + 0.4), 0.0), Vector3(1.6, 1.5, 1.6)))
		if bay % 4 == 0:
			_grounded_brazier(pieces, p_hi + Vector3(0.0, 0.2, 0.0), _yaw_radial(a_hi), "ash_dunes", 2.1, 18.0)
	else:
		pieces.append(_piece_v(PROC_OBELISK, p_mid + Vector3(cos(a_mid - 1.3) * 11.5, 1.0, sin(a_mid - 1.3) * 11.5), Vector3(0.24, _yaw_radial(a_mid), -0.15), Vector3(1.05, 1.15, 1.05)))

	_box_between(pieces, _wall_point(shell, a_lo, y - 20.0, -14.0) + Vector3(0.0, -3.5, 0.0), p_lo + Vector3(0.0, -3.5, 0.0), 21.0, 6.0)
	_sand_terrace(pieces, rng, p_lo, _yaw_radial(a_lo), 2.4, 2.3, true, false)

	_viaduct_span(pieces, rng, p_hi + Vector3(0.0, -0.5, 0.0), p_mid + Vector3(0.0, -0.5, 0.0), 13.5, 5.2, false, 0.04)
	_pipe_between(pieces, p_mid + Vector3(0.0, -1.5, 0.0), p_lo + Vector3(0.0, -0.5, 0.0), 3.6)

	var opp_pt: Vector3
	if in_ring:
		var inner_a := fposmod(a_mid + 0.25, TAU)
		opp_pt = _core_point(shell, inner_a, y - 14.0, 22.0)
		_box_between(pieces, _core_point(shell, inner_a, y - 14.0, -10.0) + Vector3(0.0, -3.2, 0.0), opp_pt + Vector3(0.0, -3.2, 0.0), 17.0, 5.4)
		_sand_terrace(pieces, rng, opp_pt, _yaw_radial(inner_a + PI), 2.2, 2.1, true, true)
		_viaduct_span(pieces, rng, p_mid + Vector3(0.0, -0.8, 0.0), opp_pt + Vector3(0.0, -0.8, 0.0), 13.0, 5.0, false, 0.04)
	else:
		var opp_a := fposmod(zone_axis + PI + rng.randf_range(-0.35, 0.35), TAU)
		opp_pt = _wall_point(shell, opp_a, y - 16.0, 28.0)
		_box_between(pieces, _wall_point(shell, opp_a, y - 16.0, -14.0) + Vector3(0.0, -3.2, 0.0), opp_pt + Vector3(0.0, -3.2, 0.0), 18.0, 5.5)
		_sand_terrace(pieces, rng, opp_pt, _yaw_radial(opp_a), 2.2, 2.1, true, true)

	bonus_spots.append(p_hi + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(p_lo + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(opp_pt + Vector3(0.0, 0.6, 0.0))
	return p_mid + Vector3(0.0, 0.6, 0.0)

func _bay_buried_sand_shrine(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# SAND BIOME 2: BURIED SAND SHRINE — monumental 3-tier carved sandstone ziggurat sand basins ringed by
	# petrified idol circles, buried obelisks, and warm ochre-gold shrine braziers!
	var sc := _shell_center(shell, y)
	var center := Vector3(sc.x + cos(angle) * 20.0, y, sc.y + sin(angle) * 20.0)
	pieces.append(_piece_v(PROC_ZIGGURAT, center + Vector3(0.0, -1.2, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.35, 1.55, 2.35)))
	if bay % 3 == 0:
		_grounded_brazier(pieces, center + Vector3(cos(angle + 0.4) * 11.0, 0.35, sin(angle + 0.4) * 11.0), _yaw_radial(angle), "buried_sand_shrine", 2.3, 22.0)
	_monumental_plaza(pieces, rng, center + Vector3(0.0, -11.5, 0.0), _yaw_radial(angle), 3.2, 1, true)
	# Layered sand floor embedded squarely atop the central ziggurat sanctuary!
	_sand_terrace(pieces, rng, center + Vector3(0.0, 0.35, 0.0), _yaw_radial(angle), 3.0, 3.0, false, false)

	var idol_count := 5 if bay % 2 == 0 else 4
	for i in idol_count:
		var ia := angle + float(i) * (TAU / float(idol_count))
		var ip := center + Vector3(cos(ia) * 9.5, 0.25, sin(ia) * 9.5)
		pieces.append(_piece_v(CORPSES_STANDING[i % CORPSES_STANDING.size()], ip, Vector3(0.0, _yaw_radial(ia + PI), 0.0), Vector3(1.18, 1.18, 1.18)))
		if i % 2 == 0:
			var sp := center + Vector3(cos(ia + 0.32) * 11.2, 0.25, sin(ia + 0.32) * 11.2)
			pieces.append(_piece_v(SHRUB_MESH, sp, Vector3(0.0, ia, 0.0), Vector3(1.25, 1.15, 1.25)))
	pieces.append(_piece_v(CORPSES_FALLEN[bay % CORPSES_FALLEN.size()], center + Vector3(0.0, 0.28, 0.0), Vector3(0.0, angle + 0.6, 0.0), Vector3(1.15, 1.15, 1.15)))

	# Three radial carved sandstone causeways with buried obelisks + perimeter shrine arcade catwalks!
	var shrine_decks: Array[Vector3] = []
	for i in 3:
		var ca := fposmod(angle + float(i) * (TAU / 3.0), TAU)
		var wall_deck := _wall_abutment(pieces, shell, rng, ca, y + (4.0 if i == 0 else -6.0), 28.0, 1.1, false, true)
		shrine_decks.append(wall_deck)
		_viaduct_span(pieces, rng, wall_deck, center + Vector3(cos(ca) * 14.0, 0.0, sin(ca) * 14.0), 15.0, 5.8, i == 0, 0.0)
		_sand_terrace(pieces, rng, wall_deck + Vector3(0.0, 0.25, 0.0), _yaw_radial(ca), 2.1, 2.0, true, i == 1)
		if i == 2:
			pieces.append(_piece_v(PROC_OBELISK, center + Vector3(cos(ca) * 20.0, 1.5, sin(ca) * 20.0), Vector3(0.14, _yaw_radial(ca), 0.0), Vector3(1.15, 1.3, 1.15)))
		bonus_spots.append(wall_deck + Vector3(0.0, 0.8, 0.0))
	# Connect two adjacent perimeter shrine terraces inside the tightened sandstone well!
	_catwalk_between(pieces, shrine_decks[0], shrine_decks[1], 1.55)
	if bay % 2 == 0:
		_catwalk_between(pieces, shrine_decks[1], shrine_decks[2], 1.45)

	return center + Vector3(0.0, 0.9, 0.0)

func _bay_twin_rim_canyon(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# DECENTRAL RING BIOME 1: TWIN-RIM CANYON
	# Dual-wall cliff climbing inside a 360-degree donut chasm: players ping-pong between ledges jutting
	# outward from the central rock spike and opposing cliff shelves jutting inward from the outer cavern wall!
	var inner_first := (bay % 2 == 0)
	var a_a := angle
	var a_b := fposmod(angle + (0.42 if bay % 2 == 0 else -0.42), TAU)
	var inner_deck := _core_abutment(pieces, shell, rng, a_a if inner_first else a_b, y if inner_first else y - 12.0, rng.randf_range(22.0, 32.0), 1.05, false)
	var outer_deck := _wall_abutment(pieces, shell, rng, a_b if inner_first else a_a, y - 12.0 if inner_first else y, rng.randf_range(26.0, 38.0), 1.1, false, false)

	# Alternate full ring-spanning stone viaducts, broken mid-chasm bridges, and slender catwalks!
	if bay % 2 == 0:
		_varied_viaduct_span(pieces, rng, inner_deck + Vector3(0.0, -1.6, 0.0), outer_deck + Vector3(0.0, -1.6, 0.0), 13.0, 5.4, false, 0.06, 0.46)
	else:
		_varied_catwalk_span(pieces, rng, inner_deck + Vector3(0.0, 0.2, 0.0), outer_deck + Vector3(0.0, 0.2, 0.0), 1.55, 0.50)

	# Asymmetric staggered inner & outer narrow climbing ledges around the ring (skip one side on alternating bays!).
	for side_i in [-1.0, 1.0]:
		if bay % 3 == 1 and side_i < 0.0:
			continue
		var la := fposmod(angle + float(side_i) * rng.randf_range(0.55, 0.92), TAU)
		var ly := y - rng.randf_range(14.0, 23.0) - (5.0 if side_i > 0.0 else 0.0)
		var o_wall := _wall_point(shell, la, ly - 1.8, -12.0)
		var o_tip := _wall_point(shell, la, ly - 1.8, rng.randf_range(13.0, 21.0))
		_box_between(pieces, o_wall, o_tip, rng.randf_range(6.2, 8.2), 3.6, 0.04, 2.5)
		if _core_radius(shell, la, ly - 6.0) >= 14.0 and (bay + int(side_i > 0.0)) % 2 == 0:
			var c_wall := _core_point(shell, la, ly - 7.8, -10.0)
			var c_tip := _core_point(shell, la, ly - 7.8, rng.randf_range(12.0, 18.0))
			_box_between(pieces, c_wall, c_tip, 6.4, 3.4, 0.04, 2.5)

	var primary := inner_deck if inner_first else outer_deck
	var secondary := outer_deck if inner_first else inner_deck
	if bay % 3 == 0:
		_grounded_brazier(pieces, primary + Vector3(0.0, 0.3, 0.0), _yaw_radial(angle), "twin_rim_canyon", 2.3, 22.0)
	bonus_spots.append(secondary + Vector3(0.0, 0.7, 0.0))
	_dress_structure(pieces, rng, primary, angle, 22.0, 3, 0.08)
	return primary + Vector3(0.0, 0.8, 0.0)

func _bay_spindle_catwalks(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# DECENTRAL RING BIOME 2: SPINDLE CATWALKS
	# Curved timber balconies rooted directly into the inner center spike facing cantilevered iron trusses
	# & express fluted chutes hugging the outer cavern wall!
	var arc_start := fposmod(angle - 0.55, TAU)
	var arc_span := 1.15
	var has_core := _core_radius(shell, angle, y) >= 16.0

	var first_inner := Vector3.ZERO
	var last_inner := Vector3.ZERO
	if has_core:
		var prev_tip := Vector3.ZERO
		var balc_count := 2 if bay % 3 == 1 else 3
		for i in balc_count:
			var t := float(i) / float(maxi(1, balc_count - 1))
			var ai := fposmod(arc_start + arc_span * t + rng.randf_range(-0.08, 0.08), TAU)
			var yi := y - rng.randf_range(7.0, 13.0) * t
			var outward_i := Vector3(cos(ai), 0.0, sin(ai))
			var anchor := _core_point(shell, ai, yi, -4.0)
			var len_sc := rng.randf_range(1.42, 1.75) if i == 1 else rng.randf_range(1.15, 1.42)
			_balcony_at(pieces, anchor, outward_i, len_sc, 1.2)
			var tip := anchor + outward_i * (10.5 * len_sc)
			if i == 0:
				first_inner = tip
			else:
				_varied_catwalk_span(pieces, rng, prev_tip + Vector3(0.0, 0.22, 0.0), tip + Vector3(0.0, 0.22, 0.0), 1.5, 0.35)
			prev_tip = tip
			last_inner = tip
	else:
		first_inner = _wall_abutment(pieces, shell, rng, arc_start, y, 28.0, 1.0, false, true)
		last_inner = first_inner

	# Opposite outer-wall industrial truss perch & plunging fluted chute across the ring chasm!
	var outer_a := fposmod(angle + rng.randf_range(0.20, 0.52), TAU)
	var outer_perch := _wall_point(shell, outer_a, y - rng.randf_range(11.0, 18.0), rng.randf_range(22.0, 32.0))
	_box_between(pieces, _wall_point(shell, outer_a, outer_perch.y - 2.6, -12.0), outer_perch + Vector3(0.0, -2.6, 0.0), 14.0, 5.2)
	_varied_truss_span(pieces, rng, last_inner + Vector3(0.0, -1.2, 0.0), outer_perch + Vector3(0.0, -1.2, 0.0), 1.15, 0.54)
	var chute_end_a := fposmod(outer_a + 0.58, TAU)
	var chute_end := _wall_point(shell, chute_end_a, y - 34.0, 22.0)
	_box_between(pieces, _wall_point(shell, chute_end_a, y - 36.6, -12.0), chute_end + Vector3(0.0, -2.6, 0.0), 12.0, 4.8)
	_fluted_chute_between(pieces, outer_perch + Vector3(0.0, -0.6, 0.0), chute_end + Vector3(0.0, -0.4, 0.0), 1.35)

	if bay % 3 == 0:
		_grounded_brazier(pieces, outer_perch + Vector3(0.0, 0.25, 0.0), _yaw_radial(outer_a), "spindle_catwalks", 2.3, 22.0)
	bonus_spots.append(outer_perch + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(chute_end + Vector3(0.0, 0.6, 0.0))
	return first_inner + Vector3(0.0, 0.7, 0.0)

func _bay_obelisk_cloister_ring(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# DECENTRAL RING BIOME 3: HALO CLOISTER
	# Monumental gothic colonnade ledges wrapping BOTH the inner core monolith and the outer cavern wall,
	# locked together by diagonal flying buttresses, ribbed vault arches, and stepped inner shrine alcoves!
	var inner_a := angle
	var outer_a := fposmod(angle + 0.28, TAU)
	var next_inner_a := fposmod(angle + 0.62, TAU)

	var inner_hi := _core_abutment(pieces, shell, rng, inner_a, y, 26.0, 1.15, true)
	var outer_mid := _wall_abutment(pieces, shell, rng, outer_a, y - 10.0, 32.0, 1.2, false, true)
	var inner_lo := _core_abutment(pieces, shell, rng, next_inner_a, y - 20.0, 24.0, 1.05, true)

	# Ribbed gothic bridge spanning inner cliff -> outer cliff, alternating with broken/collapsed cloister arches!
	_varied_viaduct_span(pieces, rng, inner_hi + Vector3(0.0, -1.4, 0.0), outer_mid + Vector3(0.0, -1.4, 0.0), 15.0, 5.8, true, 0.0, 0.34)
	if bay % 2 == 0:
		_vault_arch(pieces, inner_hi.lerp(outer_mid, 0.5) + Vector3(0.0, -0.5, 0.0), _yaw_radial(inner_a), 16.0, 1.1)
	_varied_viaduct_span(pieces, rng, outer_mid + Vector3(0.0, -1.4, 0.0), inner_lo + Vector3(0.0, -1.4, 0.0), 13.5, 5.4, false, 0.0, 0.58)
	if bay % 2 == 0:
		pieces.append(_piece_v(PROC_OBELISK, outer_mid + Vector3(0.0, 2.0, 0.0), Vector3(0.0, _yaw_radial(outer_a), 0.0), Vector3(1.25, 1.45, 1.25)))
	else:
		pieces.append(_piece_v(PROC_ZIGGURAT, inner_hi + Vector3(0.0, -1.2, 0.0), Vector3(0.0, _yaw_radial(inner_a + PI), 0.0), Vector3(1.35, 1.1, 1.35)))
	if bay % 3 == 0:
		_grounded_brazier(pieces, inner_hi + Vector3(0.0, 0.3, 0.0), _yaw_radial(inner_a + PI), "obelisk_cloister_ring", 2.4, 22.0)

	bonus_spots.append(outer_mid + Vector3(0.0, 0.7, 0.0))
	bonus_spots.append(inner_lo + Vector3(0.0, 0.7, 0.0))
	_dress_structure(pieces, rng, outer_mid, outer_a, 24.0, 4, 0.02)
	return inner_hi + Vector3(0.0, 0.8, 0.0)

func _bay_glacier_slide(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# SLANTED BIOME 1: ASHSLIDE SWITCHBACK
	# Rotates between 3 distinct bay archetypes (terraced roof gallery, open express slide pocket,
	# and broken cross-tunnel iron truss) with jittered elevations & angles so it never reads like a ladder!
	var dr := _shell_drift_at(shell, y)
	var roof_a := atan2(dr.y, dr.x) if dr.length() > 0.10 else zone_axis
	var floor_a := fposmod(roof_a + PI, TAU)
	var wr_roof := _wall_radius(shell, roof_a, y)
	var wr_floor := _wall_radius(shell, floor_a, y)
	var variant := (bay + rng.randi_range(0, 1)) % 3
	var flank_sign := 1.0 if (bay % 2 == 0) else -1.0

	# 1) OVERHANGING ROOF ROUTE: varied count (1..3 ledges) and varied lateral spread.
	var roof_hi_a := fposmod(roof_a + rng.randf_range(-0.24, 0.24), TAU)
	var roof_hi_reach := clampf(wr_roof * rng.randf_range(0.24, 0.36), 22.0, 44.0)
	var roof_hi := _wall_point(shell, roof_hi_a, y + rng.randf_range(-3.0, 3.0), roof_hi_reach)
	_box_between(pieces, _wall_point(shell, roof_hi_a, roof_hi.y - 3.0, -16.0), roof_hi + Vector3(0.0, -3.0, 0.0), rng.randf_range(15.0, 20.0), 5.6)
	if variant != 1:
		_monumental_plaza(pieces, rng, roof_hi + Vector3(0.0, 0.25, 0.0), _yaw_radial(roof_hi_a), clampf(wr_roof / 68.0, 1.45, 2.2), variant, true)

	var roof_mid := roof_hi
	if variant != 1:
		var roof_mid_a := fposmod(roof_a + flank_sign * rng.randf_range(0.28, 0.56), TAU)
		var roof_mid_y := y - rng.randf_range(13.0, 21.0)
		var roof_mid_reach := clampf(_wall_radius(shell, roof_mid_a, roof_mid_y) * rng.randf_range(0.24, 0.34), 20.0, 40.0)
		_balcony_at(pieces, _wall_point(shell, roof_mid_a, roof_mid_y, -6.0), Vector3(-cos(roof_mid_a), 0.0, -sin(roof_mid_a)), clampf(roof_mid_reach / 11.0, 1.45, 2.4), 1.35)
		roof_mid = _wall_point(shell, roof_mid_a, roof_mid_y, roof_mid_reach)
		_varied_catwalk_span(pieces, rng, roof_hi + Vector3(0.0, 0.15, 0.0), roof_mid + Vector3(0.0, 0.15, 0.0), 1.5, 0.42)
	if variant == 0:
		var roof_lo_a := fposmod(roof_a - flank_sign * rng.randf_range(0.24, 0.52), TAU)
		var roof_lo_y := y - rng.randf_range(28.0, 36.0)
		var roof_lo := _wall_point(shell, roof_lo_a, roof_lo_y, clampf(wr_roof * rng.randf_range(0.20, 0.30), 18.0, 34.0))
		_box_between(pieces, _wall_point(shell, roof_lo_a, roof_lo_y - 2.5, -16.0), roof_lo + Vector3(0.0, -2.5, 0.0), 15.0, 4.8)

	# 2) SLIDING FLOOR ROUTE: staggered braking shelves + fluted chute (or open rock slide pocket on variant 2!).
	var fl_hi_a := fposmod(floor_a + rng.randf_range(-0.28, 0.28), TAU)
	var fl_hi_reach := clampf(wr_floor * rng.randf_range(0.19, 0.30), 17.0, 34.0)
	var fl_hi := _wall_point(shell, fl_hi_a, y - rng.randf_range(4.0, 11.0), fl_hi_reach)
	_box_between(pieces, _wall_point(shell, fl_hi_a, fl_hi.y - 2.6, -16.0), fl_hi + Vector3(0.0, -2.6, 0.0), 16.5, 5.0)
	var fl_lo_a := fposmod(floor_a + flank_sign * rng.randf_range(0.22, 0.48), TAU)
	var fl_lo := _wall_point(shell, fl_lo_a, y - rng.randf_range(24.0, 34.0), clampf(wr_floor * rng.randf_range(0.18, 0.28), 16.0, 32.0))
	if variant != 2:
		_box_between(pieces, _wall_point(shell, fl_lo_a, fl_lo.y - 2.6, -16.0), fl_lo + Vector3(0.0, -2.6, 0.0), 15.0, 4.8)
		_fluted_chute_between(pieces, fl_hi + Vector3(0.0, -0.5, 0.0), fl_lo + Vector3(0.0, -0.5, 0.0), 1.45)
	else:
		# Broken cross-tunnel iron truss (anchored to wall-rooted fl_lo pier so no beam or basalt floats!).
		_box_between(pieces, _wall_point(shell, fl_lo_a, fl_lo.y - 2.6, -16.0), fl_lo + Vector3(0.0, -2.6, 0.0), 14.0, 4.6)
		_varied_truss_span(pieces, rng, roof_mid + Vector3(0.0, -1.4, 0.0), fl_lo + Vector3(0.0, -1.4, 0.0), 1.15, 0.65)
		pieces.append(_piece_v(PROC_BASALT, fl_lo + Vector3(0.0, -2.0, 0.0), Vector3(0.18, _yaw_radial(fl_lo_a), 0.0), Vector3(1.5, 1.9, 1.5)))

	if variant == 0 and bay % 2 == 0:
		_varied_truss_span(pieces, rng, roof_mid + Vector3(0.0, -1.2, 0.0), fl_lo + Vector3(0.0, -1.2, 0.0), 1.1, 0.58)
	if bay % 3 == 0:
		_grounded_brazier(pieces, roof_hi + Vector3(0.0, 0.35, 0.0), _yaw_radial(roof_hi_a), "glacier_slide", 2.3, 22.0)

	var primary := roof_hi if bay % 2 == 0 else fl_hi
	bonus_spots.append(fl_hi + Vector3(0.0, 0.6, 0.0) if bay % 2 == 0 else roof_hi + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(fl_lo + Vector3(0.0, 0.6, 0.0))
	_dress_structure(pieces, rng, primary, roof_a, 20.0, 3, 0.04)
	return primary + Vector3(0.0, 0.8, 0.0)

func _bay_corkscrew_descent(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# SLANTED BIOME 2: CORKSCREW SPIRAL (Circular Staircase Helical Motion!)
	# Varies sub-step count (2 vs 3), balcony vs basalt spur geometry, and broken/omitted radial crossover trusses.
	var roof_pts: Array[Vector3] = []
	var floor_pts: Array[Vector3] = []
	var steps := 2 if (bay % 3 == 1) else 3
	var step_dy := 21.0 if steps == 2 else 14.5
	for step_i in steps:
		var sy := y - float(step_i) * step_dy + rng.randf_range(-2.2, 2.2)
		var dr := _shell_drift_at(shell, sy)
		var ra := atan2(dr.y, dr.x) if dr.length() > 0.10 else fposmod(zone_axis + float(step_i) * 0.45, TAU)
		ra = fposmod(ra + rng.randf_range(-0.18, 0.18), TAU)
		var fa := fposmod(ra + PI + rng.randf_range(-0.20, 0.20), TAU)
		var wr_r := _wall_radius(shell, ra, sy)
		var wr_f := _wall_radius(shell, fa, sy)

		var r_reach := clampf(wr_r * rng.randf_range(0.21, 0.34), 19.0, 40.0)
		var r_pt := _wall_point(shell, ra, sy, r_reach)
		if (step_i + bay) % 3 == 1:
			_balcony_at(pieces, _wall_point(shell, ra, sy, -6.0), Vector3(-cos(ra), 0.0, -sin(ra)), clampf(r_reach / 11.0, 1.4, 2.3), 1.35)
		else:
			_box_between(pieces, _wall_point(shell, ra, sy - 2.6, -15.0), r_pt + Vector3(0.0, -2.6, 0.0), rng.randf_range(13.5, 18.0), 5.0)
		roof_pts.append(r_pt)

		var f_reach := clampf(wr_f * rng.randf_range(0.18, 0.27), 16.0, 32.0)
		var f_pt := _wall_point(shell, fa, sy - rng.randf_range(3.5, 7.5), f_reach)
		_box_between(pieces, _wall_point(shell, fa, f_pt.y - 2.4, -15.0), f_pt + Vector3(0.0, -2.4, 0.0), rng.randf_range(13.0, 16.5), 4.6)
		floor_pts.append(f_pt)

	for si in range(steps - 1):
		_varied_catwalk_span(pieces, rng, roof_pts[si] + Vector3(0.0, 0.2, 0.0), roof_pts[si + 1] + Vector3(0.0, 0.2, 0.0), 1.55, 0.38)
		if si == 0 or bay % 2 == 0:
			_fluted_chute_between(pieces, floor_pts[si] + Vector3(0.0, -0.4, 0.0), floor_pts[si + 1] + Vector3(0.0, -0.4, 0.0), 1.4)

	# Radial crossover truss: broken mid-span or omitted on ~1/3 of bays so the helix never feels repetitive!
	if bay % 3 != 2:
		var ci := mini(1, steps - 1)
		_varied_truss_span(pieces, rng, roof_pts[ci] + Vector3(0.0, -1.2, 0.0), floor_pts[ci] + Vector3(0.0, -1.2, 0.0), 1.05, 0.60)
	var dr0 := _shell_drift_at(shell, y)
	var ra0 := atan2(dr0.y, dr0.x) if dr0.length() > 0.10 else zone_axis
	if bay % 2 == 0:
		_monumental_plaza(pieces, rng, roof_pts[0] + Vector3(0.0, 0.2, 0.0), _yaw_radial(ra0), 1.7, 1, true)
	else:
		pieces.append(_piece_v(PROC_OBELISK, roof_pts[0] + Vector3(0.0, 1.5, 0.0), Vector3(0.14, _yaw_radial(ra0), 0.0), Vector3(1.1, 1.35, 1.1)))
	if bay % 3 == 0:
		_grounded_brazier(pieces, roof_pts[0] + Vector3(0.0, 0.35, 0.0), _yaw_radial(ra0), "corkscrew_descent", 2.3, 22.0)

	bonus_spots.append(floor_pts[0] + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(roof_pts[steps - 1] + Vector3(0.0, 0.6, 0.0))
	_dress_structure(pieces, rng, roof_pts[0], ra0, 18.0, 3, 0.05)
	return (roof_pts[0] if bay % 2 == 0 else floor_pts[0]) + Vector3(0.0, 0.8, 0.0)

func _bay_overhang_traverse(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# SLANTED BIOME 3: OVERHANG TRAVERSE
	# Cycles across 4 distinct structural archetypes (broken iron gallery, wide roof bastion + express chute,
	# split-snap cross-chasm girder, and sparse open-slide pocket) so overhanging ledges & cages never stack like a ladder!
	var dr := _shell_drift_at(shell, y)
	var roof_a := atan2(dr.y, dr.x) if dr.length() > 0.10 else zone_axis
	var floor_a := fposmod(roof_a + PI, TAU)
	var wr_roof := _wall_radius(shell, roof_a, y)
	var wr_floor := _wall_radius(shell, floor_a, y)
	var archetype := (bay + rng.randi_range(0, 1)) % 4
	var side_s := 1.0 if (bay % 2 == 0) else -1.0

	var r0_a := fposmod(roof_a + rng.randf_range(-0.30, 0.30), TAU)
	var r0_reach := clampf(wr_roof * rng.randf_range(0.24, 0.40), 22.0, 46.0)
	var r0 := _wall_point(shell, r0_a, y + rng.randf_range(-3.0, 3.0), r0_reach)
	_box_between(pieces, _wall_point(shell, r0_a, r0.y - 2.8, -16.0), r0 + Vector3(0.0, -2.8, 0.0), rng.randf_range(15.0, 21.0), 5.4)

	var fl_a := fposmod(floor_a + rng.randf_range(-0.38, 0.38), TAU)
	var fl_pt := _wall_point(shell, fl_a, y - rng.randf_range(8.0, 16.0), clampf(wr_floor * rng.randf_range(0.18, 0.30), 17.0, 34.0))
	_box_between(pieces, _wall_point(shell, fl_a, fl_pt.y - 2.5, -16.0), fl_pt + Vector3(0.0, -2.5, 0.0), rng.randf_range(14.0, 19.0), 5.0)
	var secondary_spot := fl_pt

	match archetype:
		0:
			# Archetype 0: Asymmetric broken roof gallery + occasional suspended iron cage beacon (~1/3 of bays).
			var r1_a := fposmod(roof_a - side_s * rng.randf_range(0.32, 0.60), TAU)
			var r1_y := y - rng.randf_range(20.0, 30.0)
			var r1 := _wall_point(shell, r1_a, r1_y, clampf(wr_roof * rng.randf_range(0.22, 0.34), 20.0, 38.0))
			_box_between(pieces, _wall_point(shell, r1_a, r1_y - 2.6, -16.0), r1 + Vector3(0.0, -2.6, 0.0), 15.0, 5.0)
			_varied_truss_span(pieces, rng, r0 + Vector3(0.0, -1.5, 0.0), r1 + Vector3(0.0, -1.5, 0.0), 1.05, 0.55)
			var cage_pos := r0.lerp(r1, rng.randf_range(0.38, 0.64)) + Vector3(-cos(roof_a) * rng.randf_range(10.0, 18.0), rng.randf_range(-2.0, 4.0), -sin(roof_a) * rng.randf_range(10.0, 18.0))
			_truss_between(pieces, r0 + Vector3(0.0, -2.0, 0.0), cage_pos + Vector3(0.0, 4.0, 0.0), 0.9)
			var cage := _piece_v(PROC_CAGE, cage_pos, Vector3(0.0, _yaw_radial(roof_a), 0.0), Vector3(1.15, 1.35, 1.15))
			if bay % 3 == 1:
				_with_light(cage, _biome_light_color("overhang_traverse"), 2.4, 22.0)
			pieces.append(cage)
			secondary_spot = r1
		1:
			# Archetype 1: Broad overhanging roof bastion & flank timber balcony + opposing steep floor chute!
			_monumental_plaza(pieces, rng, r0 + Vector3(0.0, 0.25, 0.0), _yaw_radial(r0_a), 1.85, 1, true)
			var balc_a := fposmod(roof_a + side_s * rng.randf_range(0.34, 0.62), TAU)
			var balc_y := y - rng.randf_range(12.0, 22.0)
			_balcony_at(pieces, _wall_point(shell, balc_a, balc_y, -6.0), Vector3(-cos(balc_a), 0.0, -sin(balc_a)), clampf(r0_reach / 12.0, 1.45, 2.3), 1.35)
			var fl_lo_a := fposmod(fl_a + side_s * rng.randf_range(0.18, 0.42), TAU)
			var fl_lo := _wall_point(shell, fl_lo_a, y - rng.randf_range(30.0, 39.0), clampf(wr_floor * 0.22, 16.0, 30.0))
			_box_between(pieces, _wall_point(shell, fl_lo_a, fl_lo.y - 2.4, -16.0), fl_lo + Vector3(0.0, -2.4, 0.0), 15.0, 4.8)
			if bay % 2 == 0:
				_fluted_chute_between(pieces, fl_pt + Vector3(0.0, -0.6, 0.0), fl_lo + Vector3(0.0, -0.6, 0.0), 1.35)
			else:
				_pipe_between(pieces, fl_pt + Vector3(0.0, -1.0, 0.0), fl_lo + Vector3(0.0, -1.0, 0.0), 3.4)
			secondary_spot = fl_lo
		2:
			# Archetype 2: Dramatic broken-in-the-middle (or one-sided sheared) cross-chasm girder between roof & floor!
			var fl_far := _wall_point(shell, fl_a, y - rng.randf_range(18.0, 28.0), clampf(wr_floor * 0.24, 18.0, 32.0))
			_box_between(pieces, _wall_point(shell, fl_a, fl_far.y - 2.4, -16.0), fl_far + Vector3(0.0, -2.4, 0.0), 15.0, 4.8)
			_varied_truss_span(pieces, rng, r0 + Vector3(0.0, -1.6, 0.0), fl_far + Vector3(0.0, -1.6, 0.0), 1.2, 0.72)
			pieces.append(_piece_v(PROC_BASALT, fl_far + Vector3(0.0, -2.5, 0.0), Vector3(0.22, _yaw_radial(fl_a), 0.0), Vector3(1.5, 2.0, 1.5)))
			secondary_spot = fl_far
		_:
			# Archetype 3: Open high-speed glide pocket — sparser roof grab spur + long clean sliding floor wall!
			var spur_a := fposmod(roof_a + side_s * rng.randf_range(0.45, 0.75), TAU)
			var spur_y := y - rng.randf_range(22.0, 32.0)
			var spur_pt := _wall_point(shell, spur_a, spur_y, clampf(wr_roof * 0.26, 20.0, 34.0))
			_box_between(pieces, _wall_point(shell, spur_a, spur_y - 2.5, -16.0), spur_pt + Vector3(0.0, -2.5, 0.0), 13.5, 4.8)
			pieces.append(_piece_v(SPIRES[bay % 2], spur_pt + Vector3(0.0, -3.0, 0.0), Vector3(0.32, _yaw_radial(spur_a), 0.0), Vector3(1.6, 2.2, 1.6)))
			if bay % 3 == 0:
				_grounded_brazier(pieces, fl_pt + Vector3(0.0, 0.3, 0.0), _yaw_radial(fl_a), "overhang_traverse", 2.2, 20.0)
			secondary_spot = spur_pt

	bonus_spots.append(fl_pt + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(secondary_spot + Vector3(0.0, 0.6, 0.0))
	_dress_structure(pieces, rng, r0, r0_a, 18.0, 3, 0.04)
	return r0 + Vector3(0.0, 0.8, 0.0)

func _bay_hallway_chimney(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# SHORT BIOME (~195m): HALLWAYS & VERTICAL STONE CHIMNEYS!
	# Enclosed rectangular chimney lined with Gothic ribbed vault arches, framed doorway portals,
	# recessed crawlspace alcoves, stepped corner stairs, and warm hearth-amber doorway sconces!
	var sc := _shell_center(shell, y)
	var center := Vector3(sc.x + cos(zone_axis) * 18.0, y, sc.y + sin(zone_axis) * 18.0)
	var half_w := 19.0
	var seg_h := 48.0
	var wall_t := 5.5

	for side in 4:
		var sa := zone_axis + float(side) * (PI * 0.5)
		var norm := Vector3(cos(sa), 0.0, sin(sa))
		var tang := Vector3(-sin(sa), 0.0, cos(sa))
		var w_center := center + norm * (half_w + wall_t * 0.5)
		var p_a := w_center - tang * (half_w + wall_t)
		var p_b := w_center + tang * (half_w + wall_t)
		if side == (bay % 4):
			_box_between(pieces, p_a + Vector3(0.0, -seg_h + 16.0, 0.0), p_b + Vector3(0.0, -seg_h + 16.0, 0.0), wall_t, 12.0)
			_vault_arch(pieces, w_center + Vector3(0.0, -seg_h + 2.0, 0.0), _yaw_radial(sa), half_w * 1.45, 1.2)
		else:
			_box_between(pieces, w_center + Vector3(0.0, -seg_h, 0.0), w_center + Vector3(0.0, 6.0, 0.0), half_w * 2.15, wall_t)
			if side % 2 == 0:
				_vault_arch(pieces, center + norm * (half_w - 0.8) + Vector3(0.0, -18.0, 0.0), _yaw_radial(sa), half_w * 1.25, 1.12)
			else:
				pieces.append(_piece_v(CRAWL_SPACE, center + norm * (half_w - 1.0) + Vector3(0.0, -22.0, 0.0), Vector3(0.0, _yaw_radial(sa), 0.0), Vector3(3.6, 3.6, 3.8)))

	# Alternating thin interior ledges & chunky stepped corner stairs stepping down inside the chimney!
	for step_i in 4:
		var sa := zone_axis + float((bay + step_i) % 4) * (PI * 0.5)
		var norm := Vector3(cos(sa), 0.0, sin(sa))
		var tang := Vector3(-sin(sa), 0.0, cos(sa))
		var ly := y - 5.0 - float(step_i) * 10.5
		var ledge_a := center + norm * (half_w - 2.6) - tang * 14.0
		var ledge_b := center + norm * (half_w - 2.6) + tang * 14.0
		_box_between(pieces, Vector3(ledge_a.x, ly, ledge_a.z), Vector3(ledge_b.x, ly, ledge_b.z), 4.0, 2.6, 0.0)
		if step_i == 1:
			var d_a := center + norm * (half_w - 1.0) - tang * 10.0 + Vector3(0.0, -16.0, 0.0)
			var d_b := center - norm * (half_w - 1.0) + tang * 10.0 + Vector3(0.0, -24.0, 0.0)
			_catwalk_between(pieces, d_a, d_b, 0.72)

	# Twin opposing vaulted hallway portals linking the masonry chimney directly into the narrowed cavern walls!
	var hall_a := zone_axis + float(bay % 4) * (PI * 0.5)
	var hall_dir := Vector3(cos(hall_a), 0.0, sin(hall_a))
	var landing := center + hall_dir * (half_w - 6.0)
	var hall_inset := minf(16.0, _wall_radius(shell, hall_a, y) * 0.16)
	var hall_out := _wall_point(shell, hall_a, y, hall_inset)
	_box_between(pieces, landing + Vector3(0.0, -2.5, 0.0), _wall_point(shell, hall_a, y, -10.0) + Vector3(0.0, -2.5, 0.0), 14.0, 5.0)
	_box_between(pieces, landing + Vector3(0.0, 12.5, 0.0), _wall_point(shell, hall_a, y, -10.0) + Vector3(0.0, 12.5, 0.0), 16.0, 4.0)
	pieces.append(_piece_v(DOOR, landing + hall_dir * 3.0 + Vector3(0.0, 0.0, 0.0), Vector3(0.0, _yaw_radial(hall_a), 0.0), Vector3(3.4, 3.6, 3.8)))
	pieces.append(_piece_v(BROKEN_KILN, landing + hall_dir * 11.0 + Vector3(0.0, 0.05, 0.0), Vector3(0.0, _yaw_radial(hall_a + PI), 0.0), Vector3(0.85, 0.85, 0.85)))
	# Secondary lower back-gallery connecting the opposite side of the chimney into the close outer cliff.
	var back_a := fposmod(hall_a + PI, TAU)
	var back_dir := Vector3(cos(back_a), 0.0, sin(back_a))
	var back_start := center + back_dir * (half_w - 4.0) + Vector3(0.0, -20.0, 0.0)
	_box_between(pieces, back_start + Vector3(0.0, -2.5, 0.0), _wall_point(shell, back_a, y - 20.0, -10.0) + Vector3(0.0, -2.5, 0.0), 12.0, 4.6)
	_catwalk_between(pieces, back_start + Vector3(0.0, 0.15, 0.0), _wall_point(shell, back_a, y - 20.0, 8.0) + Vector3(0.0, 0.15, 0.0), 1.35)
	if bay % 3 == 0:
		_grounded_brazier(pieces, hall_out + Vector3(0.0, 0.2, 0.0), _yaw_radial(hall_a), "hallway_chimney", 2.2, 18.0)

	bonus_spots.append(hall_out + Vector3(0.0, 0.6, 0.0))
	return landing + Vector3(0.0, 0.6, 0.0)

func _bay_stairwell_gauntlet(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# SHORT BIOME (~180m): SWITCHBACK STAIRWELL GAUNTLET!
	# Real quarter-turn stepped stone stairwell tiers (proc:spiral_stair_tier) wrapping around a turreted
	# monolith core, with planked timber scaffold crossovers and warm torch sconces!
	var core := _center_pt(shell, y)
	_box_between(pieces, core + Vector3(0.0, -48.0, 0.0), core + Vector3(0.0, 6.0, 0.0), 20.0, 20.0)
	pieces.append(_piece_v(TOWER_02, core + Vector3(0.0, 5.5, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(4.5, 3.2, 4.5)))

	var first_landing := Vector3.ZERO
	for s in 4:
		var sa := fposmod(angle + float(s) * (PI * 0.5), TAU)
		var next_a := fposmod(sa + PI * 0.5, TAU)
		var sy := y - float(s) * 10.5
		var p_a := Vector3(core.x + cos(sa) * 24.0, sy, core.z + sin(sa) * 24.0)
		var p_b := Vector3(core.x + cos(next_a) * 24.0, sy - 10.5, core.z + sin(next_a) * 24.0)
		if s == 0:
			first_landing = p_a
		# Alternate chunky quarter-turn spiral masonry stair tiers with clean flat landing runs!
		if s % 2 == 0:
			pieces.append(_piece_v(PROC_STAIR, Vector3(core.x, sy + 0.2, core.z), Vector3(0.0, -sa, 0.0), Vector3(3.15, 1.0, 3.15)))
			if s == 0 and bay % 3 == 0:
				_grounded_brazier(pieces, p_a + Vector3(0.0, 0.2, 0.0), _yaw_radial(sa), "stairwell_gauntlet", 2.2, 18.0)
		else:
			_box_between(pieces, p_a + Vector3(0.0, -2.4, 0.0), p_b + Vector3(0.0, -2.4, 0.0), 11.5, 4.6)
			pieces.append(_piece_v(RAMPS[s % RAMPS.size()], p_a.lerp(p_b, 0.5) + Vector3(0.0, -1.0, 0.0), Vector3(0.0, atan2(-(p_b.z - p_a.z), p_b.x - p_a.x), 0.0), Vector3(4.6, 3.6, 4.4)))
		if s == 0:
			_catwalk_between(pieces, p_a, _wall_point(shell, sa, sy, -8.0), 1.85)
			_balcony_at(pieces, _wall_point(shell, sa, sy - 0.18, -4.0), Vector3(-cos(sa), 0.0, -sin(sa)), 1.35, 1.15)
		elif s == 2:
			_catwalk_between(pieces, p_a, _wall_point(shell, sa, sy, -8.0), 2.1)
			pieces.append(_piece_v(DOOR, p_a + Vector3(cos(sa) * 4.0, 0.0, sin(sa) * 4.0), Vector3(0.0, _yaw_radial(sa), 0.0), Vector3(3.2, 3.2, 3.2)))
			bonus_spots.append(_wall_point(shell, sa, sy, 22.0) + Vector3(0.0, 0.6, 0.0))

	return first_landing + Vector3(0.0, 0.6, 0.0)

func _bay_chute_funnel(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	# SHORT BIOME (~175m): EXPRESS CHUTE FUNNEL!
	# Steep converging ribbed fluted iron chutes, suspended catch-cage rings, and giant industrial
	# WaterWheels replacing monotonous pure-HalfPipe spans!
	var catch_r := 28.0
	var sc := _shell_center(shell, y)
	var catch_pt := Vector3(sc.x + cos(angle) * catch_r, y, sc.y + sin(angle) * catch_r)
	var opp_a := fposmod(angle + PI, TAU)
	var opp_pt := Vector3(sc.x + cos(opp_a) * catch_r, y - 16.0, sc.y + sin(opp_a) * catch_r)

	_box_between(pieces, _wall_point(shell, angle, y + 2.0, -10.0) + Vector3(0.0, -3.0, 0.0), catch_pt + Vector3(0.0, -3.0, 0.0), 15.0, 5.5)
	_fluted_chute_between(pieces, _wall_point(shell, fposmod(angle + 0.65, TAU), y + 28.0, -4.0), catch_pt + Vector3(0.0, -0.6, 0.0), 1.4)
	_fluted_chute_between(pieces, catch_pt + Vector3(0.0, -2.0, 0.0), opp_pt + Vector3(0.0, -0.6, 0.0), 1.35)
	# Third converging express chute feeding off the opposite narrowed throat wall into opp_pt!
	_fluted_chute_between(pieces, _wall_point(shell, fposmod(angle - 0.85, TAU), y + 18.0, -4.0), opp_pt + Vector3(0.0, -0.4, 0.0), 1.3)
	_box_between(pieces, opp_pt + Vector3(0.0, -3.0, 0.0), _wall_point(shell, opp_a, y - 16.0, -10.0) + Vector3(0.0, -3.0, 0.0), 14.0, 5.5)
	_pipe_between(pieces, opp_pt + Vector3(0.0, -2.5, 0.0), _wall_point(shell, fposmod(opp_a + 0.72, TAU), y - 56.0, 20.0), 4.0)

	# Hanging catch-cage ring on alternating bays only (other bays leave an open sheared truss drop for pacing contrast!).
	var cage_pos := catch_pt.lerp(opp_pt, 0.5) + Vector3(0.0, -6.0, 0.0)
	if bay % 2 == 0:
		_truss_between(pieces, catch_pt + Vector3(0.0, -2.0, 0.0), cage_pos + Vector3(0.0, 3.0, 0.0), 0.9)
		_varied_truss_span(pieces, rng, opp_pt + Vector3(0.0, -2.0, 0.0), cage_pos + Vector3(0.0, 3.0, 0.0), 0.9, 0.48)
		var ring := _piece_v(PROC_CAGE, cage_pos, Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(1.3, 1.1, 1.3))
		if bay % 4 == 0:
			_with_light(ring, _biome_light_color("chute_funnel"), 2.4, 20.0)
		pieces.append(ring)
	else:
		_varied_truss_span(pieces, rng, catch_pt + Vector3(0.0, -3.5, 0.0), opp_pt + Vector3(0.0, -3.5, 0.0), 1.0, 0.72)

	bonus_spots.append(opp_pt + Vector3(0.0, 0.6, 0.0))
	return catch_pt + Vector3(0.0, 0.6, 0.0)

# --- FIFTEEN SIGNATURE HERO LANDMARKS (one unmistakable centerpiece per biome zone!) ---

func _build_hero_landmark(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, biome: String, angle: float, zone_axis: float, y: float, bay: int, bonus_spots: Array[Vector3]) -> Vector3:
	match biome:
		"sanctum_cloister":
			return _hero_cloister_rotunda(pieces, shell, rng, angle, y, bonus_spots)
		"outer_abyss":
			return _hero_spiral_cliff_aqueduct(pieces, shell, rng, zone_axis, y, bonus_spots)
		"central_monolith":
			return _hero_citadel_keep(pieces, shell, rng, zone_axis, y, bonus_spots)
		"shattered_collapse":
			return _hero_fallen_colossus(pieces, shell, rng, zone_axis, y, bonus_spots)
		"root_labyrinth":
			return _hero_root_cradle(pieces, shell, rng, zone_axis, y, bonus_spots)
		"void_chasm":
			return _hero_needle_bridge(pieces, shell, rng, zone_axis, y, bonus_spots)
		"cantilever_shelves":
			return _hero_broken_aqueduct(pieces, shell, rng, zone_axis, y, bonus_spots)
		"split_canyon":
			return _hero_twin_gate_crossing(pieces, shell, rng, zone_axis, y, bonus_spots)
		"sunken_warren":
			return _hero_sunken_vault(pieces, shell, rng, zone_axis, y, bonus_spots)
		"balcony_chasm":
			return _hero_grand_balustrade(pieces, shell, rng, zone_axis, y, bonus_spots)
		"bar_spike_abyss":
			return _hero_iron_lattice(pieces, shell, rng, zone_axis, y, bonus_spots)
		"ash_dunes":
			return _hero_dunes_cascade(pieces, shell, rng, zone_axis, y, bonus_spots)
		"buried_sand_shrine":
			return _hero_idol_sand_basin(pieces, shell, rng, zone_axis, y, bonus_spots)
		"twin_rim_canyon":
			return _hero_annular_archway(pieces, shell, rng, angle, y, bonus_spots)
		"spindle_catwalks":
			return _hero_spindle_belt(pieces, shell, rng, angle, y, bonus_spots)
		"obelisk_cloister_ring":
			return _hero_halo_sanctum(pieces, shell, rng, angle, y, bonus_spots)
		"glacier_slide":
			return _hero_turnaround_basin(pieces, shell, rng, zone_axis, y, bonus_spots)
		"corkscrew_descent":
			return _hero_helix_spire_bridge(pieces, shell, rng, zone_axis, y, bonus_spots)
		"overhang_traverse":
			return _hero_hanging_gallery(pieces, shell, rng, zone_axis, y, bonus_spots)
		"hallway_chimney":
			return _hero_vaulted_shaft(pieces, shell, rng, zone_axis, y, bonus_spots)
		"stairwell_gauntlet":
			return _hero_switchback_keep(pieces, shell, rng, zone_axis, y, bonus_spots)
		"chute_funnel":
			return _hero_triple_funnel(pieces, shell, rng, zone_axis, y, bonus_spots)
		_:
			return _hero_twin_fang_viaduct(pieces, shell, rng, zone_axis, y, bonus_spots)

func _hero_cloister_rotunda(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	var center := _center_pt(shell, y)
	var chamber_scale := 2.35
	pieces.append(_piece_v(CHAMBER, center + Vector3(0.0, -7.8, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(chamber_scale, chamber_scale * 0.95, chamber_scale)))
	pieces.append(_piece_v(TALL_CUBE, center + Vector3(0.0, -14.0, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(38.0, 3.6, 38.0)))
	_monumental_plaza(pieces, rng, center + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 3.4, 1)
	_grounded_brazier(pieces, center + Vector3(cos(angle + 0.7) * 9.5, 0.4, sin(angle + 0.7) * 9.5), _yaw_radial(angle), "sanctum_cloister", 2.5, 24.0)

	for i in 4:
		var a := fposmod(angle + float(i) * (PI * 0.5), TAU)
		var wall_deck := _wall_abutment(pieces, shell, rng, a, y, 26.0, 1.2, false, true)
		var rim_pt := center + Vector3(cos(a) * 48.0, 0.0, sin(a) * 48.0)
		_viaduct_span(pieces, rng, wall_deck, rim_pt, 18.0, 7.0, true, 0.0)
		_viaduct_span(pieces, rng, rim_pt, center + Vector3(cos(a) * 16.0, 0.0, sin(a) * 16.0), 15.0, 6.2, false, 0.0)
		var ta := fposmod(a + PI * 0.25, TAU)
		var diag_pt := center + Vector3(cos(ta) * 44.0, 0.0, sin(ta) * 44.0)
		_box_between(pieces, rim_pt + Vector3(0.0, -3.5, 0.0), diag_pt + Vector3(0.0, -3.5, 0.0), 11.0, 6.5)
		_box_between(pieces, diag_pt + Vector3(0.0, -3.5, 0.0), _wall_point(shell, ta, y - 8.0, -12.0), 11.0, 6.5)
		if i % 2 == 0:
			pieces.append(_piece_v(PROC_OBELISK, diag_pt + Vector3(0.0, 4.0, 0.0), Vector3(0.0, _yaw_radial(ta), 0.0), Vector3(2.0, 2.4, 2.0)))
		else:
			pieces.append(_piece_v(GHOST_TOWERS[2], diag_pt + Vector3(0.0, -32.0, 0.0), Vector3(0.0, _yaw_radial(ta), 0.0), Vector3(1.3, 1.3, 1.3)))
		_vault_arch(pieces, rim_pt, _yaw_radial(a), 17.5, 1.2)
		bonus_spots.append(wall_deck + Vector3(0.0, 0.6, 0.0))
	return center + Vector3(0.0, 0.9, 0.0)

func _hero_spiral_cliff_aqueduct(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	var in_ring := _core_radius(shell, angle, y) > 0.5
	var steps := 5
	var prev_deck := Vector3.ZERO
	var first_deck := Vector3.ZERO
	for i in steps:
		var a := fposmod(angle + float(i) * (0.72 if in_ring else 0.95), TAU)
		var sy := y - float(i) * 12.0
		var on_core := in_ring and (i % 2 == 1) and _core_radius(shell, a, sy) >= 14.0
		var deck := _core_abutment(pieces, shell, rng, a, sy, 24.0, 1.1) if on_core else _wall_abutment(pieces, shell, rng, a, sy, 30.0, 1.15)
		if i == 0:
			first_deck = deck
			_monumental_plaza(pieces, rng, deck + Vector3(0.0, 0.4, 0.0), _yaw_radial(a), 2.6, 1)
			_grounded_brazier(pieces, deck + Vector3(-sin(a) * 6.5, 0.4, cos(a) * 6.5), _yaw_radial(a), "outer_abyss", 2.4, 22.0)
		else:
			var rim_p := prev_deck + (deck - prev_deck).normalized() * 12.0 + Vector3(0.0, -2.0, 0.0)
			var rim_c := deck + (prev_deck - deck).normalized() * 12.0 + Vector3(0.0, -2.0, 0.0)
			if i == steps - 1:
				_fluted_chute_between(pieces, rim_p, rim_c, 1.35)
			else:
				_viaduct_span(pieces, rng, rim_p, rim_c, 16.0, 6.2, true, 0.0)
			bonus_spots.append(deck + Vector3(0.0, 0.6, 0.0))
		if i % 2 == 0:
			var hc_pos := _wall_point(shell, a, sy - 14.0, 22.0)
			_truss_between(pieces, _wall_point(shell, a, sy - 8.0, -10.0), hc_pos + Vector3(0.0, 4.0, 0.0), 0.95)
			_truss_between(pieces, deck + Vector3(0.0, -2.0, 0.0), hc_pos + Vector3(0.0, 4.0, 0.0), 0.9)
			pieces.append(_piece_v(PROC_CAGE, hc_pos, Vector3(0.0, _yaw_radial(a), 0.0), Vector3(1.15, 1.25, 1.15)))
		else:
			pieces.append(_piece_v(TOWER, _wall_point(shell, a, sy - 36.0, 6.0), Vector3(0.0, _yaw_radial(a), 0.0), Vector3(3.2, 2.8, 3.2)))
		prev_deck = deck
	return first_deck + Vector3(0.0, 0.9, 0.0)

func _hero_citadel_keep(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	var sc := _shell_center(shell, y)
	var offset := Vector3(sc.x + cos(angle) * 20.0, 0.0, sc.y + sin(angle) * 20.0)
	var top_pt := offset + Vector3(0.0, y, 0.0)
	var mid_pt := offset + Vector3(0.0, y - 34.0, 0.0)
	var yaw := _yaw_radial(angle)

	pieces.append(_piece_v(PROC_OBELISK, offset + Vector3(0.0, y + 4.0, 0.0), Vector3(0.0, yaw, 0.0), Vector3(4.2, 4.4, 4.2)))
	_monumental_plaza(pieces, rng, top_pt + Vector3(0.0, 0.4, 0.0), yaw, 4.4, 1)
	_monumental_plaza(pieces, rng, mid_pt + Vector3(0.0, 0.4, 0.0), yaw + 0.8, 5.2, 2)
	_grounded_brazier(pieces, top_pt + Vector3(cos(angle + 1.1) * 11.0, 0.4, sin(angle + 1.1) * 11.0), yaw, "central_monolith", 2.6, 24.0)

	for i in 4:
		var a := fposmod(angle + float(i) * (PI * 0.5), TAU)
		var wall_lo := _wall_point(shell, a, y - 62.0, -12.0)
		var wall_hi := _wall_abutment(pieces, shell, rng, a, y - 10.0, 22.0, 1.05)
		var rim_hi := offset + Vector3(cos(a) * 28.0, y - 4.0, sin(a) * 28.0)
		var rim_lo := offset + Vector3(cos(a) * 34.0, y - 36.0, sin(a) * 34.0)
		_box_between(pieces, wall_lo, rim_hi, 14.0, 9.5)
		if i % 2 == 0:
			_viaduct_span(pieces, rng, wall_hi, rim_hi + Vector3(0.0, 2.0, 0.0), 15.0, 6.0, true, 0.0)
			pieces.append(_piece_v(GHOST_TOWERS[1], rim_lo + Vector3(0.0, -14.0, 0.0), Vector3(0.0, _yaw_radial(a), 0.0), Vector3(1.15, 1.25, 1.15)))
		else:
			pieces.append(_piece_v(PROC_ZIGGURAT, rim_lo + Vector3(0.0, -3.2, 0.0), Vector3(0.0, _yaw_radial(a), 0.0), Vector3(2.2, 1.5, 2.2)))
		_box_between(pieces, rim_hi + Vector3(0.0, -3.0, 0.0), rim_lo + Vector3(0.0, -3.0, 0.0), 12.0, 5.5)
		pieces.append(_piece_v(RAMPS[3], rim_hi.lerp(rim_lo, 0.5) + Vector3(0.0, -2.2, 0.0), Vector3(0.0, _yaw_radial(a), 0.0), Vector3(7.5, 5.5, 6.2)))
		bonus_spots.append(rim_lo + Vector3(0.0, 1.0, 0.0))
	return top_pt + Vector3(0.0, 0.9, 0.0)

func _hero_fallen_colossus(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	var opp := fposmod(angle + PI + rng.randf_range(-0.25, 0.25), TAU)
	var hi_deck := _wall_abutment(pieces, shell, rng, angle, y + 18.0, 32.0, 1.3)
	var lo_deck := _wall_abutment(pieces, shell, rng, opp, y - 42.0, 34.0, 1.3)
	var mid := hi_deck.lerp(lo_deck, 0.46)

	_fallen_tower_between(pieces, hi_deck + Vector3(0.0, -4.0, 0.0), lo_deck + Vector3(0.0, -4.0, 0.0), 3.8)
	_viaduct_span(pieces, rng, hi_deck + Vector3(0.0, -2.0, 0.0), lo_deck + Vector3(0.0, -2.0, 0.0), 20.0, 7.5, true, 0.52)

	var side_a := fposmod(angle + PI * 0.5, TAU)
	var side_b := fposmod(angle - PI * 0.5, TAU)
	_fallen_tower_between(pieces, _wall_point(shell, side_a, y + 4.0, -8.0), mid + Vector3(0.0, -10.0, 0.0), 2.8)
	_truss_between(pieces, _wall_point(shell, side_b, y - 34.0, -10.0), mid + Vector3(0.0, -6.0, 0.0), 1.35)
	pieces.append(_piece_v(PROC_SLAB, hi_deck.lerp(mid, 0.5) + Vector3(0.0, -1.5, 0.0), Vector3(0.28, _yaw_radial(angle), -0.18), Vector3(1.85, 1.6, 1.85)))
	pieces.append(_piece_v(STONE_SPHERE, mid.lerp(lo_deck, 0.5) + Vector3(0.0, 0.5, 0.0), Vector3(0.2, _yaw_radial(opp), 0.1), Vector3(2.0, 2.0, 2.0)))

	_monumental_plaza(pieces, rng, mid + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 3.4, 0)
	_grounded_brazier(pieces, hi_deck + Vector3(0.0, 0.3, 0.0), _yaw_radial(angle), "shattered_collapse", 2.5, 22.0)
	bonus_spots.append(hi_deck + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(lo_deck + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(hi_deck.lerp(mid, 0.5) + Vector3(0.0, 1.0, 0.0))
	return mid + Vector3(0.0, 0.9, 0.0)

func _hero_root_cradle(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	var sc := _shell_center(shell, y - 6.0)
	var center := Vector3(sc.x + cos(angle) * 14.0, y - 6.0, sc.y + sin(angle) * 14.0)
	var chamber_scale := 2.2
	pieces.append(_piece_v(CHAMBER, center + Vector3(0.0, -7.5, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(chamber_scale, chamber_scale * 0.92, chamber_scale)))
	pieces.append(_piece_v(TALL_CUBE, center + Vector3(0.0, -13.5, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(36.0, 3.6, 36.0)))
	_monumental_plaza(pieces, rng, center + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 3.5, 0)
	_grounded_brazier(pieces, center + Vector3(cos(angle + 0.8) * 9.5, 0.4, sin(angle + 0.8) * 9.5), _yaw_radial(angle), "root_labyrinth", 2.4, 22.0)

	for i in 6:
		var a := fposmod(angle + float(i) * (TAU / 6.0), TAU)
		var wall_pt := _wall_point(shell, a, y + (12.0 if i % 2 == 0 else -10.0), 10.0)
		if i % 2 == 0:
			pieces.append(_piece_v(PROC_ROOT_ARCH, wall_pt, Vector3(0.18, _yaw_radial(a), 0.08), Vector3(2.0, 2.2, 2.0)))
			var deck := _wall_abutment(pieces, shell, rng, a, y - float(i) * 2.5, 32.0, 1.2)
			var rim := center + Vector3(cos(a) * 16.0, -2.0, sin(a) * 16.0)
			_catwalk_between(pieces, deck, rim, 2.2)
			pieces.append(_piece_v(PROC_ROOT_ARCH, deck.lerp(center, 0.55) + Vector3(0.0, 0.2, 0.0), Vector3(0.0, _yaw_radial(a), 0.0), Vector3(1.5, 1.6, 1.5)))
			bonus_spots.append(deck + Vector3(0.0, 0.6, 0.0))
		else:
			pieces.append(_piece_v(ROOTS, wall_pt, Vector3(0.32, _yaw_radial(a), 0.12), Vector3(4.5, 4.8, 4.2)))
			if i == 1:
				pieces.append(_piece_v(BUILDING_ROUND, center + Vector3(cos(a) * 16.0, -1.2, sin(a) * 16.0), Vector3(0.0, _yaw_radial(a + PI), 0.0), Vector3(1.6, 1.6, 1.6)))
	return center + Vector3(0.0, 0.9, 0.0)

func _hero_twin_fang_viaduct(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	var in_ring := _core_radius(shell, angle, y) > 0.5
	var opp := angle if in_ring else fposmod(angle + PI, TAU)
	var a_deck := _wall_abutment(pieces, shell, rng, angle, y + 6.0, 34.0 if in_ring else 44.0, 1.35)
	var b_deck := _core_abutment(pieces, shell, rng, opp, y - 14.0, 26.0, 1.25) if in_ring else _wall_abutment(pieces, shell, rng, opp, y - 16.0, 44.0, 1.35)
	var mid := a_deck.lerp(b_deck, 0.5)
	var tangent := Vector3(-sin(angle), 0.0, cos(angle))

	pieces.append(_piece_v(PROC_BASALT, a_deck + tangent * 12.0 + Vector3(0.0, 1.0, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.0, 2.6, 2.0)))
	_grounded_brazier(pieces, a_deck + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), "spire_chasm", 2.6, 24.0)
	pieces.append(_piece_v(PROC_BASALT, b_deck - tangent * 12.0 + Vector3(0.0, 1.0, 0.0), Vector3(0.0, _yaw_radial(opp), 0.0), Vector3(2.0, 2.6, 2.0)))
	_box_between(pieces, mid - tangent * 20.0 + Vector3(0.0, -4.0, 0.0), mid + tangent * 20.0 + Vector3(0.0, -4.0, 0.0), 10.0, 7.0)
	pieces.append(_piece_v(GHOST_TOWERS[0], mid + tangent * 18.0 + Vector3(0.0, -28.0, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(1.25, 1.3, 1.25)))
	pieces.append(_piece_v(GHOST_TOWERS[1], mid - tangent * 18.0 + Vector3(0.0, -28.0, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(1.15, 1.15, 1.15)))

	_fluted_chute_between(pieces, a_deck + tangent * 14.0 + Vector3(0.0, -2.0, 0.0), b_deck + tangent * 14.0 + Vector3(0.0, -2.0, 0.0), 1.35)
	_pipe_between(pieces, a_deck - tangent * 14.0 + Vector3(0.0, -2.5, 0.0), b_deck - tangent * 14.0 + Vector3(0.0, -2.5, 0.0), 3.4)
	_viaduct_span(pieces, rng, a_deck + Vector3(0.0, -2.0, 0.0), b_deck + Vector3(0.0, -2.0, 0.0), 14.0, 6.2, true, 0.0)

	_monumental_plaza(pieces, rng, mid + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 3.4, 2)
	bonus_spots.append(a_deck + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(b_deck + Vector3(0.0, 0.6, 0.0))
	return mid + Vector3(0.0, 0.9, 0.0)

func _hero_needle_bridge(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE HANGING NEEDLE BRIDGE (void_chasm hero): razor-thin iron-truss causeway & lavender-lit lantern cage over 100m of open void!
	var in_ring := _core_radius(shell, angle, y) > 0.5
	var opp := angle if in_ring else fposmod(angle + PI, TAU)
	var a_deck := _wall_abutment(pieces, shell, rng, angle, y, 30.0 if in_ring else 36.0, 1.2)
	var b_deck := _core_abutment(pieces, shell, rng, opp, y - 12.0, 24.0, 1.15) if in_ring else _wall_abutment(pieces, shell, rng, opp, y - 14.0, 36.0, 1.2)
	var mid := a_deck.lerp(b_deck, 0.5)

	_truss_between(pieces, a_deck + Vector3(0.0, -1.0, 0.0), b_deck + Vector3(0.0, -1.0, 0.0), 1.65)
	_monumental_plaza(pieces, rng, mid + Vector3(0.0, 0.3, 0.0), _yaw_radial(angle), 2.4, 2)
	var tang_n := Vector3(-sin(angle), 0.0, cos(angle))
	_truss_between(pieces, mid + tang_n * 7.5 + Vector3(0.0, -0.5, 0.0), mid + tang_n * 7.5 + Vector3(0.0, 12.0, 0.0), 0.85)
	_truss_between(pieces, mid - tang_n * 7.5 + Vector3(0.0, -0.5, 0.0), mid - tang_n * 7.5 + Vector3(0.0, 12.0, 0.0), 0.85)
	_truss_between(pieces, mid - tang_n * 8.0 + Vector3(0.0, 12.0, 0.0), mid + tang_n * 8.0 + Vector3(0.0, 12.0, 0.0), 0.85)
	var lantern := _piece_v(PROC_CAGE, mid + Vector3(0.0, 9.5, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(1.3, 1.15, 1.3))
	_with_light(lantern, _biome_light_color("void_chasm"), 2.8, 26.0)
	pieces.append(lantern)
	pieces.append(_piece_v(PROC_BASALT, a_deck + Vector3(0.0, 0.5, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.0, 2.8, 2.0)))
	pieces.append(_piece_v(GHOST_TOWERS[0], b_deck + Vector3(0.0, -28.0, 0.0), Vector3(0.0, _yaw_radial(opp), 0.0), Vector3(1.15, 1.2, 1.15)))
	bonus_spots.append(a_deck + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(b_deck + Vector3(0.0, 0.6, 0.0))
	return mid + Vector3(0.0, 0.9, 0.0)

func _hero_broken_aqueduct(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE GREAT BROKEN AQUEDUCT (cantilever_shelves hero): colossal viaduct + snapped Bridge.glb + WaterWheel!
	var cr := _core_radius(shell, angle, y)
	var wr := _wall_radius(shell, angle, y)
	var in_ring := cr > 0.5
	var opp := angle if in_ring else fposmod(angle + PI, TAU)
	var root_a := _wall_point(shell, angle, y + 6.0, -16.0)
	var tip_a := _wall_point(shell, angle, y, (wr - cr) * 0.45 if in_ring else 122.0)
	var root_b := _core_point(shell, opp, y - 22.0, -10.0) if in_ring else _wall_point(shell, opp, y - 24.0, -16.0)
	var tip_b := _core_point(shell, opp, y - 24.0, (wr - cr) * 0.32) if in_ring else _wall_point(shell, opp, y - 28.0, 88.0)

	_viaduct_span(pieces, rng, root_a, tip_a, 24.0, 8.2, true, 0.0)
	_box_between(pieces, _wall_point(shell, angle, y - 62.0, -12.0), root_a.lerp(tip_a, 0.65) + Vector3(0.0, -8.0, 0.0), 16.0, 11.0)
	_monumental_plaza(pieces, rng, tip_a + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 3.0, 1)
	_balcony_at(pieces, tip_a + Vector3(0.0, 0.4, 0.0), Vector3(-cos(angle), 0.0, -sin(angle)), 1.6, 1.6)
	_grounded_brazier(pieces, tip_a + Vector3(-sin(angle) * 7.5, 0.4, cos(angle) * 7.5), _yaw_radial(angle), "cantilever_shelves", 2.5, 24.0)

	_viaduct_span(pieces, rng, root_b, tip_b, 22.0, 7.6, true, 0.14)
	_monumental_plaza(pieces, rng, tip_b + Vector3(0.0, 0.4, 0.0), _yaw_radial(opp), 2.8, 0)
	# Ribbed iron chute plunging off the snapped aqueduct tip + watertight flank bastion!
	_fluted_chute_between(pieces, tip_a + Vector3(0.0, -5.0, 0.0), tip_b + Vector3(0.0, -1.5, 0.0), 1.4)
	var aq_mid := root_a.lerp(tip_a, 0.55)
	var aq_cage := aq_mid + Vector3(-sin(angle) * 14.0, -5.0, cos(angle) * 14.0)
	_truss_between(pieces, aq_mid + Vector3(0.0, -2.0, 0.0), aq_cage + Vector3(0.0, 4.0, 0.0), 0.95)
	pieces.append(_piece_v(PROC_CAGE, aq_cage, Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(1.5, 1.5, 1.5)))
	_vault_arch(pieces, tip_a, _yaw_radial(angle), 22.0, 1.15)
	bonus_spots.append(tip_b + Vector3(0.0, 0.8, 0.0))
	bonus_spots.append(root_a.lerp(tip_a, 0.45) + Vector3(0.0, 1.0, 0.0))
	return tip_a + Vector3(0.0, 0.9, 0.0)

func _hero_twin_gate_crossing(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE TWIN-GATE CROSSING (split_canyon hero): fortified Castle gatehouse + grand Bridge.glb + express fluted chute!
	var opp := fposmod(angle + PI, TAU)
	var gate_a := _wall_abutment(pieces, shell, rng, angle, y + 6.0, 44.0, 1.35, false, true)
	var gate_b := _wall_abutment(pieces, shell, rng, opp, y - 14.0, 44.0, 1.35, false, true)
	var tangent := Vector3(-sin(angle), 0.0, cos(angle))

	_monumental_plaza(pieces, rng, gate_a + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 3.2, 1)
	_monumental_plaza(pieces, rng, gate_b + Vector3(0.0, 0.4, 0.0), _yaw_radial(opp), 3.2, 1)
	pieces.append(_piece_v(TOWER_02, gate_a + tangent * 10.0 + Vector3(0.0, 0.5, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(4.0, 4.2, 4.0)))
	_grounded_brazier(pieces, gate_a + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), "split_canyon", 2.5, 22.0)
	pieces.append(_piece_v(PROC_BASALT, gate_b - tangent * 10.0 + Vector3(0.0, 0.8, 0.0), Vector3(0.0, _yaw_radial(opp), 0.0), Vector3(2.0, 2.4, 2.0)))
	_grounded_brazier(pieces, gate_b + Vector3(0.0, 0.4, 0.0), _yaw_radial(opp), "split_canyon", 2.5, 22.0, Color(0.94, 0.14, 0.22))

	# Upper wide arched crossing + monumental Bridge.glb frame + lower fast ribbed iron express crossing.
	_viaduct_span(pieces, rng, gate_a + tangent * 12.0, gate_b + tangent * 12.0 + Vector3(0.0, 14.0, 0.0), 15.0, 6.2, true, 0.0)
	_fluted_chute_between(pieces, gate_a - tangent * 14.0 + Vector3(0.0, -3.5, 0.0), gate_b - tangent * 14.0 + Vector3(0.0, -1.5, 0.0), 1.4)

	# Keep First-Kiln-style narrow cliffside rescue ledges continuous down BOTH flanks through the hero bay!
	for flank_sign in [-1.0, 1.0]:
		var flank_base := fposmod(angle + float(flank_sign) * (PI * 0.5), TAU)
		for tier in 3:
			var zig := 0.24 if (tier % 2 == 0) else -0.24
			var la := fposmod(flank_base + zig, TAU)
			var ly := y + 6.0 - float(tier) * 20.0
			var jut := rng.randf_range(10.5, 14.0)
			_box_between(pieces, _wall_point(shell, la, ly - 1.8, -12.0), _wall_point(shell, la, ly - 1.8, jut), 6.2, 3.2, 0.04, 2.5)
			_box_between(pieces, _wall_point(shell, fposmod(la - 0.10, TAU), ly - 1.5, jut * 0.72), _wall_point(shell, fposmod(la + 0.10, TAU), ly - 2.1, jut * 0.72), 4.4, 2.6, 0.03, 1.8)

	bonus_spots.append(gate_b + Vector3(0.0, 0.8, 0.0))
	bonus_spots.append(gate_a.lerp(gate_b, 0.5) + tangent * 12.0 + Vector3(0.0, 8.0, 0.0))
	return gate_a + Vector3(0.0, 0.9, 0.0)

func _hero_sunken_vault(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE SUNKEN CLOISTER VAULT (sunken_warren hero): two-story stacked vaulted catacomb chambers with
	# Chamber_Entrance, Gothic ribbed vault arches, sunken dome vaults, and warm subterranean torchlight!
	var sc := _shell_center(shell, y)
	var center := Vector3(sc.x + cos(angle) * 16.0, y, sc.y + sin(angle) * 16.0)
	var lower := center + Vector3(0.0, -28.0, 0.0)
	pieces.append(_piece_v(CHAMBER, center + Vector3(0.0, -7.6, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.2, 2.1, 2.2)))
	pieces.append(_piece_v(TALL_CUBE, center + Vector3(0.0, -13.6, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(36.0, 3.6, 36.0)))
	_monumental_plaza(pieces, rng, center + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 3.5, 1)
	_monumental_plaza(pieces, rng, lower + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle + 0.7), 4.0, 1)
	_grounded_brazier(pieces, center + Vector3(cos(angle + 0.7) * 9.5, 0.4, sin(angle + 0.7) * 9.5), _yaw_radial(angle), "sunken_warren", 2.5, 24.0)

	for i in 4:
		var a := fposmod(angle + float(i) * (PI * 0.5), TAU)
		var d_hi := _wall_abutment(pieces, shell, rng, a, y, 28.0, 1.15, false, true)
		_viaduct_span(pieces, rng, d_hi, center + Vector3(cos(a) * 18.0, 0.0, sin(a) * 18.0), 17.0, 6.4, true, 0.0)
		_box_between(pieces, d_hi + Vector3(0.0, 15.0, 0.0), center + Vector3(cos(a) * 24.0, 15.0, sin(a) * 24.0), 19.0, 5.0)
		_vault_arch(pieces, d_hi.lerp(center, 0.42), _yaw_radial(a), 17.0, 1.1)
		if i % 2 == 0:
			var d_lo := _wall_abutment(pieces, shell, rng, a, y - 28.0, 32.0, 1.1, false, true)
			_viaduct_span(pieces, rng, d_lo, lower + Vector3(cos(a) * 20.0, 0.0, sin(a) * 20.0), 15.0, 6.0, false, 0.0)
			bonus_spots.append(d_lo + Vector3(0.0, 0.6, 0.0))
		else:
			pieces.append(_piece_v(BUILDING_ROUND, d_hi + Vector3(0.0, 0.5, 0.0), Vector3(0.0, _yaw_radial(a), 0.0), Vector3(1.5, 1.5, 1.5)))
		bonus_spots.append(d_hi + Vector3(0.0, 0.6, 0.0))
	return center + Vector3(0.0, 0.9, 0.0)

func _hero_grand_balustrade(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE GRAND BALUSTRADE (balcony_chasm hero): monumental balcony bastion + planked skywalk lined with
	# strut-braced cantilevered balconies & warm amber lanterns over the deep void!
	var in_ring := _core_radius(shell, angle, y) > 0.5
	var opp := angle if in_ring else fposmod(angle + PI, TAU)
	var keep_pt := _wall_point(shell, angle, y, 32.0 if in_ring else 36.0)
	var opp_pt := _core_point(shell, opp, y - 12.0, 22.0) if in_ring else _wall_point(shell, opp, y - 14.0, 32.0)
	_box_between(pieces, _wall_point(shell, angle, y, -14.0) + Vector3(0.0, -4.0, 0.0), keep_pt + Vector3(0.0, -4.0, 0.0), 26.0, 8.0)
	_box_between(pieces, (_core_point(shell, opp, y - 12.0, -10.0) if in_ring else _wall_point(shell, opp, y - 14.0, -14.0)) + Vector3(0.0, -4.0, 0.0), opp_pt + Vector3(0.0, -4.0, 0.0), 22.0, 7.5)
	pieces.append(_piece_v(PROC_ZIGGURAT, keep_pt + Vector3(0.0, -5.2, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.4, 1.6, 2.4)))
	_vault_arch(pieces, keep_pt, _yaw_radial(angle), 22.0, 1.2)
	_grounded_brazier(pieces, keep_pt + Vector3(-sin(angle) * 7.5, 0.3, cos(angle) * 7.5), _yaw_radial(angle), "balcony_chasm", 2.5, 24.0)

	# Long planked timber skywalk spanning straight across the chasm, bristling with cantilevered balconies!
	_catwalk_between(pieces, keep_pt, opp_pt, 2.2)
	var tang := Vector3(-sin(angle), 0.0, cos(angle))
	for i in 5:
		var t := float(i + 1) / 6.0
		var pt := keep_pt.lerp(opp_pt, t)
		var side := 1.0 if i % 2 == 0 else -1.0
		_balcony_at(pieces, pt, tang * side, 1.55, 1.15)

	var mid_bridge := keep_pt.lerp(opp_pt, 0.5)
	bonus_spots.append(opp_pt + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(mid_bridge + Vector3(0.0, 0.8, 0.0))
	return keep_pt + Vector3(0.0, 0.8, 0.0)

func _hero_iron_lattice(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE VERTICAL IRON CAGE (bar_spike_abyss hero):
	# Giant furnace-lit octagonal iron cages ringed by riveted iron lattice trusses & dark spires!
	# In donut/ring mode, wraps an industrial 6-column cage ring around the open annular canyon!
	var in_ring := _core_radius(shell, angle, y) > 0.5
	var entry := _wall_point(shell, angle, y, 24.0)
	_box_between(pieces, _wall_point(shell, angle, y, -14.0) + Vector3(0.0, -2.6, 0.0), entry + Vector3(0.0, -2.6, 0.0), 14.0, 5.0)

	if in_ring:
		var cols: Array[Vector3] = []
		for i in 6:
			var a := fposmod(angle + float(i) * (TAU / 6.0), TAU)
			var sy := y - float(i) * 6.0
			var cr := _core_radius(shell, a, sy)
			var wr := _wall_radius(shell, a, sy)
			var r := lerpf(cr, wr, 0.44 if i % 2 == 0 else 0.60)
			var sc := _shell_center(shell, sy)
			var cp := Vector3(sc.x + cos(a) * r, sy, sc.y + sin(a) * r)
			cols.append(cp)
			var cage := _piece_v(PROC_CAGE, cp + Vector3(0.0, -14.0, 0.0), Vector3(0.0, _yaw_radial(a), 0.0), Vector3(1.5, 2.2, 1.5))
			if i % 3 == 0:
				_with_light(cage, _biome_light_color("bar_spike_abyss"), 2.8, 26.0)
			pieces.append(cage)
			_truss_between(pieces, _wall_point(shell, a, sy - 8.0, -10.0), cp + Vector3(0.0, -8.0, 0.0), 1.05)
			_truss_between(pieces, _core_point(shell, a, sy - 10.0, -8.0), cp + Vector3(0.0, -8.0, 0.0), 1.05)
			bonus_spots.append(cp + Vector3(0.0, -4.0, 0.0))
		_truss_between(pieces, entry + Vector3(0.0, -1.5, 0.0), cols[0] + Vector3(0.0, -1.5, 0.0), 1.2)
		for i in 6:
			_truss_between(pieces, cols[i] + Vector3(0.0, -8.0, 0.0), cols[(i + 1) % 6] + Vector3(0.0, -8.0, 0.0), 1.1)
			pieces.append(_piece_v(SPIRES[i % 2], cols[i].lerp(cols[(i + 1) % 6], 0.5) + Vector3(0.0, -8.0, 0.0), Vector3(0.45, float(i), 0.25), Vector3(1.8, 2.5, 1.8)))
		return entry + Vector3(0.0, 0.8, 0.0)

	# Monumental twin stacked iron cage rings physically suspended from the 6 perimeter columns!
	var sc_hi := _center_pt(shell, y - 10.0)
	var sc_lo := _center_pt(shell, y - 40.0)
	var center_cage_hi := _piece_v(PROC_CAGE, sc_hi, Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.4, 2.1, 2.4))
	_with_light(center_cage_hi, _biome_light_color("bar_spike_abyss"), 2.9, 26.0)
	pieces.append(center_cage_hi)
	pieces.append(_piece_v(PROC_CAGE, sc_lo, Vector3(0.0, _yaw_radial(angle + 0.4), 0.0), Vector3(2.1, 2.1, 2.1)))

	var cols: Array[Vector3] = []
	var sc_top := _shell_center(shell, y)
	for i in 6:
		var a := fposmod(angle + float(i) * (TAU / 6.0), TAU)
		var r := 44.0 if i % 2 == 0 else 66.0
		var cp := Vector3(sc_top.x + cos(a) * r, y, sc_top.y + sin(a) * r)
		cols.append(cp)
		if i % 2 == 0:
			pieces.append(_piece_v(PROC_CAGE, cp + Vector3(0.0, -24.0, 0.0), Vector3(0.0, _yaw_radial(a), 0.0), Vector3(1.1, 2.8, 1.1)))
			_truss_between(pieces, _wall_point(shell, a, y - 10.0, -10.0), cp + Vector3(0.0, -10.0, 0.0), 0.95)
			_truss_between(pieces, cp + Vector3(0.0, -10.0, 0.0), sc_hi, 0.95)
			_truss_between(pieces, cp + Vector3(0.0, -40.0, 0.0), sc_lo, 0.95)
		else:
			_box_between(pieces, cp + Vector3(0.0, -72.0, 0.0), cp + Vector3(0.0, 14.0, 0.0), 5.6, 5.6)

	_truss_between(pieces, entry + Vector3(0.0, -1.5, 0.0), cols[0] + Vector3(0.0, -1.5, 0.0), 1.2)
	for i in 6:
		var c_a := cols[i] + Vector3(0.0, -float(i) * 10.0, 0.0)
		var c_b := cols[(i + 2) % 6] + Vector3(0.0, -float(i) * 10.0 - 12.0, 0.0)
		_truss_between(pieces, c_a, c_b, 1.1)
		pieces.append(_piece_v(SPIRES[i % 2], c_a.lerp(c_b, 0.5) + Vector3(0.0, -1.5, 0.0), Vector3(0.45, float(i), 0.25), Vector3(1.8, 2.6, 1.8)))
		if i % 2 == 1:
			var wall_tether := _wall_point(shell, fposmod(angle + float(i) * (TAU / 6.0), TAU), c_a.y, -8.0)
			_truss_between(pieces, wall_tether, c_a, 1.15)
			bonus_spots.append(cols[i] + Vector3(0.0, -float(i) * 10.0 + 2.0, 0.0))

	return entry + Vector3(0.0, 0.8, 0.0)

func _hero_dunes_cascade(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE GREAT ASH CASCADE (ash_dunes hero): four sweeping carved sandstone ziggurat sand terraces,
	# desert camp tents, weathered deco kiln, and warm golden desert lantern!
	# In donut/ring mode, terraces zig-zag back and forth between the OUTER cliff and INNER sandstone monolith!
	var in_ring := _core_radius(shell, angle, y) > 0.5
	var first_pt := Vector3.ZERO
	var prev_pt := Vector3.ZERO
	for i in 4:
		var a := fposmod(angle + (float(i) - 1.5) * (0.52 if in_ring else 0.62), TAU)
		var sy := y - float(i) * 14.0
		var on_core := in_ring and (i % 2 == 1) and _core_radius(shell, a, sy) >= 14.0
		var pt := _core_point(shell, a, sy, 24.0) if on_core else _wall_point(shell, a, sy, 38.0 if in_ring else (44.0 + (14.0 if i % 2 == 1 else 0.0)))
		var root := _core_point(shell, a, sy, -10.0) if on_core else _wall_point(shell, a, sy, -14.0)
		_box_between(pieces, root + Vector3(0.0, -3.8, 0.0), pt + Vector3(0.0, -3.8, 0.0), 24.0, 7.0)
		_sand_terrace(pieces, rng, pt, _yaw_radial(a + (PI if on_core else 0.0)), 3.1, 2.8, true, true)
		if i == 0:
			first_pt = pt
			pieces.append(_piece_v(TENT, pt + Vector3(cos(a + 1.1) * 9.0, 0.1, sin(a + 1.1) * 9.0), Vector3(0.0, _yaw_radial(a), 0.0), Vector3(1.8, 1.6, 1.8)))
			_grounded_brazier(pieces, pt + Vector3(cos(a - 0.9) * 8.0, 0.3, sin(a - 0.9) * 8.0), _yaw_radial(a), "ash_dunes", 2.4, 22.0)
		else:
			_viaduct_span(pieces, rng, prev_pt + Vector3(0.0, -0.5, 0.0), pt + Vector3(0.0, -0.5, 0.0), 15.0, 5.6, false, 0.04)
			if i == 2:
				pieces.append(_piece_v(PROC_OBELISK, pt + Vector3(cos(a - 1.1) * 12.0, 2.0, sin(a - 1.1) * 12.0), Vector3(0.18, _yaw_radial(a), -0.10), Vector3(1.3, 1.45, 1.3)))
			bonus_spots.append(pt + Vector3(0.0, 0.8, 0.0))
		prev_pt = pt
	return first_pt + Vector3(0.0, 0.8, 0.0)

func _hero_idol_sand_basin(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE SUNKEN IDOL BASIN (buried_sand_shrine hero):
	# Monumental 3-tier carved sandstone ziggurat sand bowl ringed by 8 petrified climbers,
	# 4 flanking desert obelisks, and warm ochre-gold shrine brazier light!
	var center := _center_pt(shell, y)
	pieces.append(_piece_v(PROC_ZIGGURAT, center + Vector3(0.0, -1.2, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.9, 1.7, 2.9)))
	_monumental_plaza(pieces, rng, center + Vector3(0.0, -12.5, 0.0), _yaw_radial(angle), 4.0, 1, true)
	_sand_terrace(pieces, rng, center + Vector3(0.0, 0.35, 0.0), _yaw_radial(angle), 3.8, 3.8, false, false)
	_grounded_brazier(pieces, center + Vector3(cos(angle + 0.5) * 9.5, 0.45, sin(angle + 0.5) * 9.5), _yaw_radial(angle), "buried_sand_shrine", 2.6, 24.0)

	for i in 8:
		var a := fposmod(angle + float(i) * (TAU / 8.0), TAU)
		var pt := center + Vector3(cos(a) * 13.5, 0.28, sin(a) * 13.5)
		pieces.append(_piece_v(CORPSES_STANDING[i % CORPSES_STANDING.size()], pt, Vector3(0.0, _yaw_radial(a + PI), 0.0), Vector3(1.28, 1.28, 1.28)))
		var bush_pt := center + Vector3(cos(a + 0.22) * 16.0, 0.28, sin(a + 0.22) * 16.0)
		pieces.append(_piece_v(SHRUB_MESH, bush_pt, Vector3(0.0, a, 0.0), Vector3(1.5, 1.35, 1.5)))
	pieces.append(_piece_v(CORPSES_FALLEN[0], center + Vector3(0.0, 0.32, 0.0), Vector3(0.0, angle, 0.0), Vector3(1.22, 1.22, 1.22)))

	for i in 4:
		var ca := fposmod(angle + float(i) * (PI * 0.5), TAU)
		var wall_deck := _wall_abutment(pieces, shell, rng, ca, y + 6.0, 28.0, 1.15, false, true)
		_viaduct_span(pieces, rng, wall_deck, center + Vector3(cos(ca) * 18.0, 0.0, sin(ca) * 18.0), 16.0, 6.0, true, 0.0)
		_sand_terrace(pieces, rng, wall_deck + Vector3(0.0, 0.25, 0.0), _yaw_radial(ca), 2.2, 2.2, true, true)
		var ob_a := fposmod(ca + PI * 0.25, TAU)
		pieces.append(_piece_v(PROC_OBELISK, center + Vector3(cos(ob_a) * 16.5, 2.5, sin(ob_a) * 16.5), Vector3(0.0, _yaw_radial(ob_a), 0.0), Vector3(1.3, 1.55, 1.3)))
		bonus_spots.append(wall_deck + Vector3(0.0, 0.8, 0.0))

	return center + Vector3(0.0, 0.9, 0.0)

func _hero_annular_archway(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# TWIN-RIM CANYON HERO: THE RING-SPANNING TWIN VIADUCT!
	# Two colossal ribbed-vault stone causeways locking the center spike directly into opposite outer cliffs,
	# joined around the ring by an elevated flanking catwalk & glowing iron cage lantern!
	var entry := Vector3.ZERO
	for i in 2:
		var a := fposmod(angle + float(i) * PI, TAU)
		var c_deck := _core_abutment(pieces, shell, rng, a, y - float(i) * 8.0, 26.0, 1.25, true)
		var w_deck := _wall_abutment(pieces, shell, rng, a, y - float(i) * 8.0, 32.0, 1.25, false, true)
		var mid := c_deck.lerp(w_deck, 0.5)
		_viaduct_span(pieces, rng, c_deck + Vector3(0.0, -1.6, 0.0), w_deck + Vector3(0.0, -1.6, 0.0), 17.5, 6.8, true, 0.0)
		_vault_arch(pieces, mid, _yaw_radial(a), 18.5, 1.28)
		_monumental_plaza(pieces, rng, mid + Vector3(0.0, 0.3, 0.0), _yaw_radial(a), 3.0, 1, true)
		if i == 0:
			entry = mid
			_grounded_brazier(pieces, mid + Vector3(-sin(a) * 6.0, 0.4, cos(a) * 6.0), _yaw_radial(a), "twin_rim_canyon", 2.6, 26.0)
		else:
			var cage := _piece_v(PROC_CAGE, mid + Vector3(0.0, -11.0, 0.0), Vector3(0.0, _yaw_radial(a), 0.0), Vector3(1.5, 1.15, 1.5))
			_with_light(cage, _biome_light_color("twin_rim_canyon"), 2.4, 24.0)
			pieces.append(cage)
			_truss_between(pieces, mid + Vector3(0.0, -3.5, 0.0), mid + Vector3(0.0, -10.0, 0.0), 0.9)
		bonus_spots.append(c_deck + Vector3(0.0, 0.8, 0.0))
		bonus_spots.append(w_deck + Vector3(0.0, 0.8, 0.0))
	return entry + Vector3(0.0, 0.9, 0.0)

func _hero_spindle_belt(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# SPINDLE CATWALKS HERO: THE IRON COLLAR BELT!
	# Half-ring timber & iron truss gallery strapping 180 degrees around the waist of the center spike,
	# tethered back to the outer cavern walls by three massive radial iron truss spokes!
	var pts: Array[Vector3] = []
	for i in 5:
		var a := fposmod(angle - 1.2 + float(i) * 0.6, TAU)
		var sy := y - float(i) * 4.5
		var p := _core_abutment(pieces, shell, rng, a, sy, 22.0, 1.0, true)
		pts.append(p)
		if i > 0:
			_catwalk_between(pieces, pts[i - 1] + Vector3(0.0, 0.22, 0.0), p + Vector3(0.0, 0.22, 0.0), 1.85)
		if i % 2 == 0:
			var w_deck := _wall_abutment(pieces, shell, rng, a, sy - 6.0, 26.0, 1.1, false, true)
			_truss_between(pieces, p + Vector3(0.0, -1.2, 0.0), w_deck + Vector3(0.0, -1.2, 0.0), 1.35)
			bonus_spots.append(w_deck + Vector3(0.0, 0.7, 0.0))
	_grounded_brazier(pieces, pts[2] + Vector3(0.0, 0.35, 0.0), _yaw_radial(angle + PI), "spindle_catwalks", 2.6, 26.0)
	return pts[2] + Vector3(0.0, 0.8, 0.0)

func _hero_halo_sanctum(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# HALO CLOISTER HERO: THE HALO BRIDGE SANCTUM!
	# Carved 3-tier sanctuary wedged squarely between the inner spike cliff and the outer cavern wall,
	# crowned by twin gothic ribbed vaults and ringed by petrified climbers!
	var c_deck := _core_abutment(pieces, shell, rng, angle, y, 24.0, 1.25, true)
	var w_deck := _wall_abutment(pieces, shell, rng, angle, y, 30.0, 1.25, false, true)
	var mid := c_deck.lerp(w_deck, 0.5)
	_viaduct_span(pieces, rng, c_deck + Vector3(0.0, -1.8, 0.0), w_deck + Vector3(0.0, -1.8, 0.0), 20.0, 7.2, true, 0.0)
	pieces.append(_piece_v(PROC_ZIGGURAT, mid + Vector3(0.0, -1.0, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.2, 1.45, 2.2)))
	_vault_arch(pieces, c_deck.lerp(mid, 0.5), _yaw_radial(angle), 18.0, 1.25)
	_vault_arch(pieces, w_deck.lerp(mid, 0.5), _yaw_radial(angle), 18.0, 1.25)
	_grounded_brazier(pieces, mid + Vector3(-sin(angle) * 7.5, 0.45, cos(angle) * 7.5), _yaw_radial(angle), "obelisk_cloister_ring", 2.7, 26.0)
	for i in 4:
		var ia := angle + float(i) * (PI * 0.5) + 0.4
		pieces.append(_piece_v(CORPSES_STANDING[i % CORPSES_STANDING.size()], mid + Vector3(cos(ia) * 9.0, 0.3, sin(ia) * 9.0), Vector3(0.0, _yaw_radial(ia + PI), 0.0), Vector3(1.22, 1.22, 1.22)))
	# Flanking inner-cliff colonnade wings extending left & right around the center spike.
	for side_s in [-1.0, 1.0]:
		var wa := fposmod(angle + float(side_s) * 0.65, TAU)
		var wing := _core_abutment(pieces, shell, rng, wa, y - 10.0, 22.0, 1.1, true)
		_viaduct_span(pieces, rng, mid + Vector3(0.0, -1.6, 0.0), wing + Vector3(0.0, -1.6, 0.0), 13.0, 5.4, false, 0.0)
		bonus_spots.append(wing + Vector3(0.0, 0.7, 0.0))
	bonus_spots.append(w_deck + Vector3(0.0, 0.8, 0.0))
	return mid + Vector3(0.0, 0.9, 0.0)

func _hero_turnaround_basin(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE SWITCHBACK PIVOT CHAMBER (glacier_slide hero — Sketch 2 turnaround landmark!):
	# Grand twin-gated turnaround viaduct spanning straight across the vertical elbow where the upper
	# diagonal sliding floor & overhanging roof SWAP SIDES for the reversed lower diagonal slope!
	var opp := fposmod(angle + PI, TAU)
	var deck_a := _wall_abutment(pieces, shell, rng, angle, y, clampf(_wall_radius(shell, angle, y) * 0.28, 22.0, 38.0), 1.2, false, true)
	var deck_b := _wall_abutment(pieces, shell, rng, opp, y - 4.0, clampf(_wall_radius(shell, opp, y - 4.0) * 0.28, 22.0, 38.0), 1.2, false, true)
	var mid := deck_a.lerp(deck_b, 0.5)
	_viaduct_span(pieces, rng, deck_a, deck_b, 20.0, 6.8, true, 0.0)
	_monumental_plaza(pieces, rng, mid + Vector3(0.0, 0.4, 0.0), _yaw_radial(angle), 2.9, 1, true)
	_vault_arch(pieces, deck_a.lerp(mid, 0.45), _yaw_radial(angle), 18.0, 1.25)
	_vault_arch(pieces, deck_b.lerp(mid, 0.45), _yaw_radial(opp), 18.0, 1.25)
	_grounded_brazier(pieces, mid + Vector3(-sin(angle) * 7.5, 0.4, cos(angle) * 7.5), _yaw_radial(angle), "glacier_slide", 2.7, 26.0)
	# Twin opposing launch chutes exiting both sides of the pivot into the reversed lower slant!
	var lower_a := _wall_point(shell, angle, y - 34.0, clampf(_wall_radius(shell, angle, y - 34.0) * 0.22, 18.0, 30.0))
	var lower_b := _wall_point(shell, opp, y - 34.0, clampf(_wall_radius(shell, opp, y - 34.0) * 0.22, 18.0, 30.0))
	_box_between(pieces, _wall_point(shell, angle, y - 36.4, -15.0), lower_a + Vector3(0.0, -2.4, 0.0), 15.0, 4.8)
	_box_between(pieces, _wall_point(shell, opp, y - 36.4, -15.0), lower_b + Vector3(0.0, -2.4, 0.0), 15.0, 4.8)
	_fluted_chute_between(pieces, deck_a + Vector3(0.0, -0.6, 0.0), lower_a + Vector3(0.0, -0.4, 0.0), 1.45)
	_fluted_chute_between(pieces, deck_b + Vector3(0.0, -0.6, 0.0), lower_b + Vector3(0.0, -0.4, 0.0), 1.45)
	bonus_spots.append(deck_a + Vector3(0.0, 0.7, 0.0))
	bonus_spots.append(deck_b + Vector3(0.0, 0.7, 0.0))
	return mid + Vector3(0.0, 0.9, 0.0)

func _hero_helix_spire_bridge(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE SPIRAL LOCK VIADUCT (corkscrew_descent hero):
	# Sweeping arched bridge spanning between the outer overhanging helical cliff and the inner spiral slide,
	# crowned with a glowing iron lantern cage & twin flanking spiral balconies!
	var dr := _shell_drift_at(shell, y)
	var roof_a := atan2(dr.y, dr.x) if dr.length() > 0.10 else angle
	var floor_a := fposmod(roof_a + PI, TAU)
	var outer_d := _wall_abutment(pieces, shell, rng, roof_a, y, clampf(_wall_radius(shell, roof_a, y) * 0.28, 22.0, 38.0), 1.25, true, true)
	var inner_d := _wall_abutment(pieces, shell, rng, floor_a, y - 10.0, clampf(_wall_radius(shell, floor_a, y - 10.0) * 0.26, 20.0, 34.0), 1.15, false, true)
	var mid := outer_d.lerp(inner_d, 0.5)
	_viaduct_span(pieces, rng, outer_d, inner_d, 18.0, 6.4, true, 0.0)
	_monumental_plaza(pieces, rng, mid + Vector3(0.0, 0.35, 0.0), _yaw_radial(roof_a), 2.6, 1, true)
	_vault_arch(pieces, mid, _yaw_radial(roof_a), 17.5, 1.2)
	var cage := _piece_v(PROC_CAGE, mid + Vector3(0.0, 14.0, 0.0), Vector3(0.0, _yaw_radial(roof_a), 0.0), Vector3(1.5, 1.35, 1.5))
	_with_light(cage, _biome_light_color("corkscrew_descent"), 2.7, 26.0)
	pieces.append(cage)
	_truss_between(pieces, outer_d + Vector3(0.0, 2.0, 0.0), mid + Vector3(0.0, 14.0, 0.0), 0.9)
	_truss_between(pieces, inner_d + Vector3(0.0, 2.0, 0.0), mid + Vector3(0.0, 14.0, 0.0), 0.9)
	# Sweeping outer-curve timber balcony wings following the helix above and below the bridge!
	for side_s in [-1.0, 1.0]:
		var wa := fposmod(roof_a + float(side_s) * 0.62, TAU)
		var wy := y - 14.0 * maxf(0.0, side_s)
		_balcony_at(pieces, _wall_point(shell, wa, wy, -6.0), Vector3(-cos(wa), 0.0, -sin(wa)), 1.9, 1.4)
	bonus_spots.append(outer_d + Vector3(0.0, 0.7, 0.0))
	bonus_spots.append(inner_d + Vector3(0.0, 0.7, 0.0))
	return mid + Vector3(0.0, 0.9, 0.0)

func _hero_hanging_gallery(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE HANGING ROOF GALLERY (overhang_traverse hero):
	# Monumental 2-tier iron-truss & timber cantilevered gallery jutting horizontally out from the
	# overhanging ceiling wall, facing twin plunging fluted express chutes down the opposing sliding floor!
	var dr := _shell_drift_at(shell, y)
	var roof_a := atan2(dr.y, dr.x) if dr.length() > 0.10 else angle
	var floor_a := fposmod(roof_a + PI, TAU)
	var wr_r := _wall_radius(shell, roof_a, y)
	var wr_f := _wall_radius(shell, floor_a, y)

	var gal_hi := _wall_point(shell, roof_a, y, clampf(wr_r * 0.34, 26.0, 46.0))
	_box_between(pieces, _wall_point(shell, roof_a, y - 3.2, -16.0), gal_hi + Vector3(0.0, -3.2, 0.0), 22.0, 6.4)
	_monumental_plaza(pieces, rng, gal_hi + Vector3(0.0, 0.3, 0.0), _yaw_radial(roof_a), 2.4, 1, true)
	_grounded_brazier(pieces, gal_hi + Vector3(-sin(roof_a) * 6.5, 0.4, cos(roof_a) * 6.5), _yaw_radial(roof_a), "overhang_traverse", 2.7, 26.0)
	var gal_lo := _wall_point(shell, roof_a, y - 22.0, clampf(wr_r * 0.30, 24.0, 42.0))
	_box_between(pieces, _wall_point(shell, roof_a, y - 24.8, -16.0), gal_lo + Vector3(0.0, -2.8, 0.0), 19.0, 5.6)
	for side_s in [-1.0, 1.0]:
		var sa := fposmod(roof_a + float(side_s) * 0.42, TAU)
		var wing := _wall_point(shell, sa, y - 10.0, clampf(wr_r * 0.28, 22.0, 38.0))
		_balcony_at(pieces, _wall_point(shell, sa, y - 10.0, -6.0), Vector3(-cos(sa), 0.0, -sin(sa)), 1.9, 1.45)
		_catwalk_between(pieces, gal_hi + Vector3(0.0, 0.15, 0.0), wing + Vector3(0.0, 0.15, 0.0), 1.65)
		_truss_between(pieces, wing + Vector3(0.0, -1.5, 0.0), gal_lo + Vector3(0.0, -1.5, 0.0), 1.05)

	# Opposing twin fluted chutes & braking terrace hugging the inclined floor wall!
	var fl_hi := _wall_point(shell, floor_a, y - 6.0, clampf(wr_f * 0.24, 20.0, 34.0))
	var fl_lo := _wall_point(shell, floor_a, y - 34.0, clampf(wr_f * 0.22, 18.0, 30.0))
	_box_between(pieces, _wall_point(shell, floor_a, y - 8.6, -16.0), fl_hi + Vector3(0.0, -2.6, 0.0), 20.0, 5.2)
	_box_between(pieces, _wall_point(shell, floor_a, y - 36.6, -16.0), fl_lo + Vector3(0.0, -2.6, 0.0), 20.0, 5.2)
	var tang := Vector3(-sin(floor_a), 0.0, cos(floor_a)) * 6.5
	_fluted_chute_between(pieces, fl_hi + tang + Vector3(0.0, -0.5, 0.0), fl_lo + tang + Vector3(0.0, -0.5, 0.0), 1.4)
	_fluted_chute_between(pieces, fl_hi - tang + Vector3(0.0, -0.5, 0.0), fl_lo - tang + Vector3(0.0, -0.5, 0.0), 1.4)
	_truss_between(pieces, gal_lo + Vector3(0.0, -1.2, 0.0), fl_lo + Vector3(0.0, -1.2, 0.0), 1.1)

	bonus_spots.append(fl_hi + Vector3(0.0, 0.7, 0.0))
	bonus_spots.append(gal_lo + Vector3(0.0, 0.7, 0.0))
	return gal_hi + Vector3(0.0, 0.9, 0.0)

func _hero_vaulted_shaft(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE VAULTED HALLWAY & CHIMNEY (hallway_chimney hero):
	# Grand Gothic ribbed-vault chamber with framed Door portals, recessed alcoves, and warm hearth light!
	var sc := _shell_center(shell, y)
	var center := Vector3(sc.x + cos(angle) * 18.0, y, sc.y + sin(angle) * 18.0)
	var half_w := 22.0
	pieces.append(_piece_v(CHAMBER, center + Vector3(0.0, -7.2, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(1.9, 1.9, 1.9)))
	pieces.append(_piece_v(TALL_CUBE, center + Vector3(0.0, -12.8, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(32.0, 3.6, 32.0)))
	pieces.append(_piece_v(CORPSES_STANDING[0], center + Vector3(cos(angle) * 13.0, -0.05, sin(angle) * 13.0), Vector3(0.0, _yaw_radial(angle + PI), 0.0), Vector3(1.15, 1.15, 1.15)))
	_grounded_brazier(pieces, center + Vector3(cos(angle - 0.6) * 15.0, 0.2, sin(angle - 0.6) * 15.0), _yaw_radial(angle), "hallway_chimney", 2.4, 22.0)

	for side in 4:
		var sa := angle + float(side) * (PI * 0.5)
		var norm := Vector3(cos(sa), 0.0, sin(sa))
		var tang := Vector3(-sin(sa), 0.0, cos(sa))
		var edge := center + norm * 16.0
		_box_between(pieces, edge - tang * 22.0 + Vector3(0.0, -2.5, 0.0), edge + tang * 22.0 + Vector3(0.0, -2.5, 0.0), 12.0, 5.0)
		var wall_pt := center + norm * (half_w + 3.0)
		_box_between(pieces, wall_pt + Vector3(0.0, -56.0, 0.0), wall_pt + Vector3(0.0, 18.0, 0.0), half_w * 2.2, 5.5)
		_vault_arch(pieces, center + norm * (half_w - 0.8), _yaw_radial(sa), half_w * 1.2, 1.18)
		var ly := y - 10.0 - float(side) * 10.5
		var la := center + norm * 15.0 - tang * 11.0
		var lb := center + norm * 15.0 + tang * 11.0
		_box_between(pieces, Vector3(la.x, ly, la.z), Vector3(lb.x, ly, lb.z), 3.8, 2.6)

	var hall_out := _wall_point(shell, angle, y, minf(16.0, _wall_radius(shell, angle, y) * 0.16))
	_box_between(pieces, center + Vector3(cos(angle) * 18.0, -2.5, sin(angle) * 18.0), _wall_point(shell, angle, y, -10.0) + Vector3(0.0, -2.5, 0.0), 16.0, 5.0)
	pieces.append(_piece_v(DOOR, center + Vector3(cos(angle) * 20.0, 0.0, sin(angle) * 20.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(3.6, 3.8, 4.0)))
	bonus_spots.append(hall_out + Vector3(0.0, 0.6, 0.0))
	return center + Vector3(cos(angle) * 15.0, 0.6, sin(angle) * 15.0)

func _hero_switchback_keep(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE DOUBLE-HELIX STAIRWELL KEEP (stairwell_gauntlet hero):
	# Turreted fortress keep wrapped by 4 full quarter-turn masonry spiral stair flights + Gothic arches!
	var core := _center_pt(shell, y)
	_box_between(pieces, core + Vector3(0.0, -64.0, 0.0), core + Vector3(0.0, 10.0, 0.0), 22.0, 22.0)
	pieces.append(_piece_v(TOWER_02, core + Vector3(0.0, 9.5, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(5.2, 4.0, 5.2)))
	var entry := Vector3(core.x + cos(angle) * 26.0, y, core.z + sin(angle) * 26.0)
	_grounded_brazier(pieces, entry + Vector3(-sin(angle) * 5.0, 0.3, cos(angle) * 5.0), _yaw_radial(angle), "stairwell_gauntlet", 2.5, 22.0)
	for i in 4:
		var a := fposmod(angle + float(i) * (PI * 0.5), TAU)
		var sy := y - float(i) * 13.0
		var p_a := Vector3(core.x + cos(a) * 27.0, sy, core.z + sin(a) * 27.0)
		pieces.append(_piece_v(PROC_STAIR, Vector3(core.x, sy + 0.2, core.z), Vector3(0.0, -a, 0.0), Vector3(3.45, 1.24, 3.45)))
		_vault_arch(pieces, p_a, _yaw_tangent(a), 13.5, 1.1)
		if i % 2 == 0:
			var w_pt := _wall_point(shell, a, sy, 22.0)
			_catwalk_between(pieces, p_a, _wall_point(shell, a, sy, -8.0), 2.35)
			bonus_spots.append(w_pt + Vector3(0.0, 0.6, 0.0))
	return entry + Vector3(0.0, 0.8, 0.0)

func _hero_triple_funnel(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, angle: float, y: float, bonus_spots: Array[Vector3]) -> Vector3:
	# THE TRIPLE EXPRESS FUNNEL (chute_funnel hero):
	# Three huge converging ribbed iron fluted chutes plunging into a copper-lit central iron cage ring!
	var center := _center_pt(shell, y - 22.0)
	_monumental_plaza(pieces, rng, center + Vector3(0.0, 0.2, 0.0), _yaw_radial(angle), 2.8, 1, true)
	var ring := _piece_v(PROC_CAGE, center + Vector3(0.0, 8.5, 0.0), Vector3(0.0, _yaw_radial(angle), 0.0), Vector3(2.2, 1.2, 2.2))
	_with_light(ring, _biome_light_color("chute_funnel"), 2.8, 26.0)
	pieces.append(ring)
	var entry := Vector3.ZERO
	for i in 3:
		var a := fposmod(angle + float(i) * (TAU / 3.0), TAU)
		var top_w := _wall_point(shell, a, y + 8.0, 18.0)
		_box_between(pieces, _wall_point(shell, a, y + 8.0, -12.0) + Vector3(0.0, -3.0, 0.0), top_w + Vector3(0.0, -3.0, 0.0), 16.0, 5.6)
		_fluted_chute_between(pieces, top_w + Vector3(0.0, -1.2, 0.0), center + Vector3(cos(a) * 16.0, 0.5, sin(a) * 16.0), 1.5)
		_truss_between(pieces, center + Vector3(cos(a) * 12.0, -0.5, sin(a) * 12.0), center + Vector3(cos(a) * 12.0, 9.5, sin(a) * 12.0), 0.85)
		if i == 0:
			entry = top_w
		else:
			bonus_spots.append(top_w + Vector3(0.0, 0.6, 0.0))
	bonus_spots.append(center + Vector3(0.0, 0.8, 0.0))
	return entry + Vector3(0.0, 0.8, 0.0)

# --- Biome-aware daisy-chain descent connector ---

func _daisy_chain_biome(pieces: Array, shell: Dictionary, rng: RandomNumberGenerator, biome: String, zone_axis: float, from_stand: Vector3, to_stand: Vector3, from_angle: float, to_angle: float, bay: int, bonus_spots: Array[Vector3]) -> void:
	var bspec: Dictionary = BIOME_SPECS.get(biome, BIOME_SPECS["sanctum_cloister"])
	var chaos: float = float(bspec["chaos"])
	var mid_y := (from_stand.y + to_stand.y) * 0.5
	var mid_angle := fposmod(from_angle + _angle_diff(from_angle, to_angle) * 0.5, TAU)

	if biome in ["hallway_chimney", "stairwell_gauntlet"]:
		_catwalk_between(pieces, from_stand + Vector3(0.0, -1.0, 0.0), to_stand + Vector3(0.0, -1.0, 0.0), 1.25)
		return

	# Any biome running inside a donut/ring cavern (exclusive decentral OR retrofitted ring_ok!) routes
	# strictly around the open annular canyon between the INNER center spike and OUTER cavern wall!
	if biome in DECENTRAL_BIOMES or not _core_at_y(shell, mid_y).is_empty():
		var use_inner := (bay % 2 == 1) and _core_radius(shell, mid_angle, mid_y) >= 16.0
		var ring_mid := _core_abutment(pieces, shell, rng, mid_angle, mid_y, 22.0, 0.95, biome in ["obelisk_cloister_ring", "balcony_chasm"]) if use_inner else _wall_abutment(pieces, shell, rng, mid_angle, mid_y, 28.0, 0.98, biome == "balcony_chasm", biome in ["obelisk_cloister_ring", "balcony_chasm"])
		bonus_spots.append(ring_mid + Vector3(0.0, 0.6, 0.0))
		if biome in ["spindle_catwalks", "balcony_chasm", "cantilever_shelves"]:
			_catwalk_between(pieces, from_stand + Vector3(0.0, -0.4, 0.0), ring_mid + Vector3(0.0, -0.4, 0.0), 1.55)
			_truss_between(pieces, ring_mid + Vector3(0.0, -1.2, 0.0), to_stand + Vector3(0.0, -1.2, 0.0), 1.05)
		elif biome in ["bar_spike_abyss", "void_chasm"]:
			_truss_between(pieces, from_stand + Vector3(0.0, -1.3, 0.0), ring_mid + Vector3(0.0, -1.3, 0.0), 1.05)
			_truss_between(pieces, ring_mid + Vector3(0.0, -1.3, 0.0), to_stand + Vector3(0.0, -1.3, 0.0), 1.0)
		else:
			_viaduct_span(pieces, rng, from_stand + Vector3(0.0, -1.8, 0.0), ring_mid + Vector3(0.0, -1.8, 0.0), 12.5, 5.0, false, chaos * 0.4)
			_viaduct_span(pieces, rng, ring_mid + Vector3(0.0, -1.8, 0.0), to_stand + Vector3(0.0, -1.8, 0.0), 12.5, 5.0, false, chaos * 0.4)
		# Opposite-side annular bridge keeps both halves of the 360-degree ring traversable!
		if bay % 2 == 0:
			var opp_a := fposmod(mid_angle + PI, TAU)
			if _core_radius(shell, opp_a, mid_y - 6.0) >= 16.0:
				var opp_c := _core_abutment(pieces, shell, rng, opp_a, mid_y - 6.0, 20.0, 0.9, false)
				var opp_w := _wall_abutment(pieces, shell, rng, opp_a, mid_y - 12.0, 24.0, 0.9, false, false)
				_catwalk_between(pieces, opp_c + Vector3(0.0, 0.15, 0.0), opp_w + Vector3(0.0, 0.15, 0.0), 1.4)
				bonus_spots.append(opp_w + Vector3(0.0, 0.6, 0.0))
		return

	# Dedicated dual-route daisy-chain whenever the shaft is actively slanting (diagonal, switchback, or helix):
	# places a clean horizontal climbable roof shelf AND an opposing floor catch ledge so BOTH routes stay connected!
	var mid_drift := _shell_drift_at(shell, mid_y)
	if biome in SLANT_BIOMES or mid_drift.length() > 0.14:
		var roof_a := atan2(mid_drift.y, mid_drift.x) if mid_drift.length() > 0.10 else zone_axis
		var floor_a := fposmod(roof_a + PI, TAU)
		var wr_r := _wall_radius(shell, roof_a, mid_y)
		var wr_f := _wall_radius(shell, floor_a, mid_y)
		var roof_mid := _wall_point(shell, roof_a, mid_y, clampf(wr_r * 0.25, 20.0, 36.0))
		var floor_mid := _wall_point(shell, floor_a, mid_y - 4.0, clampf(wr_f * 0.22, 18.0, 30.0))
		_box_between(pieces, _wall_point(shell, roof_a, mid_y - 2.6, -15.0), roof_mid + Vector3(0.0, -2.6, 0.0), 15.0, 5.0)
		_box_between(pieces, _wall_point(shell, floor_a, mid_y - 6.6, -15.0), floor_mid + Vector3(0.0, -2.6, 0.0), 15.0, 5.0)
		var near_mid := roof_mid if from_stand.distance_squared_to(roof_mid) <= from_stand.distance_squared_to(floor_mid) else floor_mid
		var other_mid := floor_mid if near_mid == roof_mid else roof_mid
		if biome in ["corkscrew_descent", "balcony_chasm", "cantilever_shelves"]:
			_catwalk_between(pieces, from_stand + Vector3(0.0, -0.4, 0.0), near_mid + Vector3(0.0, -0.4, 0.0), 1.55)
			_truss_between(pieces, near_mid + Vector3(0.0, -1.2, 0.0), to_stand + Vector3(0.0, -1.2, 0.0), 1.05)
		else:
			_fluted_chute_between(pieces, from_stand + Vector3(0.0, -1.2, 0.0), near_mid + Vector3(0.0, -0.8, 0.0), 1.3)
			_viaduct_span(pieces, rng, near_mid + Vector3(0.0, -1.6, 0.0), to_stand + Vector3(0.0, -1.6, 0.0), 13.0, 5.0, false, chaos * 0.35)
		bonus_spots.append(other_mid + Vector3(0.0, 0.6, 0.0))
		return

	var mid_anchor: Vector3
	if biome == "central_monolith":
		var sc_m := _shell_center(shell, mid_y)
		var core_offset := Vector3(sc_m.x + cos(zone_axis) * 24.0, 0.0, sc_m.y + sin(zone_axis) * 24.0)
		mid_anchor = core_offset + Vector3(cos(mid_angle) * 32.0, mid_y, sin(mid_angle) * 32.0)
		_monumental_plaza(pieces, rng, mid_anchor + Vector3(0.0, 0.2, 0.0), _yaw_radial(mid_angle), 2.3, 1)
	elif biome == "bar_spike_abyss":
		# Riveted iron trusses linking narrow wall perches so the pit stays stark and industrial!
		mid_anchor = _wall_point(shell, mid_angle, mid_y, 20.0)
		_box_between(pieces, _wall_point(shell, mid_angle, mid_y, -12.0) + Vector3(0.0, -2.4, 0.0), mid_anchor + Vector3(0.0, -2.4, 0.0), 10.0, 4.4)
		_truss_between(pieces, from_stand + Vector3(0.0, -1.5, 0.0), mid_anchor + Vector3(0.0, -1.5, 0.0), 1.05)
		_truss_between(pieces, mid_anchor + Vector3(0.0, -1.5, 0.0), to_stand + Vector3(0.0, -1.5, 0.0), 0.95)
		bonus_spots.append(mid_anchor + Vector3(0.0, 0.5, 0.0))
		return
	elif biome in ["outer_abyss", "void_chasm", "cantilever_shelves", "balcony_chasm", "chute_funnel"]:
		mid_anchor = _wall_abutment(pieces, shell, rng, mid_angle, mid_y, rng.randf_range(24.0, 38.0), 0.95, biome == "balcony_chasm", biome == "balcony_chasm")
	else:
		mid_anchor = _wall_abutment(pieces, shell, rng, mid_angle, mid_y, rng.randf_range(32.0, 48.0), 1.0, false, biome in ["sanctum_cloister", "split_canyon", "sunken_warren"])

	bonus_spots.append(mid_anchor + Vector3(0.0, 0.5, 0.0))

	var dir_from := Vector3(mid_anchor.x - from_stand.x, 0.0, mid_anchor.z - from_stand.z)
	var from_rim := from_stand + (dir_from.normalized() * minf(14.0, dir_from.length() * 0.35) if dir_from.length() > 1.0 else Vector3.ZERO) + Vector3(0.0, -2.6, 0.0)
	var dir_to := Vector3(mid_anchor.x - to_stand.x, 0.0, mid_anchor.z - to_stand.z)
	var to_rim := to_stand + (dir_to.normalized() * minf(14.0, dir_to.length() * 0.35) if dir_to.length() > 1.0 else Vector3.ZERO) + Vector3(0.0, -2.6, 0.0)
	var mid_rim := mid_anchor + Vector3(0.0, -2.2, 0.0)

	if biome == "void_chasm":
		_truss_between(pieces, from_rim, mid_rim, 1.05)
		_pipe_between(pieces, mid_rim + Vector3(0.0, -0.5, 0.0), to_rim + Vector3(0.0, -0.5, 0.0), 3.1)
	elif biome == "chute_funnel":
		_fluted_chute_between(pieces, from_rim, mid_rim, 1.3)
		_fluted_chute_between(pieces, mid_rim, to_rim, 1.3)
	elif biome == "balcony_chasm":
		_catwalk_between(pieces, from_rim + Vector3(0.0, 1.6, 0.0), mid_rim + Vector3(0.0, 1.6, 0.0), 1.65)
		_catwalk_between(pieces, mid_rim + Vector3(0.0, 1.6, 0.0), to_rim + Vector3(0.0, 1.6, 0.0), 1.65)
	elif biome == "cantilever_shelves":
		_catwalk_between(pieces, from_rim + Vector3(0.0, 1.4, 0.0), mid_rim + Vector3(0.0, 1.4, 0.0), 1.85)
		_viaduct_span(pieces, rng, mid_rim, to_rim, 13.0, 5.2, false, chaos * 0.4)
	elif biome == "spire_chasm" or (biome != "sanctum_cloister" and bay % 3 == 1):
		_fluted_chute_between(pieces, from_rim, mid_rim, 1.2)
		_viaduct_span(pieces, rng, mid_rim, to_rim, 13.0, 5.4, false, chaos * 0.5)
	elif biome == "shattered_collapse" and bay % 2 == 0:
		_fallen_tower_between(pieces, from_rim, mid_rim, 2.2)
		_viaduct_span(pieces, rng, mid_rim, to_rim, 13.0, 5.4, false, chaos)
	else:
		_viaduct_span(pieces, rng, from_rim, mid_rim, 13.0, 5.2, false, chaos * 0.4)
		_viaduct_span(pieces, rng, mid_rim, to_rim, 13.0, 5.2, false, chaos * 0.4)

	var step_a := from_rim.lerp(mid_rim, 0.5)
	var step_b := mid_rim.lerp(to_rim, 0.5)
	pieces.append(_piece_v(SLAB, step_a + Vector3(0.0, 0.6, 0.0), Vector3(0.04, _yaw_radial(mid_angle), 0.0), Vector3(1.8, 1.5, 1.8)))
	pieces.append(_piece_v(LEDGE, step_b + Vector3(0.0, 0.6, 0.0), Vector3(0.0, _yaw_radial(to_angle), 0.0), Vector3(1.65, 1.65, 1.65)))

	# Cross-shaft baffle shelf modulated by biome density (varied reach & occasional broken twin-stub spans).
	var baffle_every: int = int(bspec["baffle_every"])
	if bay % baffle_every == 0:
		var baffle_angle := fposmod((zone_axis if biome in ["void_chasm", "cantilever_shelves"] else mid_angle + PI) + rng.randf_range(-0.62, 0.62), TAU)
		var baffle_wall := _wall_point(shell, baffle_angle, mid_y - 4.0, -10.0)
		var sc_b := _shell_center(shell, mid_y - 7.0)
		var baffle_r := rng.randf_range(12.0, 34.0)
		var baffle_tip := Vector3(sc_b.x + cos(baffle_angle) * baffle_r, mid_y - rng.randf_range(5.0, 11.0), sc_b.y + sin(baffle_angle) * baffle_r)
		if rng.randf() < 0.45:
			var opp_baffle_wall := _wall_point(shell, fposmod(baffle_angle + PI, TAU), mid_y - 8.0, -10.0)
			_varied_viaduct_span(pieces, rng, baffle_wall, opp_baffle_wall, 14.5, 5.8, false, maxf(chaos, 0.08), 0.88)
		else:
			_viaduct_span(pieces, rng, baffle_wall, baffle_tip, 15.0, 6.0, false, chaos * 0.4)
			_monumental_plaza(pieces, rng, baffle_tip + Vector3(0.0, 0.2, 0.0), _yaw_radial(baffle_angle), 2.6, bay + 1)
		bonus_spots.append(baffle_tip + Vector3(0.0, 0.8, 0.0))
	elif String(bspec.get("density", "medium")) == "sparse":
		var spur_a := fposmod(zone_axis + (1.05 if bay % 2 == 0 else -1.05) + rng.randf_range(-0.22, 0.22), TAU)
		var spur_in := _wall_point(shell, spur_a, mid_y - 6.0, -12.0)
		var spur_tip := _wall_point(shell, spur_a, mid_y - 6.0, 34.0)
		if biome in ["cantilever_shelves", "balcony_chasm"]:
			_balcony_at(pieces, _wall_point(shell, spur_a, mid_y - 4.0, -4.0), Vector3(-cos(spur_a), 0.0, -sin(spur_a)), 2.1, 1.45)
		else:
			_box_between(pieces, spur_in + Vector3(0.0, -2.8, 0.0), spur_tip + Vector3(0.0, -2.8, 0.0), 14.0, 5.2)
		bonus_spots.append(spur_tip + Vector3(0.0, 0.6, 0.0))

# --- Multi-scale dressing (respects biome order vs chaos + clear 14m landing apron) ---

func _dress_structure(pieces: Array, rng: RandomNumberGenerator, center: Vector3, base_angle: float, spread: float, count: int, chaos: float = 0.1) -> void:
	# Keep all structural dressing props strictly within the supporting deck footprint (never floating off-edge!).
	var max_r := clampf(spread * 0.45, 7.5, 11.5)
	for i in count:
		var a := base_angle + (float(i) * (TAU / float(maxi(count, 1))) if chaos < 0.02 else rng.randf_range(0.0, TAU))
		var r := rng.randf_range(5.5, max_r)
		var pos := center + Vector3(cos(a) * r, rng.randf_range(-0.6, 0.15), sin(a) * r)
		var tilt_x := rng.randf_range(-chaos, chaos)
		var tilt_z := rng.randf_range(-chaos, chaos)
		var yaw := _yaw_radial(a) if chaos < 0.02 else rng.randf_range(0.0, TAU)
		var roll := rng.randi_range(0, 9)
		match roll:
			0, 1:
				var p: String = DETAILS[rng.randi_range(0, DETAILS.size() - 1)]
				pieces.append(_piece_v(p, pos, Vector3(tilt_x, yaw, tilt_z), Vector3(rng.randf_range(0.9, 2.2), rng.randf_range(0.9, 2.3), rng.randf_range(0.9, 2.2))))
			2:
				if _active_biome in ["spire_chasm", "void_chasm", "central_monolith"]:
					pieces.append(_piece_v(PROC_BASALT, pos + Vector3(0.0, 1.5, 0.0), Vector3(tilt_x * 0.4, yaw, tilt_z * 0.4), Vector3(0.85, 1.05, 0.85)))
				elif _active_biome == "shattered_collapse":
					pieces.append(_piece_v(STONE_SPHERE, pos, Vector3(tilt_x, yaw, tilt_z), Vector3.ONE * rng.randf_range(1.0, 1.6)))
				else:
					pieces.append(_rock_piece(ROCKS[0], pos, _rock_tumble(pos, rng), Vector3(rng.randf_range(1.3, 2.6), rng.randf_range(1.0, 2.2), rng.randf_range(1.3, 2.6)), rng))
			3:
				var br := rng.randf_range(3.5, 9.5)
				var bpt := center + Vector3(cos(a) * br, -0.05, sin(a) * br)
				var bsc := rng.randf_range(1.0, 1.65)
				pieces.append(_piece_v(SHRUB_MESH, bpt, Vector3(0.0, yaw, 0.0), Vector3(bsc, bsc, bsc)))
			4:
				pieces.append(_piece_v(RAMPS[rng.randi_range(0, RAMPS.size() - 1)], pos + Vector3(0.0, -1.2, 0.0), Vector3(tilt_x * 0.4, yaw, tilt_z * 0.4), Vector3(rng.randf_range(2.6, 5.2), rng.randf_range(2.0, 4.2), rng.randf_range(2.6, 4.8))))
			5:
				if _active_biome in ["sanctum_cloister", "buried_sand_shrine", "ash_dunes"]:
					pieces.append(_piece_v(PROC_OBELISK, pos + Vector3(0.0, 2.0, 0.0), Vector3(tilt_x * 0.5, yaw, tilt_z * 0.5), Vector3(0.75, 0.85, 0.75)))
				elif _active_biome == "shattered_collapse":
					pieces.append(_piece_v(PROC_SLAB, pos, Vector3(tilt_x, yaw, tilt_z), Vector3(0.9, 0.9, 0.9)))
				else:
					pieces.append(_piece_v(STRUCT_01_S, pos + Vector3(0.0, -2.5, 0.0), Vector3(tilt_x, yaw, tilt_z), Vector3(rng.randf_range(2.4, 4.2), rng.randf_range(2.0, 3.6), rng.randf_range(2.4, 4.2))))
			6:
				if _active_biome == "root_labyrinth":
					pieces.append(_piece_v(PROC_ROOT_ARCH, pos + Vector3(0.0, -0.5, 0.0), Vector3(tilt_x * 0.3, yaw, tilt_z * 0.3), Vector3(0.85, 0.9, 0.85)))
				else:
					pieces.append(_piece_v(ROOTS, pos + Vector3(0.0, 5.0, 0.0), Vector3(tilt_x, yaw, tilt_z), Vector3.ONE * rng.randf_range(1.3, 2.4)))
			7:
				if _active_biome in ["sanctum_cloister", "split_canyon", "stairwell_gauntlet"]:
					pieces.append(_piece_v(TOWER_01, pos + Vector3(0.0, -1.0, 0.0), Vector3(0.0, yaw, 0.0), Vector3(2.2, 2.4, 2.2)))
				else:
					pieces.append(_piece_v(SPIRES[0], pos + Vector3(0.0, -7.0, 0.0), Vector3(tilt_x, yaw, tilt_z), Vector3(rng.randf_range(1.2, 2.4), rng.randf_range(0.55, 1.15), rng.randf_range(1.2, 2.2))))
			8:
				pieces.append(_piece_v(BROKEN, pos, Vector3(tilt_x * 0.5, yaw, tilt_z * 0.5), Vector3(rng.randf_range(0.85, 1.45), rng.randf_range(1.2, 2.1), rng.randf_range(0.85, 1.45))))
			_:
				var cr := rng.randf_range(4.0, 9.5)
				var cpt := center + Vector3(cos(a) * cr, -0.05, sin(a) * cr)
				var corpse: String = CORPSES[rng.randi_range(0, CORPSES.size() - 1)]
				pieces.append(_piece(corpse, cpt, Vector3(0.0, yaw, 0.0), rng.randf_range(0.95, 1.3)))

# --- Checkpoints: authentic campaign kilns with overhead blue Pyrelight & glowing flowers! ---
# ONLY place in the entire mod where blue Pyrelight.tscn spawns.

func _place_checkpoint_band(pieces: Array, checkpoints: Array, shell: Dictionary, rng: RandomNumberGenerator, biome: String, main_stand: Vector3, main_angle: float, y: float, bonus_spots: Array[Vector3]) -> void:
	var bspec: Dictionary = BIOME_SPECS.get(biome, BIOME_SPECS["sanctum_cloister"])
	var target_count: int = int(bspec.get("cp_count", 1))
	var cp_mode: String = String(bspec.get("cp_mode", "center"))

	# Always place a primary kiln at the bay's main deck.
	var band_positions: Array[Vector3] = [main_stand]
	checkpoints.append(_add_checkpoint(pieces, rng, main_stand, main_angle, 10.5, _shell_center(shell, main_stand.y)))

	if cp_mode != "perimeter" or target_count <= 1:
		return

	# On outer-climbing / wide-spread biomes, distribute 3-4 kilns at a similar height level around the cavern
	# so climbers on any wall or lane can bank a checkpoint without crossing a 250m chasm.
	var placed := 1
	# First reuse well-separated existing bonus decks at similar height.
	for spot in bonus_spots:
		if placed >= target_count:
			break
		if absf(spot.y - y) > 22.0:
			continue
		if _is_far_horizontally(spot, band_positions, 72.0):
			var sc_s := _shell_center(shell, spot.y)
			var spot_angle := atan2(spot.z - sc_s.y, spot.x - sc_s.x)
			checkpoints.append(_add_checkpoint(pieces, rng, spot, spot_angle, 6.2, sc_s))
			band_positions.append(spot)
			placed += 1

	# Fill any remaining uncovered angular quadrants around the shaft with grounded perimeter kiln alcoves.
	var sector_step := TAU / float(target_count)
	for s in range(1, target_count + 2):
		if placed >= target_count:
			break
		var cand_a := fposmod(main_angle + float(s) * sector_step + rng.randf_range(-0.18, 0.18), TAU)
		var cand_y := y + rng.randf_range(-10.0, 10.0)
		var probe := _wall_point(shell, cand_a, cand_y, 26.0)
		if not _is_far_horizontally(probe, band_positions, 72.0):
			continue
		var alcove_deck := _wall_abutment(pieces, shell, rng, cand_a, cand_y, 26.0, 0.96, true, false)
		_monumental_plaza(pieces, rng, alcove_deck + Vector3(0.0, 0.2, 0.0), _yaw_radial(cand_a), 1.85, 1, true)
		var alcove_stand := alcove_deck + Vector3(0.0, 0.8, 0.0)
		checkpoints.append(_add_checkpoint(pieces, rng, alcove_stand, cand_a, 9.6, _shell_center(shell, cand_y)))
		band_positions.append(alcove_stand)
		placed += 1

func _is_far_horizontally(pt: Vector3, others: Array[Vector3], min_dist: float) -> bool:
	var p2 := Vector2(pt.x, pt.z)
	for o in others:
		if p2.distance_to(Vector2(o.x, o.z)) < min_dist:
			return false
	return true

func _add_checkpoint(_pieces: Array, rng: RandomNumberGenerator, stand: Vector3, angle: float, deck_radius: float, shaft_center: Vector2 = Vector2.ZERO) -> Dictionary:
	# Checkpoint visuals (altar, kiln, overhead Pyrelight, glowing flowers) are returned in the checkpoint record
	# so race_world.gd mounts them as a single CheckpointGroup that can be physics-verified for open-air accessibility.
	var surface_y := stand.y + 0.18
	var kiln_pos := Vector3(stand.x, surface_y - 0.04, stand.z)
	var yaw := _yaw_radial(angle)

	var max_flower_r := minf(maxf(5.4, deck_radius - 1.4), 6.0)
	var flower_count := rng.randi_range(12, 16)
	var flowers: Array = []
	for i in flower_count:
		var fa := float(i) * (TAU / float(flower_count)) + rng.randf_range(-0.22, 0.22)
		var ring_r := rng.randf_range(2.15, 4.7) if i < 9 else rng.randf_range(4.1, max_flower_r)
		var use_large := (i % 2 == 0)
		var pool: Array = KILN_PLANTS_L if use_large else KILN_PLANTS_S
		var ppath: String = pool[rng.randi_range(0, pool.size() - 1)]
		var fscale := rng.randf_range(1.05, 1.65) if use_large else rng.randf_range(1.2, 1.85)
		flowers.append({
			"path": ppath,
			"offset": Vector3(cos(fa) * ring_r, 0.02, sin(fa) * ring_r),
			"yaw": rng.randf_range(0.0, TAU),
			"scale": fscale,
		})

	var tangent := Vector3(-sin(angle), 0.0, cos(angle))
	var respawn_stand := Vector3(kiln_pos.x, surface_y + 1.45, kiln_pos.z) + tangent * 3.5
	return {
		"stand": respawn_stand,
		"kiln": kiln_pos,
		"yaw": yaw,
		"angle": angle,
		"center": shaft_center,
		"flowers": flowers,
	}

# --- Exact point-to-point structural builders ---

func _micro_z_sep(p: Vector3, salt: float, amp: float = 0.09) -> float:
	# Tiny deterministic spatial offset (imperceptible to footsteps, prevents coplanar Z-clashes at bridge junctions).
	var h := sin(p.x * 12.9898 + p.y * 78.233 + p.z * 37.719 + salt * 53.17) * 43758.5453
	return ((h - floor(h)) * 2.0 - 1.0) * amp

func _box_between(pieces: Array, a: Vector3, b: Vector3, width: float, thickness: float, roll_chaos: float = 0.0, pad_override: float = -1.0) -> void:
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
	var mid := (a + b) * 0.5
	var y_sep := _micro_z_sep(mid, width * 0.7 + thickness * 1.3, 0.10)
	var pad := pad_override if pad_override >= 0.0 else (5.0 + _micro_z_sep(mid, 3.1, 0.35))
	var origin := a + Vector3(0.0, y_sep, 0.0) - y_axis * pad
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

func _truss_between(pieces: Array, a: Vector3, b: Vector3, cross_scale: float = 1.0, mat_override: String = "") -> void:
	var diff := b - a
	var length := diff.length()
	if length < 2.0:
		return
	var x_axis := diff / length
	var ref_up := Vector3.UP if absf(x_axis.dot(Vector3.UP)) < 0.96 else Vector3.FORWARD
	var z_axis := x_axis.cross(ref_up).normalized()
	var y_axis := z_axis.cross(x_axis).normalized()
	var basis := Basis(x_axis, y_axis, z_axis).orthonormalized()
	var mid := (a + b) * 0.5
	var sx := (length + 6.0) / 20.0
	var origin := mid - y_axis * (1.35 * cross_scale) + Vector3(0.0, _micro_z_sep(mid, 11.3, 0.07), 0.0)
	var xform := Transform3D(basis * Basis.from_scale(Vector3(sx, cross_scale, cross_scale)), origin)
	pieces.append(_xpiece(PROC_TRUSS, xform, mat_override))

func _catwalk_between(pieces: Array, a: Vector3, b: Vector3, width_scale: float = 1.25, mat_override: String = "") -> void:
	var diff := b - a
	var length := diff.length()
	if length < 2.0:
		return
	var x_axis := diff / length
	var ref_up := Vector3.UP if absf(x_axis.dot(Vector3.UP)) < 0.96 else Vector3.FORWARD
	var z_axis := x_axis.cross(ref_up).normalized()
	var y_axis := z_axis.cross(x_axis).normalized()
	var basis := Basis(x_axis, y_axis, z_axis).orthonormalized()
	var mid := (a + b) * 0.5
	var sx := (length + 5.0) / 20.0
	# Seat catwalk planks slightly proud (+0.16m) above stone deck junctions so they never Z-fight stone tops!
	var origin := mid + Vector3(0.0, 0.16 + _micro_z_sep(mid, 17.7, 0.05), 0.0)
	var xform := Transform3D(basis * Basis.from_scale(Vector3(sx, 1.15, width_scale)), origin)
	pieces.append(_xpiece(PROC_CATWALK, xform, mat_override))

func _fluted_chute_between(pieces: Array, a: Vector3, b: Vector3, cross_scale: float = 1.25, mat_override: String = "") -> void:
	var diff := b - a
	var length := diff.length()
	if length < 2.0:
		return
	var x_axis := diff / length
	var ref_up := Vector3.UP if absf(x_axis.dot(Vector3.UP)) < 0.96 else Vector3.FORWARD
	var z_axis := x_axis.cross(ref_up).normalized()
	var y_axis := z_axis.cross(x_axis).normalized()
	var basis := Basis(x_axis, y_axis, z_axis).orthonormalized()
	var mid := (a + b) * 0.5
	var sx := (length + 6.0) / 20.0
	var origin := mid - y_axis * (0.4 * cross_scale) + Vector3(0.0, _micro_z_sep(mid, 23.9, 0.07), 0.0)
	var xform := Transform3D(basis * Basis.from_scale(Vector3(sx, cross_scale, cross_scale)), origin)
	pieces.append(_xpiece(PROC_CHUTE, xform, mat_override))

func _vault_arch(pieces: Array, center: Vector3, yaw: float, support_width: float, height_mul: float = 1.0, mat_override: String = "") -> Dictionary:
	if support_width < 8.0:
		return {}
	var sz := clampf((support_width * 0.84) / 10.0, 0.72, 2.35)
	var sx := clampf(sz * 0.95, 0.75, 2.0)
	var sy := clampf(sz * 1.05 * height_mul, 0.85, 2.45)
	var p := _piece_v(PROC_VAULT, center + Vector3(0.0, -0.55, 0.0), Vector3(0.0, yaw, 0.0), Vector3(sx, sy, sz), mat_override)
	pieces.append(p)
	return p

func _balcony_at(pieces: Array, wall_pt: Vector3, outward_dir: Vector3, length_scale: float = 1.35, width_scale: float = 1.15, mat_override: String = "") -> Dictionary:
	var flat := Vector3(outward_dir.x, 0.0, outward_dir.z)
	var dir := flat.normalized() if flat.length_squared() > 0.001 else Vector3.BACK
	var yaw := atan2(dir.x, dir.z)
	var sep_pt := wall_pt + Vector3(0.0, _micro_z_sep(wall_pt, 29.3, 0.06), 0.0)
	var p := _piece_v(PROC_BALCONY, sep_pt, Vector3(0.0, yaw, 0.0), Vector3(width_scale, clampf(length_scale * 0.85, 0.9, 1.5), length_scale), mat_override)
	pieces.append(p)
	return p

func _biome_light_color(biome: String) -> Color:
	return BIOME_LIGHTS.get(biome, Color(0.76, 0.38, 0.68))

func _with_light(piece: Dictionary, col: Color, energy: float = 2.3, range_m: float = 20.0) -> Dictionary:
	# Convert legacy punchy landmark parameters into wide-range, softer ambient washes so biome lights
	# tint surrounding rock and structures broadly without mimicking bright pickups!
	var soft_energy := clampf(energy * 0.44, 0.65, 1.35)
	var wide_range := clampf(range_m * 3.6, 68.0, 118.0)
	piece["light"] = {
		"color": col,
		"energy": soft_energy,
		"range": wide_range,
	}
	return piece

func _grounded_brazier(pieces: Array, floor_pos: Vector3, yaw: float, biome: String, energy: float = 2.2, range_m: float = 20.0, col_override: Color = Color(-1.0, 0.0, 0.0)) -> void:
	# Spawns a heavy stone brazier pedestal sunk into the supporting floor; race_world.gd physics-snaps
	# it cleanly to the exact Jolt floor hit (or prunes it if no flat floor exists beneath it).
	var col: Color = col_override if col_override.r >= 0.0 else _biome_light_color(biome)
	var b := _piece_v(PROC_BRAZIER, floor_pos, Vector3(0.0, yaw, 0.0), Vector3.ONE)
	_with_light(b, col, energy, range_m)
	pieces.append(b)

func _yaw_radial(angle: float) -> float:
	return -angle

func _yaw_tangent(angle: float) -> float:
	return -angle - PI * 0.5

func _angle_diff(from_a: float, to_a: float) -> float:
	return fposmod(to_a - from_a + PI, TAU) - PI

func _rock_tumble(pos: Vector3, rng: RandomNumberGenerator = null) -> Vector3:
	# Natural cave boulders rotate freely across all three axes so distinctive rock creases never repeat in unison.
	if rng != null:
		return Vector3(rng.randf_range(0.0, TAU), rng.randf_range(0.0, TAU), rng.randf_range(0.0, TAU))
	var h1 := fposmod(sin(pos.x * 12.9898 + pos.y * 78.233 + pos.z * 37.719) * 43758.5453, 1.0)
	var h2 := fposmod(sin(pos.x * 39.346 + pos.y * 11.135 + pos.z * 83.155) * 24634.6345, 1.0)
	var h3 := fposmod(sin(pos.x * 73.156 + pos.y * 52.235 + pos.z * 19.832) * 18463.2917, 1.0)
	return Vector3(h1 * TAU, h2 * TAU, h3 * TAU)

func _rock_scale(base: Vector3, rng: RandomNumberGenerator = null, pos: Vector3 = Vector3.ZERO) -> Vector3:
	if rng != null:
		return Vector3(base.x * rng.randf_range(0.84, 1.18), base.y * rng.randf_range(0.84, 1.18), base.z * rng.randf_range(0.84, 1.18))
	var sx := 0.86 + 0.28 * fposmod(sin(pos.x * 19.19 + pos.z * 47.31) * 19283.17, 1.0)
	var sy := 0.86 + 0.28 * fposmod(sin(pos.y * 31.73 + pos.x * 13.97) * 28173.43, 1.0)
	var sz := 0.86 + 0.28 * fposmod(sin(pos.z * 23.41 + pos.y * 59.11) * 34917.29, 1.0)
	return Vector3(base.x * sx, base.y * sy, base.z * sz)

func _rock_piece(path: String, position: Vector3, rotation: Vector3, scale: Vector3, rng: RandomNumberGenerator = null) -> Dictionary:
	var d := _piece_v(path, position, rotation, scale)
	var flip: bool
	if rng != null:
		flip = rng.randf() < 0.5
	else:
		flip = fposmod(sin(position.x * 41.23 + position.y * 17.89 + position.z * 63.47) * 51827.31, 1.0) < 0.5
	if flip:
		d["mirror"] = true
	return d

func _resolve_mat(path: String, mat_override: String = "") -> String:
	# Keep all standard native campaign meshes 100% untouched (original Wall_04 / Wall_05 / Rock / Roots / etc.).
	# Only outer cavern shell / center spike ("biome_shell"), procedural blocks, and ghost/placeholder-grid
	# native meshes receive material overrides.
	if mat_override == "biome_shell":
		return "biome_shell"
	if path.begins_with("proc:"):
		if mat_override in ["wall_04", "wall_05", "wall_05_dark", "roots_wood"]:
			return mat_override
		return ""
	if path in NEEDS_CANONICAL_STONE_MAT:
		if path.find("Ghost_Tower_") != -1:
			return "wall_05"
		return "wall_04"
	return ""

func _piece(path: String, position: Vector3, rotation: Vector3, scale: float, mat_override: String = "") -> Dictionary:
	var d := {"path": path, "position": position, "rotation": rotation, "scale": scale}
	var m := _resolve_mat(path, mat_override)
	if m != "":
		d["mat"] = m
	return d

func _piece_v(path: String, position: Vector3, rotation: Vector3, scale: Vector3, mat_override: String = "") -> Dictionary:
	var d := {"path": path, "position": position, "rotation": rotation, "scale": scale}
	var m := _resolve_mat(path, mat_override)
	if m != "":
		d["mat"] = m
	return d

func _xpiece(path: String, xform: Transform3D, mat_override: String = "") -> Dictionary:
	var d := {"path": path, "transform": xform}
	var m := _resolve_mat(path, mat_override)
	if m != "":
		d["mat"] = m
	return d
