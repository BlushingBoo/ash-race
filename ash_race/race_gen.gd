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
const ROCKS := [
	"res://Art/Rock_01.glb",
	"res://Art/Rock_02.glb",
]
const WALL := "res://Art/BlockoutMeshes/Wall.glb"
const BRIDGE := "res://Art/BlockoutMeshes/Bridge.glb"
const RAMP := "res://Art/BlockoutMeshes/Ramp1.glb"
const ARCH := "res://Art/BlockoutMeshes/Arch.glb"
const KILN := "res://Art/Ancient_Kiln.glb"
const LIGHT := "res://Art/Pyrelight.tscn"
const HEAL := "res://Treasure_Pickup.tscn"

const DIFFICULTIES := {
	0: {
		"name": "Cinder",
		"stages": 14,
		"drop_min": 7.0,
		"drop_max": 9.0,
		"radius": 24.0,
		"platform_stones": 5,
		"heals": 6,
		"centipede": false,
		"fog": 0.01,
	},
	1: {
		"name": "Ash",
		"stages": 22,
		"drop_min": 8.0,
		"drop_max": 11.0,
		"radius": 26.0,
		"platform_stones": 4,
		"heals": 5,
		"centipede": true,
		"fog": 0.016,
	},
	2: {
		"name": "Nightmare",
		"stages": 30,
		"drop_min": 9.0,
		"drop_max": 12.0,
		"radius": 28.0,
		"platform_stones": 3,
		"heals": 3,
		"centipede": true,
		"fog": 0.024,
	},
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

	landings.append({"position": Vector3(0.0, 0.0, 0.0), "yaw": 0.0, "start": true})
	_add_platform(pieces, rng, Vector3(0.0, 0.0, 0.0), 0.0, 7, 1.15)

	for i in int(spec["stages"]):
		var drop: float = rng.randf_range(float(spec["drop_min"]), float(spec["drop_max"]))
		y -= drop
		angle += rng.randf_range(-0.85, 0.85)
		var ledge_radius: float = radius - 6.5
		var pos := Vector3(cos(angle) * ledge_radius, y, sin(angle) * ledge_radius)
		var yaw := angle + PI * 0.5
		landings.append({"position": pos, "yaw": yaw, "start": false})
		_add_platform(pieces, rng, pos, yaw, int(spec["platform_stones"]), 1.0)

		if i % 2 == 0:
			var bridge_yaw := angle + rng.randf_range(-0.3, 0.3)
			pieces.append({
				"path": BRIDGE if rng.randf() > 0.45 else RAMP,
				"position": pos + Vector3(0.0, 1.2, 0.0) + Vector3(cos(bridge_yaw), 0.0, sin(bridge_yaw)) * 2.0,
				"yaw": bridge_yaw,
				"scale": 0.28 if rng.randf() > 0.45 else 0.7,
			})

		if i % 3 == 1:
			pieces.append({
				"path": ARCH,
				"position": pos + Vector3(0.0, 0.2, 0.0),
				"yaw": yaw,
				"scale": 0.55,
			})

		if i % 4 == 3:
			var stand := pos + Vector3(0.0, 1.3, 0.0)
			checkpoints.append(stand)
			pieces.append({
				"path": KILN,
				"position": pos + Vector3(cos(angle + 0.4), 0.4, sin(angle + 0.4)) * 2.2,
				"yaw": yaw,
				"scale": 1.0,
			})

		if pickups.size() < int(spec["heals"]) and i % 3 == 2:
			pickups.append(pos + Vector3(0.0, 1.1, 0.0))

		pieces.append({
			"path": LIGHT,
			"position": pos + Vector3(0.0, 2.4, 0.0),
			"yaw": 0.0,
			"scale": 1.0,
		})

	var finish_y := y - 8.0
	landings.append({"position": Vector3(0.0, finish_y, 0.0), "yaw": 0.0, "finish": true})
	_add_platform(pieces, rng, Vector3(0.0, finish_y, 0.0), 0.0, 8, 1.2)
	pieces.append({
		"path": LIGHT,
		"position": Vector3(0.0, finish_y + 2.6, 0.0),
		"yaw": 0.0,
		"scale": 1.0,
	})

	var top_y := 8.0
	var bottom_y := finish_y - 10.0
	var ring_y := top_y
	while ring_y > bottom_y:
		var segments := 8
		for s in segments:
			var wall_angle := TAU * float(s) / float(segments) + rng.randf_range(-0.04, 0.04)
			pieces.append({
				"path": WALL,
				"position": Vector3(cos(wall_angle) * (radius + 1.5), ring_y - 8.0, sin(wall_angle) * (radius + 1.5)),
				"yaw": wall_angle + PI * 0.5,
				"scale": 0.92,
			})
		ring_y -= 14.0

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
		"spawn": Vector3(0.0, 1.6, 0.0),
		"centipede_spawn": Vector3(radius - 4.0, 6.0, 0.0),
	}

func _add_platform(pieces: Array, rng: RandomNumberGenerator, center: Vector3, yaw: float, count: int, scale: float) -> void:
	for i in count:
		var local_angle := yaw + TAU * float(i) / float(count)
		var reach := 1.6 + rng.randf() * 1.8
		var path: String = STONES[rng.randi() % STONES.size()]
		if rng.randf() < 0.28:
			path = ROCKS[rng.randi() % ROCKS.size()]
		pieces.append({
			"path": path,
			"position": center + Vector3(cos(local_angle) * reach, rng.randf_range(-0.15, 0.2), sin(local_angle) * reach),
			"yaw": local_angle + rng.randf_range(-0.4, 0.4),
			"scale": scale * rng.randf_range(0.85, 1.2),
		})
