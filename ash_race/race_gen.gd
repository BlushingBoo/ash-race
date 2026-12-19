extends RefCounted

const STONES := [
	"res://Art/Stone_01.glb",
	"res://Art/Stone_02.glb",
	"res://Art/Stone_03.glb",
	"res://Art/Stone_04.glb",
	"res://Art/Stone_05.glb",
	"res://Art/Stone_06.glb",
	"res://Art/Stone_07.glb",
	"res://Art/Stone_08.glb",
	"res://Art/Stone_09.glb",
	"res://Art/Stone_10.glb",
]
const ROCKS := ["res://Art/Rock_01.glb", "res://Art/Rock_02.glb"]
const WALL := "res://Art/BlockoutMeshes/Wall.glb"
const RAMP := "res://Art/BlockoutMeshes/Ramp1.glb"
const KILN := "res://Art/Ancient_Kiln.glb"
const LIGHT := "res://Art/Pyrelight.tscn"

const WALL_WIDTH := 32.14
const WALL_HEIGHT := 15.98

const DIFFICULTIES := {
	0: {"name": "Cinder", "stages": 16, "drop_min": 11.0, "drop_max": 14.0, "radius": 42.0, "stones": 4, "heals": 6, "centipede": false, "fog": 0.008},
	1: {"name": "Ash", "stages": 24, "drop_min": 12.0, "drop_max": 16.0, "radius": 46.0, "stones": 3, "heals": 5, "centipede": true, "fog": 0.012},
	2: {"name": "Nightmare", "stages": 32, "drop_min": 13.0, "drop_max": 17.0, "radius": 50.0, "stones": 3, "heals": 3, "centipede": true, "fog": 0.018},
}

func difficulty_name(difficulty: int) -> String:
	var spec: Dictionary = DIFFICULTIES.get(difficulty, DIFFICULTIES[1])
	return String(spec["name"])

func generate(seed_value: int, difficulty: int) -> Dictionary:
	var spec: Dictionary = DIFFICULTIES.get(difficulty, DIFFICULTIES[1])
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value

	var radius: float = spec["radius"]
	var pieces: Array = []
	var pickups: Array = []
	var checkpoints: Array = []
	var landings: Array = []
	var angle := rng.randf() * TAU
	var y := 0.0

	landings.append({"position": Vector3(0.0, 0.0, 0.0), "yaw": 0.0, "start": true, "size": Vector3(14.0, 0.6, 14.0)})
	_add_stones(pieces, rng, Vector3(0.0, 0.15, 0.0), 5.0, 6)

	for i in int(spec["stages"]):
		y -= rng.randf_range(float(spec["drop_min"]), float(spec["drop_max"]))
		angle += rng.randf_range(-0.7, 0.7)
		var ledge_radius := radius - 14.0
		var pos := Vector3(cos(angle) * ledge_radius, y, sin(angle) * ledge_radius)
		var yaw := angle + PI * 0.5
		var landing_size := Vector3(8.5, 0.55, 6.5) if difficulty < 2 else Vector3(7.0, 0.55, 5.5)
		landings.append({"position": pos, "yaw": yaw, "size": landing_size})
		_add_stones(pieces, rng, pos + Vector3(0.0, 0.2, 0.0), 2.4, int(spec["stones"]))

		if i % 3 == 0:
			pieces.append({
				"path": RAMP,
				"position": pos + Vector3(-sin(yaw), 0.4, cos(yaw)) * 3.5,
				"rotation": Vector3(0.0, yaw, 0.0),
				"scale": 0.45,
			})

		if i % 4 == 3:
			var stand := pos + Vector3(0.0, 1.4, 0.0)
			checkpoints.append(stand)
			pieces.append({
				"path": KILN,
				"position": pos + Vector3(cos(angle) * 2.6, 0.3, sin(angle) * 2.6),
				"rotation": Vector3(0.0, yaw, 0.0),
				"scale": 1.0,
			})

		if pickups.size() < int(spec["heals"]) and i % 3 == 1:
			pickups.append(pos + Vector3(0.0, 1.2, 0.0))

		if i % 2 == 0:
			pieces.append({
				"path": LIGHT,
				"position": pos + Vector3(0.0, 3.0, 0.0),
				"rotation": Vector3.ZERO,
				"scale": 1.0,
			})

	var finish_y := y - 10.0
	landings.append({"position": Vector3(0.0, finish_y, 0.0), "yaw": 0.0, "finish": true, "size": Vector3(16.0, 0.7, 16.0)})
	_add_stones(pieces, rng, Vector3(0.0, finish_y + 0.2, 0.0), 6.0, 7)
	pieces.append({"path": LIGHT, "position": Vector3(0.0, finish_y + 3.2, 0.0), "rotation": Vector3.ZERO, "scale": 1.0})

	var top_y := 18.0
	var bottom_y := finish_y - 8.0
	_add_cave_shell(pieces, radius, top_y, bottom_y)

	return {
		"seed": seed_value,
		"difficulty": difficulty,
		"name": spec["name"],
		"shaft_radius": radius,
		"top_y": top_y,
		"bottom_y": bottom_y,
		"finish_y": finish_y,
		"fog": spec["fog"],
		"centipede": spec["centipede"],
		"pieces": pieces,
		"pickups": pickups,
		"checkpoints": checkpoints,
		"landings": landings,
		"spawn": Vector3(0.0, 1.8, 0.0),
		"centipede_spawn": Vector3(radius - 8.0, 8.0, 0.0),
	}

func _add_stones(pieces: Array, rng: RandomNumberGenerator, center: Vector3, reach: float, count: int) -> void:
	for i in count:
		var local_angle := TAU * float(i) / float(count) + rng.randf_range(-0.15, 0.15)
		var path: String = STONES[rng.randi() % STONES.size()]
		if rng.randf() < 0.25:
			path = ROCKS[rng.randi() % ROCKS.size()]
		pieces.append({
			"path": path,
			"position": center + Vector3(cos(local_angle) * reach, 0.0, sin(local_angle) * reach),
			"rotation": Vector3(0.0, local_angle, 0.0),
			"scale": rng.randf_range(0.9, 1.15),
		})

func _add_cave_shell(pieces: Array, radius: float, top_y: float, bottom_y: float) -> void:
	var wall_radius := radius + 2.0
	var segments := int(ceil(TAU * wall_radius / (WALL_WIDTH * 0.86)))
	segments = max(segments, 10)
	var ring_step := WALL_HEIGHT * 0.9
	var ring_y := top_y
	while ring_y > bottom_y - 2.0:
		for s in segments:
			var wall_angle := TAU * float(s) / float(segments)
			pieces.append({
				"path": WALL,
				"position": Vector3(cos(wall_angle) * wall_radius, ring_y - WALL_HEIGHT, sin(wall_angle) * wall_radius),
				"rotation": Vector3(0.0, wall_angle + PI * 0.5, 0.0),
				"scale": 1.0,
			})
		ring_y -= ring_step

	var roof_segments := segments
	for s in roof_segments:
		var roof_angle := TAU * float(s) / float(roof_segments)
		pieces.append({
			"path": WALL,
			"position": Vector3(cos(roof_angle) * (radius * 0.45), top_y, sin(roof_angle) * (radius * 0.45)),
			"rotation": Vector3(PI * 0.5, roof_angle, 0.0),
			"scale": 1.15,
		})
