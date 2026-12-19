extends RefCounted

const DIFFICULTIES := {
	0: {
		"name": "Cinder",
		"stages": 16,
		"drop_min": 6.5,
		"drop_max": 8.5,
		"ledge_width": 3.4,
		"ledge_depth": 3.6,
		"angle_step": 0.72,
		"shaft_radius": 15.0,
		"centipede": false,
		"fog": 0.012,
		"light": 1.6,
	},
	1: {
		"name": "Ash",
		"stages": 26,
		"drop_min": 8.0,
		"drop_max": 11.0,
		"ledge_width": 2.3,
		"ledge_depth": 2.8,
		"angle_step": 0.95,
		"shaft_radius": 16.0,
		"centipede": true,
		"fog": 0.02,
		"light": 1.05,
	},
	2: {
		"name": "Nightmare",
		"stages": 36,
		"drop_min": 9.5,
		"drop_max": 12.5,
		"ledge_width": 1.55,
		"ledge_depth": 2.2,
		"angle_step": 0.9,
		"shaft_radius": 17.0,
		"centipede": true,
		"fog": 0.03,
		"light": 0.7,
	},
}

func difficulty_name(difficulty: int) -> String:
	var spec: Dictionary = DIFFICULTIES.get(difficulty, DIFFICULTIES[1])
	return String(spec["name"])

func generate(seed_value: int, difficulty: int) -> Dictionary:
	var spec: Dictionary = DIFFICULTIES.get(difficulty, DIFFICULTIES[1])
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value

	var radius: float = spec["shaft_radius"]
	var ledges: Array = []
	var angle := rng.randf() * TAU
	var y := 0.0

	ledges.append({
		"position": Vector3(0.0, 0.0, 0.0),
		"size": Vector3(10.0, 0.7, 10.0),
		"yaw": 0.0,
		"checkpoint": true,
		"start": true,
	})

	for i in int(spec["stages"]):
		var drop: float = rng.randf_range(float(spec["drop_min"]), float(spec["drop_max"]))
		y -= drop
		angle += rng.randf_range(-float(spec["angle_step"]), float(spec["angle_step"]))
		var ledge_radius: float = radius - float(spec["ledge_depth"]) * 0.45
		var pos := Vector3(cos(angle) * ledge_radius, y, sin(angle) * ledge_radius)
		ledges.append({
			"position": pos,
			"size": Vector3(float(spec["ledge_width"]), 0.55, float(spec["ledge_depth"])),
			"yaw": angle + PI * 0.5,
			"checkpoint": i % 4 == 3,
			"start": false,
		})

		if difficulty >= 1 and i % 3 == 2:
			var beam_angle := angle + rng.randf_range(-0.4, 0.4)
			ledges.append({
				"position": Vector3(cos(beam_angle) * (radius * 0.35), y + drop * 0.45, sin(beam_angle) * (radius * 0.35)),
				"size": Vector3(1.1, 0.45, radius * 0.9),
				"yaw": beam_angle,
				"checkpoint": false,
				"start": false,
				"beam": true,
			})

	var finish_y := y - 7.0
	ledges.append({
		"position": Vector3(0.0, finish_y, 0.0),
		"size": Vector3(9.0, 0.8, 9.0),
		"yaw": 0.0,
		"checkpoint": false,
		"start": false,
		"finish": true,
	})

	return {
		"seed": seed_value,
		"difficulty": difficulty,
		"name": spec["name"],
		"shaft_radius": radius,
		"top_y": 2.0,
		"bottom_y": finish_y - 8.0,
		"finish_y": finish_y,
		"fog": spec["fog"],
		"light": spec["light"],
		"centipede": spec["centipede"],
		"ledges": ledges,
		"spawn": Vector3(0.0, 1.4, 0.0),
	}
