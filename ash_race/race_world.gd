extends Node3D

signal finished
signal fell_out
signal checkpoint_reached(stand: Vector3)
signal pickup_collected

const KILN_SCENE := "res://Art/Ancient_Kiln.glb"
const PYRELIGHT_SCENE := "res://Art/Pyrelight.tscn"
const ALTAR_SCENE := "res://Art/Stone_03.glb"
const DECK_SCENE := "res://Art/BlockoutMeshes/Structure_03_L.glb"
const CHECKPOINT_DWELL_SECONDS := 0.5
const OPENING_LIGHT_FADE_SECONDS := 60.0
const RESPAWN_CENTIPEDE_GRACE_SECONDS := 10.0
const RESPAWN_CENTIPEDE_AFFECT_RADIUS := 36.0
const RESPAWN_CENTIPEDE_MIN_CLEARANCE := 14.0
const RESPAWN_CENTIPEDE_BODY_CLEARANCE := 7.5
const CENTIPEDE_WAKE_DEPTH_LEAD := 1000.0
const CENTIPEDE_LEAPFROG_LEAD := 1000.0
const CENTIPEDE_LEAPFROG_BELOW := 750.0
const CENTIPEDE_LEAPFROG_FINISH_STOP := 1000.0
const CENTIPEDE_LEAPFROG_COOLDOWN := 3.0
const MESH_BATCH_CHUNK_Y := 350.0
const CLUTTER_VISIBILITY_END := 550.0

class _CentipedeGraceRetreatState extends centipede_state_follow_path:
	var world_ref: WeakRef
	var checkpoint_pos: Vector3 = Vector3.ZERO
	var grace_remaining: float = 10.0
	var retreat_target: Vector3 = Vector3.ZERO
	var _path_requested: bool = false
	var _repath_timer: float = 0.0

	func _init(p_world: Node, p_checkpoint: Vector3, p_target: Vector3, p_duration: float) -> void:
		world_ref = weakref(p_world)
		checkpoint_pos = p_checkpoint
		retreat_target = p_target
		grace_remaining = maxf(0.1, p_duration)

	func enter() -> void:
		super()
		_path.clear()
		_next_node = null
		_end_of_path_reached = false
		_path_requested = false
		_repath_timer = 0.0
		_request_retreat_path()

	func _request_retreat_path() -> void:
		if _path_requested:
			return
		_path_requested = true
		_start_path_async()

	func _start_path_async() -> void:
		if not is_instance_valid(_centipede) or not _centipede.is_inside_tree():
			_path_requested = false
			return
		await _centipede.get_tree().physics_frame
		while is_instance_valid(_centipede) and _centipede._current_state == self and _centipede.is_inside_tree():
			if not _centipede._pathfinder.path_finding_in_progress:
				_centipede._pathfinder.find_new_path_to_position(retreat_target, self)
				break
			await _centipede.get_tree().physics_frame
		_path_requested = false

	func physics_tick(delta: float) -> void:
		grace_remaining -= delta
		if grace_remaining <= 0.0:
			if is_instance_valid(_centipede):
				var hunt_script = load("res://scripts/centipede_states/centipede_state_hunting.gd")
				if hunt_script != null:
					_centipede.set_state(hunt_script.new())
			return

		super(delta)

		if not is_instance_valid(_centipede):
			return

		if _next_node == null:
			var pf_busy: bool = _centipede._pathfinder != null and bool(_centipede._pathfinder.path_finding_in_progress)
			var too_close: bool = _centipede.global_position.distance_to(checkpoint_pos) < 16.0
			if not pf_busy or too_close:
				var away: Vector3 = retreat_target - _centipede.global_position
				if away.length_squared() < 4.0:
					away = (_centipede.global_position - checkpoint_pos) + Vector3.UP * 20.0
				if away.length_squared() > 0.01:
					var dir := away.normalized()
					var step := minf(get_path_follow_speed() * delta, away.length())
					var world3d := _centipede.get_world_3d()
					var space: PhysicsDirectSpaceState3D = world3d.direct_space_state if world3d != null else null
					if space != null:
						var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(
							_centipede.global_position,
							_centipede.global_position + dir * (step + 2.0),
							1
						))
						if not hit.is_empty():
							var n := Vector3(hit["normal"])
							var slide := (dir - n * dir.dot(n) + Vector3.UP * 0.35)
							dir = slide.normalized() if slide.length_squared() > 0.01 else Vector3.UP
					_centipede.global_position += dir * step
			_repath_timer += delta
			if _repath_timer >= 1.5 and not _path_requested:
				_repath_timer = 0.0
				reached_end_of_path()
		else:
			_repath_timer = 0.0

	func reached_end_of_path() -> void:
		super()
		if grace_remaining <= 0.5 or not is_instance_valid(_centipede):
			return
		var w = world_ref.get_ref() if world_ref != null else null
		if w != null and w.has_method("pick_centipede_grace_target"):
			retreat_target = w.pick_centipede_grace_target(checkpoint_pos, _centipede.global_position)
		_request_retreat_path()

	func get_path_follow_speed() -> float:
		return 16.0

var layout: Dictionary = {}
var checkpoints: Array[Vector3] = []
var _checkpoint_entries: Array[Dictionary] = []
var _checkpoint_groups: Array[Node3D] = []
var _triggered_checkpoints: Dictionary = {}
var _checkpoint_dwell: Dictionary = {}
var _pickups: Array[Node3D] = []
var _validated_pickup_positions: Array[Vector3] = []
var _ground_props: Array[Node3D] = []
var _ground_braziers: Array[Node3D] = []
var last_checkpoint: Vector3 = Vector3(0.0, 0.08, 0.0)
var checkpoint_reached_index: int = -1
var deepest_checkpoint_depth: float = 0.0
var allow_upward_checkpoints: bool = true
var _pruning_pickups: bool = false
var _finish_armed := false
var _centipedes: Array[Node3D] = []
var _centipede_monitors: Dictionary = {}
var _centipede_grace: Dictionary = {}
var _centipede_dormant: Dictionary = {}
var _centipede_leapfrog_cd: Dictionary = {}
var _packed_cache: Dictionary = {}
var _batch_templates: Dictionary = {}
var _batch_buckets: Dictionary = {}
var _batched_piece_count: int = 0
var _batched_chunk_count: int = 0
var _sealed_meshes: Dictionary = {}
var _sealed_shapes: Dictionary = {}
var _mirrored_meshes: Dictionary = {}
var _mirrored_shapes: Dictionary = {}
var _blocks = null
var _world_env: WorldEnvironment = null
var _base_fog_density := 0.0017
var _managed_lights: Array[Light3D] = []
var _light_cull_accum: float = 99.0
var _desired_light_vis: Dictionary = {}
var _light_tiers: Dictionary = {}
var _setting_light_vis: bool = false
var _external_flip_logs: int = 0

const NO_MAT_OVERRIDE_TOKENS := [
	"sand_shelf",
	"Ancient_Kiln",
	"Broken_Kiln",
	"Pyrelight",
	"Plant_",
	"Shrub_",
	"Corpse_",
	"Roots.glb",
	"Tent.glb",
	"WaterWheel.glb",
	"Treasure_Pickup",
]

const NO_AUTO_COLLISION_TOKENS := [
	"Shrub_",
	"Plant_",
	"Corpse_",
	"Pyrelight",
	"Treasure_Pickup",
]

const NO_MESH_SEAL_TOKENS := [
	"sand_shelf",
	"Ancient_Kiln",
	"Broken_Kiln",
	"Pyrelight",
	"Plant_",
	"Shrub_",
	"Corpse_",
	"Tent.glb",
	"WaterWheel.glb",
	"Treasure_Pickup",
]

func _get_blocks():
	if _blocks == null:
		var base_dir := String(get_script().resource_path).get_base_dir()
		var script_path := base_dir.path_join("race_blocks.gd")
		if not ResourceLoader.exists(script_path):
			script_path = "user://ash_race/race_blocks.gd"
		if ResourceLoader.exists(script_path):
			_blocks = ResourceLoader.load(script_path, "", ResourceLoader.CACHE_MODE_IGNORE).new()
	return _blocks

func build(p_layout: Dictionary) -> void:
	layout = p_layout
	name = "AshRaceWorld"
	checkpoints.clear()
	_checkpoint_entries.clear()
	_checkpoint_groups.clear()
	_triggered_checkpoints.clear()
	_checkpoint_dwell.clear()
	_pickups.clear()
	_validated_pickup_positions.clear()
	_ground_props.clear()
	_ground_braziers.clear()
	_centipedes.clear()
	_centipede_monitors.clear()
	_centipede_grace.clear()
	_centipede_dormant.clear()
	_centipede_leapfrog_cd.clear()
	_batch_buckets.clear()
	_batched_piece_count = 0
	_batched_chunk_count = 0
	checkpoint_reached_index = -1
	deepest_checkpoint_depth = 0.0

	for entry in layout["checkpoints"]:
		var stand_pos: Vector3 = entry["stand"] if entry is Dictionary else entry
		var kiln_pos: Vector3 = entry["kiln"] if entry is Dictionary else stand_pos
		var yaw: float = float(entry.get("yaw", 0.0)) if entry is Dictionary else 0.0
		var angle: float = float(entry.get("angle", 0.0)) if entry is Dictionary else 0.0
		var center: Vector2 = entry.get("center", Vector2.ZERO) if entry is Dictionary else Vector2.ZERO
		var flowers: Array = entry.get("flowers", []) if entry is Dictionary else []
		checkpoints.append(stand_pos)
		_checkpoint_entries.append({
			"stand": stand_pos,
			"kiln": kiln_pos,
			"yaw": yaw,
			"angle": angle,
			"center": center,
			"flowers": flowers,
		})

	_add_environment()
	_add_closed_collision()
	var blocks_init = _get_blocks()
	if blocks_init != null:
		blocks_init.configure_biome_shell(layout.get("biomes", []), float(layout["top_y"]), float(layout["bottom_y"]))
	for piece in layout["pieces"]:
		_spawn_piece(piece)
	_flush_mesh_batches()
	for amb in layout.get("ambient_lights", []):
		_spawn_ambient_light(amb)
	for pickup_position in layout["pickups"]:
		_spawn_pickup(pickup_position)
	for idx in _checkpoint_entries.size():
		_spawn_checkpoint_group(idx, _checkpoint_entries[idx])
	_add_finish()
	_add_catch_floor()

	var climber: Node3D = load("res://scenes/climber.tscn").instantiate()
	climber.name = "Climber"
	add_child(climber)
	climber.position = layout["spawn"]
	last_checkpoint = layout["spawn"]

	if layout["centipede"]:
		for spawn in layout["centipede_spawns"]:
			var centipede: Node3D = load("res://scenes/centipede.tscn").instantiate()
			centipede.name = "RaceCentipede"
			add_child(centipede)
			centipede.position = spawn
			centipede.set_meta("race_spawn", spawn)
			_tune_centipede(centipede)
			_centipedes.append(centipede)

func _ready() -> void:
	call_deferred("_post_physics_setup")

func _post_physics_setup() -> void:
	if not is_inside_tree():
		return
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	var climber := get_node_or_null("Climber")
	if climber and is_instance_valid(climber) and climber.visible:
		var cleared := safe_stand_position(climber.global_position, climber)
		climber.global_position = cleared
		layout["spawn"] = cleared
		last_checkpoint = cleared
	_validate_all_checkpoints()
	_validate_all_pickups()
	# Wait one physics step so Jolt flushes relocated checkpoint pads before grounding surface props.
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	_ground_surface_props()
	_ground_brazier_pillars()
	_snap_centipedes_to_surface()
	# Keep WorldEnvironment processing active so cavern brightness stays normal; only strip
	# its dirlight list and any references to our managed Omni/Spot lights.
	var cleared_env_refs: int = 0
	if _world_env and is_instance_valid(_world_env):
		if _world_env.get("_all_dirlights_in_level") is Array:
			_world_env._all_dirlights_in_level.clear()
			cleared_env_refs += 1
		cleared_env_refs += _clear_light_containers_on_node(_world_env, false)
	var stripped_autoload_refs: int = _strip_autoload_light_refs()
	_collect_managed_lights()
	_update_camera_lights()
	print("[AshRace] Managed lights: %d (cleared %d WorldEnvironment light refs, stripped %d autoload light refs)" % [_managed_lights.size(), cleared_env_refs, stripped_autoload_refs])
	print("[AshRace] Batched %d static pieces into %d MultiMesh chunks" % [_batched_piece_count, _batched_chunk_count])

func _clear_light_containers_on_node(node: Node, clear_by_name: bool) -> int:
	var cleared: int = 0
	for raw_prop in node.get_property_list():
		var prop: Dictionary = raw_prop
		var prop_name: String = String(prop.get("name", ""))
		var prop_type: int = int(prop.get("type", TYPE_NIL))
		if prop_type != TYPE_ARRAY and prop_type != TYPE_DICTIONARY:
			continue
		var usage: int = int(prop.get("usage", 0))
		if (usage & PROPERTY_USAGE_SCRIPT_VARIABLE) == 0 and not prop_name.to_lower().contains("light"):
			continue
		var name_match: bool = clear_by_name and prop_name.to_lower().contains("light")
		var val: Variant = node.get(prop_name)
		if val is Array:
			var arr: Array = val
			if name_match and not arr.is_empty():
				cleared += arr.size()
				arr.clear()
			else:
				for i in range(arr.size() - 1, -1, -1):
					var item: Variant = arr[i]
					if (item is OmniLight3D or item is SpotLight3D) and is_instance_valid(item) and is_ancestor_of(item):
						arr.remove_at(i)
						cleared += 1
		elif val is Dictionary:
			var dict: Dictionary = val
			if name_match and not dict.is_empty():
				cleared += dict.size()
				dict.clear()
			else:
				var keys_to_erase: Array = []
				for k in dict.keys():
					var v: Variant = dict[k]
					var k_hit: bool = ((k is OmniLight3D or k is SpotLight3D) and is_instance_valid(k) and is_ancestor_of(k))
					var v_hit: bool = ((v is OmniLight3D or v is SpotLight3D) and is_instance_valid(v) and is_ancestor_of(v))
					if k_hit or v_hit:
						keys_to_erase.append(k)
				for ek in keys_to_erase:
					dict.erase(ek)
					cleared += 1
	return cleared

func _strip_autoload_light_refs() -> int:
	var root_node: Window = get_tree().root if get_tree() != null else null
	if root_node == null:
		return 0
	var cur_scene: Node = get_tree().current_scene
	var removed_total: int = 0
	for ch in root_node.get_children():
		if ch == null or not is_instance_valid(ch):
			continue
		if ch == self or ch == cur_scene:
			continue
		var cname: String = String(ch.name)
		if cname.begins_with("AshRace"):
			continue
		var node_removed: int = _clear_light_containers_on_node(ch, false)
		for sub in ch.get_children():
			if sub != null and is_instance_valid(sub):
				node_removed += _clear_light_containers_on_node(sub, false)
		if node_removed > 0:
			removed_total += node_removed
			print("[AshRace] Stripped %d Light3D refs from autoload '%s'" % [node_removed, cname])
	return removed_total

func _process(delta: float) -> void:
	if _managed_lights.is_empty():
		return
	_light_cull_accum += delta
	if _light_cull_accum < 0.10:
		return
	_light_cull_accum = 0.0
	_update_camera_lights()

func _collect_managed_lights() -> void:
	_managed_lights.clear()
	_desired_light_vis.clear()
	_light_tiers.clear()
	_scan_lights_recursive(self)

func _classify_light_tier(light: Light3D) -> String:
	var ft: int = int(light.get_meta("finish_tier", 0))
	if ft == 1:
		return "finish1"
	if ft == 2:
		return "finish2"
	var lname: String = String(light.name)
	var meta_tier: String = String(light.get_meta("light_tier", ""))
	if lname == "BiomeAmbientWash" or meta_tier == "ambient":
		return "ambient"
	if lname == "BiomeBrazierLight" or meta_tier == "brazier":
		return "brazier"
	var anc: Node = light.get_parent()
	while anc != null and anc != self:
		var aname: String = String(anc.name)
		if aname.begins_with("CheckpointGroup_"):
			return "checkpoint"
		if aname == "BiomeAccentLight":
			return "brazier"
		if aname == "FinishGoal":
			return "finish2"
		anc = anc.get_parent()
	return "other"

func _scan_lights_recursive(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	var nname: String = String(node.name)
	if nname == "Climber" or nname == "RaceCentipede" or nname == "AshRaceSpectatorCamera" or nname == "SpectateFillLight":
		return
	if node is Light3D and not (node is DirectionalLight3D):
		var light_node: Light3D = node
		_managed_lights.append(light_node)
		_light_tiers[light_node.get_instance_id()] = _classify_light_tier(light_node)
		var cb: Callable = _on_managed_light_visibility_changed.bind(light_node)
		if not light_node.visibility_changed.is_connected(cb):
			light_node.visibility_changed.connect(cb)
	for ch in node.get_children():
		_scan_lights_recursive(ch)

func _set_managed_light_visible(light: Light3D, want_vis: bool) -> void:
	var lid: int = light.get_instance_id()
	_desired_light_vis[lid] = want_vis
	if light.visible != want_vis:
		_setting_light_vis = true
		light.visible = want_vis
		_setting_light_vis = false

func _on_managed_light_visibility_changed(light: Light3D) -> void:
	if _setting_light_vis or not is_inside_tree():
		return
	if light == null or not is_instance_valid(light):
		return
	var lid: int = light.get_instance_id()
	if not _desired_light_vis.has(lid):
		return
	var want_vis: bool = bool(_desired_light_vis[lid])
	if light.visible != want_vis:
		if _external_flip_logs < 5:
			_external_flip_logs += 1
			print("[AshRace] Restored external visibility flip on '%s' (%s -> %s)" % [String(light.name), str(light.visible), str(want_vis)])
		_setting_light_vis = true
		light.visible = want_vis
		_setting_light_vis = false

func _update_camera_lights() -> void:
	var vp: Viewport = get_viewport()
	var cam: Camera3D = vp.get_camera_3d() if vp != null else null
	var ref_pos: Vector3 = Vector3.ZERO
	if cam != null and is_instance_valid(cam):
		ref_pos = cam.global_position
	elif Game and Game.climber != null and is_instance_valid(Game.climber):
		ref_pos = Game.climber.global_position
	var finish_tier1_sq: float = 2400.0 * 2400.0
	var finish_tier2_sq: float = 1100.0 * 1100.0
	var ambient_dist_sq: float = 1300.0 * 1300.0
	var brazier_dist_sq: float = 1050.0 * 1050.0
	var checkpoint_dist_sq: float = 1050.0 * 1050.0
	var max_dist_sq: float = 650.0 * 650.0
	var omni_candidates: Array = []
	var spot_candidates: Array = []
	for light in _managed_lights:
		if light == null or not is_instance_valid(light):
			continue
		var d_sq: float = light.global_position.distance_squared_to(ref_pos)
		var lid: int = light.get_instance_id()
		var tier: String = String(_light_tiers.get(lid, "other"))
		if tier == "finish1":
			_set_managed_light_visible(light, d_sq <= finish_tier1_sq)
			continue
		if tier == "finish2":
			_set_managed_light_visible(light, d_sq <= finish_tier2_sq)
			continue
		if tier == "ambient":
			_set_managed_light_visible(light, d_sq <= ambient_dist_sq)
			continue
		if tier == "brazier":
			_set_managed_light_visible(light, d_sq <= brazier_dist_sq)
			continue
		if tier == "checkpoint":
			_set_managed_light_visible(light, d_sq <= checkpoint_dist_sq)
			continue
		if d_sq > max_dist_sq:
			_set_managed_light_visible(light, false)
			continue
		var score: float = d_sq
		if light.visible:
			score *= 0.85
		var entry: Dictionary = {"light": light, "score": score}
		if light is OmniLight3D:
			omni_candidates.append(entry)
		elif light is SpotLight3D:
			spot_candidates.append(entry)
		else:
			_set_managed_light_visible(light, false)
	var sort_by_score := func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["score"]) < float(b["score"])
	omni_candidates.sort_custom(sort_by_score)
	spot_candidates.sort_custom(sort_by_score)
	var omni_limit: int = 96
	for i in omni_candidates.size():
		var ol_entry: Dictionary = omni_candidates[i]
		var ol: Light3D = ol_entry["light"]
		var want_omni: bool = i < omni_limit
		_set_managed_light_visible(ol, want_omni)
	var spot_limit: int = 32
	for i in spot_candidates.size():
		var sl_entry: Dictionary = spot_candidates[i]
		var sl: Light3D = sl_entry["light"]
		var want_spot: bool = i < spot_limit
		_set_managed_light_visible(sl, want_spot)

func arm_finish() -> void:
	_finish_armed = true

func _physics_process(delta: float) -> void:
	if Game.climber == null:
		return
	_maintain_centipedes(delta)

# --- Native Centipede AI tuning & gentle stuck / bounds maintenance (NO air-dragging or 420m teleport trap!) ---

func _tune_centipede(centipede: Node3D) -> void:
	var pf := centipede.get_node_or_null("Pathfinder")
	if pf == null:
		return
	# Slightly widen step/ray tolerances so the native 3D surface pathfinder glides smoothly over
	# procedural rock seams, bridge lips, and tighter arches without snagging.
	if pf.get("ray1_length") != null:
		pf.ray1_length = 1.35
	if pf.get("ray2_length") != null:
		pf.ray2_length = 2.25
	if pf.get("ray3_length") != null:
		pf.ray3_length = 6.0
	if pf.get("neighbor_step_search_scale") != null:
		pf.neighbor_step_search_scale = 2.1
	if pf.get("follow_path_height") != null:
		pf.follow_path_height = 1.35

func _stop_node_audio_recursive(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node is AudioStreamPlayer3D and node.playing:
		node.stop()
	elif node is AudioStreamPlayer and node.playing:
		node.stop()
	for ch in node.get_children():
		_stop_node_audio_recursive(ch)

func _set_centipede_dormant(centipede: Node3D, dormant: bool) -> void:
	if centipede == null or not is_instance_valid(centipede):
		return
	var cid: int = centipede.get_instance_id()
	_centipede_dormant[cid] = dormant
	var target_mode: Node.ProcessMode = Node.PROCESS_MODE_DISABLED if dormant else Node.PROCESS_MODE_INHERIT
	centipede.process_mode = target_mode
	centipede.visible = not dormant
	if dormant:
		_stop_node_audio_recursive(centipede)
	var sections: Variant = centipede.get("_body_sections")
	if sections is Array:
		var sec_arr: Array = sections
		for sec in sec_arr:
			if sec != null and sec.root != null and is_instance_valid(sec.root):
				var sroot: Node = sec.root
				if sroot != centipede and not centipede.is_ancestor_of(sroot):
					if sroot is Node3D:
						(sroot as Node3D).visible = not dormant
					sroot.process_mode = target_mode
	if not dormant:
		var mon: Dictionary = _centipede_monitors.get(cid, {"last_pos": centipede.global_position, "stuck_time": 0.0, "cooldown": 0.0})
		mon["last_pos"] = centipede.global_position
		mon["stuck_time"] = 0.0
		mon["cooldown"] = 4.0
		_centipede_monitors[cid] = mon
		var pf: Node = centipede.get_node_or_null("Pathfinder")
		if pf != null and pf.get("pathing_misses_in_a_row") != null:
			pf.pathing_misses_in_a_row = 0

func _snap_centipedes_to_surface() -> void:
	var space := get_world_3d().direct_space_state
	if space == null:
		return
	var spawn_pos: Vector3 = layout.get("spawn", Vector3.ZERO)
	for centipede in _centipedes:
		if centipede == null or not is_instance_valid(centipede):
			continue
		var pos := centipede.global_position
		var snapped := _find_surface_near(space, pos, 28.0)
		if snapped != Vector3.INF:
			centipede.global_position = snapped
			centipede.set_meta("race_spawn", snapped)
			if centipede.get("original_global_position") != null:
				centipede.original_global_position = snapped
		centipede.set_meta("initial_spawn", centipede.global_position)
		_centipede_monitors[centipede.get_instance_id()] = {
			"last_pos": centipede.global_position,
			"stuck_time": 0.0,
			"cooldown": 0.0,
		}
		if spawn_pos.y - centipede.global_position.y > CENTIPEDE_WAKE_DEPTH_LEAD:
			_set_centipede_dormant(centipede, true)

func _find_surface_near(space: PhysicsDirectSpaceState3D, origin: Vector3, max_dist: float) -> Vector3:
	# Probe radially outward toward the continuous outer cavern wall first, then downward and sideways.
	var radial := Vector3(origin.x, 0.0, origin.z)
	var out_dir := radial.normalized() if radial.length() > 1.0 else Vector3.RIGHT
	var dirs: Array[Vector3] = [
		out_dir,
		Vector3.DOWN,
		Vector3(-out_dir.z, 0.0, out_dir.x),
		Vector3(out_dir.z, 0.0, -out_dir.x),
		-out_dir,
	]
	for dir in dirs:
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(origin, origin + dir * max_dist, 1))
		if not hit.is_empty():
			return Vector3(hit["position"]) + Vector3(hit["normal"]) * 1.4
	return Vector3.INF

func _pick_centipede_leapfrog_spot(space: PhysicsDirectSpaceState3D, player_pos: Vector3, bound_radius: float, finish_y: float) -> Vector3:
	var min_y: float = finish_y + 200.0
	var target_y: float = maxf(finish_y + 220.0, player_pos.y - CENTIPEDE_LEAPFROG_BELOW)
	var p_center: Vector2 = _local_center_near(player_pos)
	var p_off: Vector2 = Vector2(player_pos.x - p_center.x, player_pos.z - p_center.y)
	var opposite_a: float = atan2(-p_off.y, -p_off.x) if p_off.length_squared() > 4.0 else randf_range(0.0, TAU)
	var t_center: Vector2 = _local_center_near(Vector3(0.0, target_y, 0.0))
	var player_eye: Vector3 = player_pos + Vector3(0.0, 1.4, 0.0)
	var fallback_spot: Vector3 = Vector3.INF
	var angle_offsets: Array[float] = [0.0, 0.25, -0.25, 0.55, -0.55, 0.90, -0.90, 1.30, -1.30]
	var y_offsets: Array[float] = [0.0, -45.0, 45.0]
	for y_off in y_offsets:
		var probe_y: float = maxf(min_y, target_y + y_off)
		for a_off in angle_offsets:
			var a: float = opposite_a + a_off
			var inner: Vector3 = Vector3(t_center.x, probe_y, t_center.y)
			var outer: Vector3 = Vector3(t_center.x + cos(a) * (bound_radius + 32.0), probe_y, t_center.y + sin(a) * (bound_radius + 32.0))
			var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(inner, outer, 1))
			if hit.is_empty():
				continue
			var spot: Vector3 = Vector3(hit["position"]) + Vector3(hit["normal"]) * 1.5
			if fallback_spot == Vector3.INF:
				fallback_spot = spot
			var los_hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(player_eye, spot, 1))
			if not los_hit.is_empty() and Vector3(los_hit["position"]).distance_squared_to(spot) > 9.0:
				return spot
	if fallback_spot != Vector3.INF:
		return fallback_spot
	var fb_r: float = minf(bound_radius * 0.72, 95.0)
	return Vector3(t_center.x + cos(opposite_a) * fb_r, target_y, t_center.y + sin(opposite_a) * fb_r)

func _maintain_centipedes(delta: float) -> void:
	if not Game.climber.visible:
		return
	var space := get_world_3d().direct_space_state
	var spawn: Vector3 = layout.get("spawn", Vector3.ZERO)
	var bound_radius: float = float(layout.get("max_radius", float(layout["shaft_radius"]) + 12.0))
	var bottom_y: float = float(layout.get("bottom_y", -3000.0))
	var finish_pos: Vector3 = layout.get("finish_position", Vector3(0.0, bottom_y + 8.0, 0.0))
	var finish_y: float = finish_pos.y
	var player_pos: Vector3 = Game.climber.global_position

	for centipede in _centipedes:
		if centipede == null or not is_instance_valid(centipede):
			continue
		var pos := centipede.global_position
		var home: Vector3 = centipede.get_meta("race_spawn", pos)
		var cid: int = centipede.get_instance_id()
		if bool(_centipede_dormant.get(cid, false)):
			if (player_pos.y - pos.y) <= CENTIPEDE_WAKE_DEPTH_LEAD:
				_set_centipede_dormant(centipede, false)
			else:
				continue
		var lf_cd: float = float(_centipede_leapfrog_cd.get(cid, 0.0))
		if lf_cd > 0.0:
			lf_cd = maxf(0.0, lf_cd - delta)
			_centipede_leapfrog_cd[cid] = lf_cd
		if not _centipede_grace.has(cid) and lf_cd <= 0.0 and space != null:
			if (pos.y - player_pos.y) > CENTIPEDE_LEAPFROG_LEAD:
				if (player_pos.y - finish_y) > CENTIPEDE_LEAPFROG_FINISH_STOP:
					var dest: Vector3 = _pick_centipede_leapfrog_spot(space, player_pos, bound_radius, finish_y)
					_teleport_centipede(centipede, dest)
					centipede.set_meta("race_spawn", dest)
					_centipede_monitors[cid] = {
						"last_pos": dest,
						"stuck_time": 0.0,
						"cooldown": 10.0,
					}
					_centipede_leapfrog_cd[cid] = CENTIPEDE_LEAPFROG_COOLDOWN
					continue
		var dist_to_player: float = pos.distance_to(player_pos)

		# Only keep centipedes off the spawn overlook itself and inside the cave bounds — NEVER trap them below -420m!
		var on_spawn_pad := pos.y > -35.0 or pos.distance_to(spawn) < 55.0
		var flat_r := Vector2(pos.x, pos.z).length()
		var left_cave := flat_r > bound_radius + 16.0 or pos.y < bottom_y - 4.0 or pos.y > float(layout.get("top_y", 64.0)) + 10.0
		if on_spawn_pad or left_cave:
			_teleport_centipede(centipede, home)
			continue

		if _centipede_grace.has(cid):
			var grace: Dictionary = _centipede_grace[cid]
			var rem_sec := float(int(grace["until_ms"]) - Time.get_ticks_msec()) * 0.001
			if rem_sec <= 0.0:
				_centipede_grace.erase(cid)
			else:
				if not (centipede.get("_current_state") is _CentipedeGraceRetreatState):
					var cp: Vector3 = grace["checkpoint"]
					var tgt: Vector3 = grace["target"]
					centipede.set_state(_CentipedeGraceRetreatState.new(self, cp, tgt, rem_sec))
				continue

		# Gentle stuck-recovery: ONLY trigger when genuinely stuck for >22s or repeated pathing misses,
		# and NEVER rubberband while right next to the player (<28m).
		var mon: Dictionary = _centipede_monitors.get(cid, {"last_pos": pos, "stuck_time": 0.0, "cooldown": 0.0})
		mon["cooldown"] = maxf(0.0, float(mon["cooldown"]) - delta)
		if pos.distance_to(mon["last_pos"]) > 1.4:
			mon["last_pos"] = pos
			mon["stuck_time"] = 0.0
		else:
			mon["stuck_time"] = float(mon["stuck_time"]) + delta
		_centipede_monitors[cid] = mon

		if float(mon["cooldown"]) > 0.0 or space == null:
			continue
		var pf := centipede.get_node_or_null("Pathfinder")
		var misses: int = int(pf.pathing_misses_in_a_row) if (pf and pf.get("pathing_misses_in_a_row") != null) else 0
		var in_progress: bool = bool(pf.path_finding_in_progress) if (pf and pf.get("path_finding_in_progress") != null) else false
		var truly_stuck := (misses >= 6) or (float(mon["stuck_time"]) >= 22.0 and not in_progress)
		if truly_stuck and dist_to_player > 28.0 and player_pos.y < -100.0:
			var target_spot := _pick_centipede_unstuck_spot(space, player_pos, bound_radius)
			if target_spot != Vector3.INF:
				_teleport_centipede(centipede, target_spot)
				mon["last_pos"] = target_spot
				mon["stuck_time"] = 0.0
				mon["cooldown"] = 18.0
				_centipede_monitors[cid] = mon

func _pick_centipede_unstuck_spot(space: PhysicsDirectSpaceState3D, player_pos: Vector3, bound_radius: float) -> Vector3:
	# Find an open climbable outer-wall spot ~50–75m away from the player (preferring below/beside them).
	var base_a := atan2(player_pos.z, player_pos.x)
	var offsets := [1.1, -1.1, 1.8, -1.8, 0.55, -0.55]
	for off in offsets:
		var a := base_a + float(off)
		var probe_y := minf(-120.0, player_pos.y - 25.0)
		var inner := Vector3(cos(a) * (bound_radius * 0.45), probe_y, sin(a) * (bound_radius * 0.45))
		var outer := Vector3(cos(a) * (bound_radius + 14.0), probe_y, sin(a) * (bound_radius + 14.0))
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(inner, outer, 1))
		if not hit.is_empty():
			var spot := Vector3(hit["position"]) + Vector3(hit["normal"]) * 1.5
			if spot.distance_to(player_pos) > 35.0:
				return spot
	return Vector3.INF

func _teleport_centipede(centipede: Node3D, dest: Vector3) -> void:
	var pf := centipede.get_node_or_null("Pathfinder")
	if pf and pf.get("pathing_misses_in_a_row") != null:
		pf.pathing_misses_in_a_row = 0
	if centipede.has_method("try_to_teleport_to_location"):
		centipede.try_to_teleport_to_location(dest)
	else:
		_relocate_centipede_cleanly(centipede, dest)

func _respawn_centipede_radius() -> float:
	var diff: int = int(layout.get("difficulty", 1))
	if diff == 0:
		return 500.0
	if diff == 2:
		return 375.0
	return 250.0

func _pick_previous_band_centipede_spot(space: PhysicsDirectSpaceState3D, checkpoint_pos: Vector3, slot_idx: int) -> Vector3:
	var spawn: Vector3 = layout.get("spawn", Vector3.ZERO)
	var bound_radius: float = float(layout.get("max_radius", float(layout.get("shaft_radius", 120.0)) + 12.0))
	var bottom_y: float = float(layout.get("bottom_y", -3000.0))

	# Respawning on the top spawn overlook: push centipede safely back down to ~460m below spawn.
	if checkpoint_pos.y >= -100.0:
		var deep_y: float = maxf(bottom_y + 120.0, -460.0)
		var c_deep: Vector2 = _local_center_near(Vector3(0.0, deep_y, 0.0))
		var base_a: float = float(slot_idx) * PI + 0.65
		if space != null:
			for k in 6:
				var a: float = base_a + float(k) * 0.55
				var inner: Vector3 = Vector3(c_deep.x, deep_y, c_deep.y)
				var outer: Vector3 = Vector3(c_deep.x + cos(a) * (bound_radius + 24.0), deep_y, c_deep.y + sin(a) * (bound_radius + 24.0))
				var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(inner, outer, 1))
				if not hit.is_empty():
					return Vector3(hit["position"]) + Vector3(hit["normal"]) * 1.5
		var fb_r: float = minf(bound_radius * 0.65, 64.0)
		return Vector3(c_deep.x + cos(base_a) * fb_r, deep_y, c_deep.y + sin(base_a) * fb_r)

	# Find the closest checkpoint band strictly above the player's respawn band (>80m higher skips sibling checkpoints in the same band).
	var prev_band_y: float = INF
	for raw_entry in _checkpoint_entries:
		var entry: Dictionary = raw_entry
		var stand: Vector3 = entry.get("stand", Vector3.ZERO)
		if stand.y > checkpoint_pos.y + 80.0 and stand.y < prev_band_y:
			prev_band_y = stand.y

	if prev_band_y < INF:
		var band_entries: Array = []
		for raw_entry in _checkpoint_entries:
			var entry: Dictionary = raw_entry
			var stand: Vector3 = entry.get("stand", Vector3.ZERO)
			if absf(stand.y - prev_band_y) <= 60.0:
				band_entries.append(entry)
		if not band_entries.is_empty():
			var chosen: Dictionary = band_entries[slot_idx % band_entries.size()]
			var chosen_stand: Vector3 = chosen.get("stand", Vector3.ZERO)
			var probe_origin: Vector3 = chosen_stand + Vector3(0.0, 5.0, 0.0)
			if space != null:
				var snapped: Vector3 = _find_surface_near(space, probe_origin, 32.0)
				if snapped != Vector3.INF and snapped.y <= -48.0 and snapped.distance_to(spawn) >= 65.0:
					return snapped
				var c_band: Vector2 = chosen.get("center", _local_center_near(chosen_stand))
				var a_out: float = atan2(chosen_stand.z - c_band.y, chosen_stand.x - c_band.x) + float(slot_idx) * 0.45
				var inner_b: Vector3 = Vector3(c_band.x, prev_band_y, c_band.y)
				var outer_b: Vector3 = Vector3(c_band.x + cos(a_out) * (bound_radius + 24.0), prev_band_y, c_band.y + sin(a_out) * (bound_radius + 24.0))
				var hit_b: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(inner_b, outer_b, 1))
				if not hit_b.is_empty():
					var cand_b: Vector3 = Vector3(hit_b["position"]) + Vector3(hit_b["normal"]) * 1.5
					if cand_b.y <= -48.0 and cand_b.distance_to(spawn) >= 65.0:
						return cand_b
			return Vector3(chosen_stand.x, minf(-55.0, chosen_stand.y + 4.0), chosen_stand.z)

	# No previous checkpoint band above (respawning at Band 1): move upward to upper-shaft wall safely below spawn overlook.
	var upper_y: float = clampf(checkpoint_pos.y + 160.0, checkpoint_pos.y + 100.0, -75.0)
	var c_up: Vector2 = _local_center_near(Vector3(0.0, upper_y, 0.0))
	var up_base_a: float = float(slot_idx) * PI + 0.9
	if space != null:
		for k in 8:
			var a: float = up_base_a + float(k) * 0.65
			var inner_u: Vector3 = Vector3(c_up.x, upper_y, c_up.y)
			var outer_u: Vector3 = Vector3(c_up.x + cos(a) * (bound_radius + 24.0), upper_y, c_up.y + sin(a) * (bound_radius + 24.0))
			var hit_u: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(inner_u, outer_u, 1))
			if not hit_u.is_empty():
				var cand_u: Vector3 = Vector3(hit_u["position"]) + Vector3(hit_u["normal"]) * 1.5
				if cand_u.distance_to(spawn) >= 65.0 and cand_u.distance_to(checkpoint_pos) >= 60.0:
					return cand_u
	var up_r: float = minf(bound_radius * 0.65, 62.0)
	return Vector3(c_up.x + cos(up_base_a) * up_r, upper_y, c_up.y + sin(up_base_a) * up_r)

func begin_respawn_centipede_grace(checkpoint_pos: Vector3, _duration: float = RESPAWN_CENTIPEDE_GRACE_SECONDS, enforce_clearance: bool = false) -> int:
	if not enforce_clearance:
		return 0
	var spawn_pos: Vector3 = layout.get("spawn", Vector3.ZERO)
	var at_initial_spawn: bool = (checkpoint_reached_index < 0) or (checkpoint_pos.distance_to(spawn_pos) < 12.0)
	if at_initial_spawn:
		var reset_count: int = 0
		for centipede in _centipedes:
			if centipede == null or not is_instance_valid(centipede):
				continue
			var cid: int = centipede.get_instance_id()
			var init_pos: Vector3 = centipede.get_meta("initial_spawn", centipede.get_meta("race_spawn", centipede.global_position))
			_centipede_grace.erase(cid)
			_teleport_centipede(centipede, init_pos)
			centipede.set_meta("race_spawn", init_pos)
			_centipede_monitors[cid] = {
				"last_pos": init_pos,
				"stuck_time": 0.0,
				"cooldown": 4.0,
			}
			_centipede_leapfrog_cd[cid] = 0.0
			var should_dormant: bool = (spawn_pos.y - init_pos.y) > CENTIPEDE_WAKE_DEPTH_LEAD
			_set_centipede_dormant(centipede, should_dormant)
			reset_count += 1
		return reset_count

	var world3d := get_world_3d()
	var space: PhysicsDirectSpaceState3D = world3d.direct_space_state if world3d != null else null
	var check_radius: float = _respawn_centipede_radius()
	var relocated: int = 0

	for centipede in _centipedes:
		if centipede == null or not is_instance_valid(centipede):
			continue
		var cid: int = centipede.get_instance_id()
		if bool(_centipede_dormant.get(cid, false)):
			continue
		var head_dist: float = centipede.global_position.distance_to(checkpoint_pos)
		var body_dist: float = _centipede_min_body_dist(centipede, checkpoint_pos)
		if head_dist > check_radius and body_dist > check_radius:
			continue

		var dest: Vector3 = _pick_previous_band_centipede_spot(space, checkpoint_pos, relocated)
		_centipede_grace.erase(cid)
		_teleport_centipede(centipede, dest)
		centipede.set_meta("race_spawn", dest)
		_centipede_monitors[cid] = {
			"last_pos": dest,
			"stuck_time": 0.0,
			"cooldown": 8.0,
		}
		_centipede_leapfrog_cd[cid] = 4.0
		relocated += 1

	return relocated

func _centipede_min_body_dist(centipede: Node3D, point: Vector3) -> float:
	var best := INF
	var sections = centipede.get("_body_sections")
	if sections is Array:
		for sec in sections:
			if sec != null and sec.root != null and is_instance_valid(sec.root):
				best = minf(best, sec.root.global_position.distance_to(point))
	return best

func _relocate_centipede_cleanly(centipede: Node3D, dest: Vector3) -> void:
	centipede.global_position = dest
	var hist = centipede.get("_previous_head_transforms_over_distance")
	if hist is Array:
		hist.clear()
	var sections = centipede.get("_body_sections")
	if sections is Array:
		for sec in sections:
			if sec != null and sec.root != null and is_instance_valid(sec.root):
				sec.root.global_position = dest

func _local_center_near(pos: Vector3) -> Vector2:
	var best_center := Vector2.ZERO
	var best_dy := INF
	for entry in _checkpoint_entries:
		var stand: Vector3 = entry.get("stand", Vector3.ZERO)
		var dy := absf(stand.y - pos.y)
		if dy < best_dy:
			best_dy = dy
			best_center = entry.get("center", Vector2.ZERO)
	return best_center

func pick_centipede_grace_target(checkpoint_pos: Vector3, centipede_pos: Vector3) -> Vector3:
	var world3d := get_world_3d()
	var space: PhysicsDirectSpaceState3D = world3d.direct_space_state if world3d != null else null
	var spawn: Vector3 = layout.get("spawn", Vector3.ZERO)
	var bound_radius: float = float(layout.get("max_radius", float(layout.get("shaft_radius", 120.0)) + 12.0))
	var bottom_y: float = float(layout.get("bottom_y", -3000.0))
	var max_safe_y := -48.0
	var center_xz := _local_center_near(checkpoint_pos)

	if checkpoint_pos.y > -55.0:
		# Respawning on/near the top overlook: pick a random upper-shaft wall spot safely below the overlook.
		if space != null:
			for _i in range(12):
				var a := randf_range(0.0, TAU)
				var probe_y := randf_range(-105.0, -56.0)
				var inner := Vector3(center_xz.x, probe_y, center_xz.y)
				var outer := Vector3(center_xz.x + cos(a) * (bound_radius + 18.0), probe_y, center_xz.y + sin(a) * (bound_radius + 18.0))
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(inner, outer, 1))
				if not hit.is_empty():
					var cand := Vector3(hit["position"]) + Vector3(hit["normal"]) * 1.5
					if cand.distance_to(spawn) >= 65.0 and cand.distance_to(checkpoint_pos) >= 40.0:
						return cand
		var fb_a := randf_range(0.0, TAU)
		return Vector3(center_xz.x + cos(fb_a) * minf(bound_radius * 0.65, 58.0), -78.0, center_xz.y + sin(fb_a) * minf(bound_radius * 0.65, 58.0))

	# Cast in random upward directions from open air slightly above/inward of the checkpoint so vertical,
	# ring, and slanted caverns all yield real climbable surfaces upward of the checkpoint.
	if space != null:
		var air_origin := Vector3(
			lerpf(checkpoint_pos.x, center_xz.x, 0.35),
			minf(max_safe_y - 4.0, checkpoint_pos.y + 8.0),
			lerpf(checkpoint_pos.z, center_xz.y, 0.35)
		)
		for _i in range(14):
			var az := randf_range(0.0, TAU)
			var elev := randf_range(0.42, 1.15)
			var horiz := cos(elev)
			var dir := Vector3(cos(az) * horiz, sin(elev), sin(az) * horiz).normalized()
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(air_origin, air_origin + dir * 155.0, 1))
			if not hit.is_empty():
				var cand := Vector3(hit["position"]) + Vector3(hit["normal"]) * 1.5
				if cand.y >= checkpoint_pos.y + 18.0 and cand.y <= max_safe_y and cand.distance_to(checkpoint_pos) >= 34.0 and cand.distance_to(spawn) >= 65.0 and cand.distance_to(centipede_pos) >= 16.0:
					return cand

		for _j in range(10):
			var a := randf_range(0.0, TAU)
			var probe_y := clampf(checkpoint_pos.y + randf_range(38.0, 92.0), bottom_y + 40.0, max_safe_y)
			var inner := Vector3(center_xz.x, probe_y, center_xz.y)
			var outer := Vector3(center_xz.x + cos(a) * (bound_radius + 18.0), probe_y, center_xz.y + sin(a) * (bound_radius + 18.0))
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(inner, outer, 1))
			if not hit.is_empty():
				var cand := Vector3(hit["position"]) + Vector3(hit["normal"]) * 1.5
				if cand.distance_to(checkpoint_pos) >= 30.0 and cand.distance_to(spawn) >= 65.0:
					return cand

	var fallback_a := randf_range(0.0, TAU)
	var fallback_y := clampf(checkpoint_pos.y + randf_range(44.0, 76.0), bottom_y + 40.0, max_safe_y)
	var fallback_r := minf(bound_radius * 0.65, 58.0)
	return Vector3(center_xz.x + cos(fallback_a) * fallback_r, fallback_y, center_xz.y + sin(fallback_a) * fallback_r)

func _pick_centipede_clearance_spot(space: PhysicsDirectSpaceState3D, checkpoint_pos: Vector3, fallback_target: Vector3) -> Vector3:
	if space == null:
		return fallback_target
	var spawn: Vector3 = layout.get("spawn", Vector3.ZERO)
	var max_safe_y := -48.0
	var center_xz := _local_center_near(checkpoint_pos)
	var air_origin := Vector3(
		lerpf(checkpoint_pos.x, center_xz.x, 0.35),
		minf(max_safe_y - 4.0, checkpoint_pos.y + 8.0),
		lerpf(checkpoint_pos.z, center_xz.y, 0.35)
	)
	for _i in range(12):
		var az := randf_range(0.0, TAU)
		var elev := randf_range(0.50, 1.20)
		var horiz := cos(elev)
		var dir := Vector3(cos(az) * horiz, sin(elev), sin(az) * horiz).normalized()
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(air_origin, air_origin + dir * 72.0, 1))
		if not hit.is_empty():
			var cand := Vector3(hit["position"]) + Vector3(hit["normal"]) * 1.5
			if cand.y >= checkpoint_pos.y + 14.0 and cand.y <= max_safe_y and cand.distance_to(checkpoint_pos) >= 24.0 and cand.distance_to(spawn) >= 65.0:
				return cand
	return fallback_target

# --- Opening Cavern Ambient Brightness fading smoothly over 60 seconds to subterranean darkness ---

func _add_environment() -> void:
	_base_fog_density = float(layout["fog"])
	var env: Node = load("res://scenes/world_environment.tscn").instantiate()
	if env.get("dist_below_player_origin_dir_light_should_be_enabled") != null:
		env.dist_below_player_origin_dir_light_should_be_enabled = 100000.0
	add_child(env)
	if env is WorldEnvironment:
		_world_env = env
		if _world_env.environment:
			_world_env.environment = _world_env.environment.duplicate()

	update_opening_lighting(0.0)

func update_opening_lighting(elapsed_race_time: float) -> void:
	var t := clampf(elapsed_race_time / OPENING_LIGHT_FADE_SECONDS, 0.0, 1.0)
	var s := t * t * (3.0 - 2.0 * t)
	if _world_env and is_instance_valid(_world_env) and _world_env.environment:
		var e: Environment = _world_env.environment
		e.background_color = Color(0.06, 0.055, 0.05).lerp(Color(0.01, 0.009, 0.008), s)
		e.ambient_light_color = Color(0.46, 0.45, 0.43).lerp(Color(0.33, 0.33, 0.33), s)
		e.ambient_light_energy = lerpf(0.85, 0.18, s)
		e.fog_density = lerpf(_base_fog_density * 0.65, _base_fog_density, s)

func _add_closed_collision() -> void:
	var radius: float = float(layout.get("max_radius", float(layout["shaft_radius"]) + 12.0))
	var top: float = layout["top_y"]
	var bottom: float = layout["bottom_y"]
	var height: float = top - bottom + 8.0
	var mid_y: float = (top + bottom) * 0.5
	for i in 24:
		var angle := TAU * float(i) / 24.0
		_box(
			Vector3(cos(angle) * (radius + 10.0), mid_y, sin(angle) * (radius + 10.0)),
			Vector3(8.0, height, TAU * (radius + 10.0) / 24.0 + 6.0),
			Vector3(0.0, -angle, 0.0)
		)
	_box(Vector3(0.0, top + 2.0, 0.0), Vector3(radius * 2.5, 4.0, radius * 2.5), Vector3.ZERO)
	_box(Vector3(0.0, bottom - 2.0, 0.0), Vector3(radius * 2.5, 4.0, radius * 2.5), Vector3.ZERO)

func _add_landing(landing: Dictionary) -> void:
	_box(landing["position"], landing["size"], Vector3(0.0, float(landing["yaw"]), 0.0))

func _load_packed(path: String) -> PackedScene:
	if _packed_cache.has(path):
		return _packed_cache[path]
	if not ResourceLoader.exists(path):
		_packed_cache[path] = null
		return null
	var packed: PackedScene = load(path)
	_packed_cache[path] = packed
	return packed

func _piece_world_transform(piece: Dictionary) -> Transform3D:
	if piece.has("transform"):
		var xf: Transform3D = piece["transform"]
		return xf
	var pos: Vector3 = piece["position"]
	var rot: Vector3 = piece["rotation"]
	var sp: Variant = piece["scale"]
	var svec: Vector3 = sp if sp is Vector3 else Vector3.ONE * float(sp)
	return Transform3D(Basis.from_euler(rot) * Basis.from_scale(svec), pos)

func _relative_transform(root_node: Node3D, target_node: Node3D) -> Transform3D:
	var xf: Transform3D = Transform3D.IDENTITY
	var cur: Node = target_node
	while cur != null and cur != root_node:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf

func _collect_batch_template_nodes(root_node: Node3D, node: Node, meshes: Array, cols: Array) -> bool:
	if node == null:
		return true
	if node.get_script() != null:
		return false
	if node is Light3D or node is Area3D or node is AnimationPlayer or node is AudioStreamPlayer3D or node is GPUParticles3D or node is CPUParticles3D:
		return false
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node
		if mi.mesh != null:
			var sc: int = mi.get_surface_override_material_count()
			for si in sc:
				if mi.get_surface_override_material(si) != null:
					return false
			meshes.append(mi)
	elif node is CollisionShape3D:
		var cs: CollisionShape3D = node
		if cs.shape != null:
			cols.append({"shape": cs.shape, "xform": _relative_transform(root_node, cs)})
	for ch in node.get_children():
		if not _collect_batch_template_nodes(root_node, ch, meshes, cols):
			return false
	return true

func _get_glb_batch_template(path: String) -> Dictionary:
	if _batch_templates.has(path):
		var cached: Dictionary = _batch_templates[path]
		return cached
	var packed: PackedScene = _load_packed(path)
	if packed == null:
		var fail_null: Dictionary = {"ok": false}
		_batch_templates[path] = fail_null
		return fail_null
	var inst: Node = packed.instantiate()
	if not (inst is Node3D):
		inst.free()
		var fail_type: Dictionary = {"ok": false}
		_batch_templates[path] = fail_type
		return fail_type
	var root3d: Node3D = inst
	if _should_seal_mesh(path):
		_seal_open_meshes(root3d)
	var meshes: Array = []
	var cols: Array = []
	var valid: bool = _collect_batch_template_nodes(root3d, root3d, meshes, cols)
	if not valid or meshes.size() != 1:
		root3d.free()
		var fail_struct: Dictionary = {"ok": false}
		_batch_templates[path] = fail_struct
		return fail_struct
	var mi: MeshInstance3D = meshes[0]
	var mesh_xform: Transform3D = _relative_transform(root3d, mi)
	if mesh_xform.basis.determinant() <= 0.0:
		root3d.free()
		var fail_det: Dictionary = {"ok": false}
		_batch_templates[path] = fail_det
		return fail_det
	if cols.is_empty() and _should_auto_collide(path):
		var auto_shape: ConcavePolygonShape3D = _get_sealed_concave_shape(mi.mesh)
		if auto_shape != null:
			cols.append({"shape": auto_shape, "xform": mesh_xform})
	var res: Dictionary = {
		"ok": true,
		"mesh": mi.mesh,
		"mesh_xform": mesh_xform,
		"default_mat": mi.material_override,
		"cols": cols,
	}
	root3d.free()
	_batch_templates[path] = res
	return res

func _queue_batch_instance(mesh: Mesh, mat: Material, xform: Transform3D) -> void:
	var chunk_idx: int = int(floor(xform.origin.y / MESH_BATCH_CHUNK_Y))
	var mat_id_key: int = mat.get_instance_id() if mat != null else 0
	var bucket_key: String = "%d:%d:%d" % [chunk_idx, mesh.get_instance_id(), mat_id_key]
	if not _batch_buckets.has(bucket_key):
		var new_bucket: Dictionary = {"mesh": mesh, "mat": mat, "xforms": []}
		_batch_buckets[bucket_key] = new_bucket
	var bucket: Dictionary = _batch_buckets[bucket_key]
	var xforms: Array = bucket["xforms"]
	xforms.append(xform)
	_batched_piece_count += 1

func _try_spawn_batched_piece(piece: Dictionary, path: String, mat_id: String) -> bool:
	if piece.has("light") and piece["light"] is Dictionary:
		return false
	if path == "proc:brazier_pillar":
		return false
	if path.find("Shrub_01") != -1 or path.find("Corpse_") != -1 or path.find("Plant_") != -1 or path.find("sand_shelf") != -1:
		return false
	if bool(piece.get("mirror", false)):
		return false
	var world_xform: Transform3D = _piece_world_transform(piece)
	if world_xform.basis.determinant() <= 0.0:
		return false
	# Godot 4 MultiMesh does not compute inverse-transpose normals for non-uniformly scaled instances,
	# which distorts shading and triplanar projection on sloped/beveled meshes (e.g. core cones and circular drums).
	# Keep non-uniform scaling in MultiMesh only for strictly axis-aligned box/prism meshes.
	var sx_len: float = world_xform.basis.x.length()
	var sy_len: float = world_xform.basis.y.length()
	var sz_len: float = world_xform.basis.z.length()
	var min_s: float = minf(sx_len, minf(sy_len, sz_len))
	var max_s: float = maxf(sx_len, maxf(sy_len, sz_len))
	var is_non_uniform: bool = (min_s <= 0.0001) or ((max_s / min_s) > 1.15)
	if is_non_uniform:
		var safe_non_uniform: bool = (
			path == "res://Art/BlockoutMeshes/TallCube.glb"
			or path == "proc:iron_truss"
			or path == "proc:timber_catwalk"
			or path == "proc:fluted_chute"
			or (path == "proc:core_shaft" and maxf(sx_len, sz_len) / maxf(0.0001, minf(sx_len, sz_len)) <= 1.15)
		)
		if not safe_non_uniform:
			return false
	if path.begins_with("proc:"):
		var blocks = _get_blocks()
		if blocks == null:
			return false
		var btype: String = path.substr(5)
		var pmesh: Mesh = blocks.get_block_mesh(btype)
		if pmesh == null:
			return false
		var pshape: ConcavePolygonShape3D = blocks.get_block_shape(btype)
		var use_mat_id: String = mat_id if mat_id != "" else String(blocks._default_mat_for(btype))
		var pmat: Material = blocks.get_material(use_mat_id)
		_queue_batch_instance(pmesh, pmat, world_xform)
		if pshape != null:
			var pbody := StaticBody3D.new()
			pbody.collision_layer = 1
			pbody.collision_mask = 1
			pbody.transform = world_xform
			var pcs := CollisionShape3D.new()
			pcs.shape = pshape
			pbody.add_child(pcs)
			add_child(pbody)
		return true
	if path.ends_with(".glb"):
		var tmpl: Dictionary = _get_glb_batch_template(path)
		if not bool(tmpl.get("ok", false)):
			return false
		var gmat: Material = tmpl.get("default_mat", null)
		if mat_id != "" and _should_override_material(path):
			var blocks_g = _get_blocks()
			if blocks_g != null:
				var ov: Material = blocks_g.get_material(mat_id)
				if ov != null:
					gmat = ov
		var gmesh: Mesh = tmpl["mesh"]
		var mesh_xform: Transform3D = tmpl["mesh_xform"]
		_queue_batch_instance(gmesh, gmat, world_xform * mesh_xform)
		var gcols: Array = tmpl["cols"]
		if not gcols.is_empty():
			var gbody := StaticBody3D.new()
			gbody.collision_layer = 1
			gbody.collision_mask = 1
			gbody.transform = world_xform
			for raw_ce in gcols:
				var ce: Dictionary = raw_ce
				var gcs := CollisionShape3D.new()
				gcs.shape = ce["shape"]
				gcs.transform = ce["xform"]
				gbody.add_child(gcs)
			add_child(gbody)
		return true
	return false

func _flush_mesh_batches() -> void:
	for raw_bucket in _batch_buckets.values():
		var bucket: Dictionary = raw_bucket
		var xforms: Array = bucket["xforms"]
		if xforms.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = bucket["mesh"]
		mm.instance_count = xforms.size()
		for i in xforms.size():
			var xf: Transform3D = xforms[i]
			mm.set_instance_transform(i, xf)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "MeshBatch_%d" % _batched_chunk_count
		mmi.multimesh = mm
		var mat: Material = bucket["mat"]
		if mat != null:
			mmi.material_override = mat
		add_child(mmi)
		_batched_chunk_count += 1
	_batch_buckets.clear()

func _spawn_piece(piece: Dictionary) -> void:
	var path := String(piece["path"])
	var mat_id := String(piece.get("mat", ""))
	if _try_spawn_batched_piece(piece, path, mat_id):
		return
	var node: Node3D = null
	if path.begins_with("proc:"):
		var blocks = _get_blocks()
		if blocks == null:
			return
		var btype := path.substr(5)
		if piece.has("transform"):
			node = blocks.spawn_procedural_transform(btype, piece["transform"], mat_id, self)
		else:
			var sp = piece["scale"]
			var svec: Vector3 = sp if sp is Vector3 else Vector3.ONE * float(sp)
			node = blocks.spawn_procedural(btype, piece["position"], piece["rotation"], svec, mat_id, self)
	elif piece.has("transform"):
		node = _spawn_transform(path, piece["transform"], mat_id)
	else:
		var s = piece["scale"]
		var scale_vec: Vector3 = s if s is Vector3 else Vector3.ONE * float(s)
		node = _spawn_scene(path, piece["position"], piece["rotation"], scale_vec, self, mat_id, bool(piece.get("mirror", false)))
		if node != null and (path.find("Shrub_01") != -1 or path.find("Corpse_") != -1):
			_ground_props.append(node)
	if node != null and piece.has("light") and piece["light"] is Dictionary:
		var blocks_l = _get_blocks()
		if blocks_l != null:
			blocks_l.attach_grounded_brazier_light(node, piece["light"])
	if node != null and path == "proc:brazier_pillar":
		_ground_braziers.append(node)

func _spawn_ambient_light(amb: Dictionary) -> void:
	if amb.is_empty():
		return
	var col: Color = amb.get("color", Color(0.68, 0.42, 0.86))
	# Keep teal/cyan unique to checkpoints and yellowish-orange unique to health pickups.
	if col.g > 0.45 and col.b > 0.45 and col.r < 0.35:
		col = Color(0.56, 0.34, 0.92)
	elif col.r > 0.78 and col.g > 0.40 and col.b < 0.38:
		col = Color(0.86, 0.24, 0.42)
	var omni := OmniLight3D.new()
	omni.name = "BiomeAmbientWash"
	omni.position = amb["position"]
	omni.light_color = col
	omni.light_energy = clampf(float(amb.get("energy", 0.85)), 0.45, 1.25)
	omni.omni_range = clampf(float(amb.get("range", 130.0)), 80.0, 175.0)
	omni.omni_attenuation = 0.75
	omni.shadow_enabled = false
	omni.set_meta("light_tier", "ambient")
	omni.distance_fade_enabled = true
	omni.distance_fade_begin = 950.0
	omni.distance_fade_length = 300.0
	add_child(omni)

func _ground_surface_props() -> void:
	var space := get_world_3d().direct_space_state
	if space == null:
		return
	var kept: Array[Node3D] = []
	for prop in _ground_props:
		if prop == null or not is_instance_valid(prop):
			continue
		var exclude: Array[RID] = []
		_collect_rids(prop, exclude)
		var pos := prop.global_position
		var rq := PhysicsRayQueryParameters3D.create(pos + Vector3(0.0, 2.2, 0.0), pos + Vector3(0.0, -5.5, 0.0), 1)
		rq.exclude = exclude
		rq.hit_from_inside = false
		var hit := space.intersect_ray(rq)
		if hit.is_empty():
			prop.queue_free()
			continue
		var normal: Vector3 = hit["normal"]
		if normal.y < 0.65:
			prop.queue_free()
			continue
		var hit_pos: Vector3 = hit["position"]
		# Ensure the spot just above the floor is open air (not embedded inside solid rock).
		var pq := PhysicsPointQueryParameters3D.new()
		pq.position = hit_pos + Vector3(0.0, 0.45, 0.0)
		pq.collision_mask = 1
		pq.exclude = exclude
		if not space.intersect_point(pq, 1).is_empty():
			prop.queue_free()
			continue
		# Check 4 perimeter probes around the base footprint so bushes/corpses never overhang a ledge edge.
		var probe_r := 0.45 if prop.scene_file_path.find("Shrub_01") != -1 else 0.28
		var edge_hits := 0
		var lowest_y := hit_pos.y
		for off in [
			Vector3(probe_r, 0.0, 0.0),
			Vector3(-probe_r, 0.0, 0.0),
			Vector3(0.0, 0.0, probe_r),
			Vector3(0.0, 0.0, -probe_r),
		]:
			var erq := PhysicsRayQueryParameters3D.create(hit_pos + off + Vector3(0.0, 1.0, 0.0), hit_pos + off + Vector3(0.0, -1.2, 0.0), 1)
			erq.exclude = exclude
			erq.hit_from_inside = false
			var ehit := space.intersect_ray(erq)
			if not ehit.is_empty() and Vector3(ehit["normal"]).y >= 0.60 and absf(Vector3(ehit["position"]).y - hit_pos.y) <= 0.45:
				edge_hits += 1
				lowest_y = minf(lowest_y, Vector3(ehit["position"]).y)
		if edge_hits < 3:
			prop.queue_free()
			continue
		prop.global_position = Vector3(pos.x, lowest_y - 0.10, pos.z)
		kept.append(prop)
	_ground_props = kept

func _ground_brazier_pillars() -> void:
	var space := get_world_3d().direct_space_state
	if space == null:
		return
	var kept: Array[Node3D] = []
	for brazier in _ground_braziers:
		if brazier == null or not is_instance_valid(brazier):
			continue
		var pos := brazier.global_position
		# Keep biome accent braziers clear of checkpoint kilns so teal checkpoint beacons stay visually pure.
		var near_cp := false
		for entry in _checkpoint_entries:
			if pos.distance_to(entry["kiln"]) < 16.0:
				near_cp = true
				break
		if near_cp:
			brazier.queue_free()
			continue
		var exclude: Array[RID] = []
		_collect_rids(brazier, exclude)
		var rq := PhysicsRayQueryParameters3D.create(pos + Vector3(0.0, 3.2, 0.0), pos + Vector3(0.0, -6.5, 0.0), 1)
		rq.exclude = exclude
		rq.hit_from_inside = false
		var hit := space.intersect_ray(rq)
		if hit.is_empty() or Vector3(hit["normal"]).y < 0.72:
			brazier.queue_free()
			continue
		var hit_pos: Vector3 = hit["position"]
		# Verify open air directly above the fire bowl (never embedded inside a wall/ceiling)
		var pq := PhysicsPointQueryParameters3D.new()
		pq.position = hit_pos + Vector3(0.0, 2.3, 0.0)
		pq.collision_mask = 1
		pq.exclude = exclude
		if not space.intersect_point(pq, 1).is_empty():
			brazier.queue_free()
			continue
		# Verify solid footprint support around the base so the pedestal never overhangs empty air
		var edge_hits := 0
		for off in [Vector3(0.9, 0.0, 0.0), Vector3(-0.9, 0.0, 0.0), Vector3(0.0, 0.0, 0.9), Vector3(0.0, 0.0, -0.9)]:
			var erq := PhysicsRayQueryParameters3D.create(hit_pos + off + Vector3(0.0, 1.4, 0.0), hit_pos + off + Vector3(0.0, -1.6, 0.0), 1)
			erq.exclude = exclude
			erq.hit_from_inside = false
			var ehit := space.intersect_ray(erq)
			if not ehit.is_empty() and Vector3(ehit["normal"]).y >= 0.65:
				edge_hits += 1
		if edge_hits < 3:
			brazier.queue_free()
			continue
		brazier.global_position = Vector3(hit_pos.x, hit_pos.y, hit_pos.z)
		kept.append(brazier)
	_ground_braziers = kept

func _spawn_pickup(pos: Vector3) -> void:
	var packed := _load_packed("res://Treasure_Pickup.tscn")
	if packed == null:
		return
	var pickup: Node3D = packed.instantiate()
	add_child(pickup)
	pickup.position = pos
	pickup.tree_exiting.connect(func():
		if not _pruning_pickups and is_inside_tree() and not is_queued_for_deletion():
			pickup_collected.emit()
	)
	_pickups.append(pickup)

func _validate_all_pickups() -> void:
	var space := get_world_3d().direct_space_state
	if space == null:
		return
	var finish_pos: Vector3 = layout.get("finish_position", Vector3.INF)
	var kept: Array[Node3D] = []
	_validated_pickup_positions.clear()
	_pruning_pickups = true
	for pickup in _pickups:
		if pickup == null or not is_instance_valid(pickup):
			continue
		var pos := pickup.global_position
		if _should_prune_pickup(space, pickup, pos, finish_pos):
			pickup.queue_free()
		else:
			kept.append(pickup)
			_validated_pickup_positions.append(pos)
	_pickups = kept
	_pruning_pickups = false

func respawn_pickups() -> void:
	var packed := _load_packed("res://Treasure_Pickup.tscn")
	if packed == null:
		return
	for i in _validated_pickup_positions.size():
		var existing: Node3D = _pickups[i] if i < _pickups.size() else null
		if existing != null and is_instance_valid(existing) and not existing.is_queued_for_deletion():
			continue
		var pickup: Node3D = packed.instantiate()
		add_child(pickup)
		pickup.position = _validated_pickup_positions[i]
		pickup.tree_exiting.connect(func():
			if not _pruning_pickups and is_inside_tree() and not is_queued_for_deletion():
				pickup_collected.emit()
		)
		if i < _pickups.size():
			_pickups[i] = pickup
		else:
			_pickups.append(pickup)

func _should_prune_pickup(space: PhysicsDirectSpaceState3D, pickup: Node3D, pos: Vector3, finish_pos: Vector3) -> bool:
	# 1. Skip pickups right next to any validated checkpoint kiln or the finish goal.
	for entry in _checkpoint_entries:
		var kp: Vector3 = entry["kiln"]
		if pos.distance_to(kp) < 28.0:
			return true
	if finish_pos != Vector3.INF and pos.distance_to(finish_pos) < 26.0:
		return true

	var exclude: Array[RID] = []
	_collect_rids(pickup, exclude)

	# 2. Prune if embedded inside or clipping any wall/rock/beam geometry.
	var sphere := SphereShape3D.new()
	sphere.radius = 0.85
	var sq := PhysicsShapeQueryParameters3D.new()
	sq.shape = sphere
	sq.transform = Transform3D(Basis.IDENTITY, pos)
	sq.collision_mask = 1
	sq.exclude = exclude
	if not space.intersect_shape(sq, 1).is_empty():
		return true

	# 3. Prune if enclosed inside a hollow mesh or pinned under a low ceiling.
	var rq_up := PhysicsRayQueryParameters3D.create(pos, pos + Vector3(0.0, 2.2, 0.0), 1)
	rq_up.exclude = exclude
	if not space.intersect_ray(rq_up).is_empty():
		return true
	var rq_down_in := PhysicsRayQueryParameters3D.create(pos + Vector3(0.0, 2.2, 0.0), pos, 1)
	rq_down_in.exclude = exclude
	if not space.intersect_ray(rq_down_in).is_empty():
		return true

	# 4. Require solid walkable ground directly below so pickups don't float in empty void.
	var rq_floor := PhysicsRayQueryParameters3D.create(pos, pos + Vector3(0.0, -3.5, 0.0), 1)
	rq_floor.exclude = exclude
	var floor_hit := space.intersect_ray(rq_floor)
	if floor_hit.is_empty() or Vector3(floor_hit["normal"]).y < 0.65:
		return true

	# 5. Require at least 3 of 6 horizontal approach directions clear (never sealed inside a wall cavity).
	var open_dirs := 0
	for d in 6:
		var a := TAU * float(d) / 6.0
		var dir := Vector3(cos(a), 0.0, sin(a))
		var near_pt := pos + dir * 0.35
		var far_pt := pos + dir * 2.4
		var rq_out := PhysicsRayQueryParameters3D.create(near_pt, far_pt, 1)
		rq_out.exclude = exclude
		if not space.intersect_ray(rq_out).is_empty():
			continue
		var rq_in := PhysicsRayQueryParameters3D.create(far_pt, near_pt, 1)
		rq_in.exclude = exclude
		if not space.intersect_ray(rq_in).is_empty():
			continue
		open_dirs += 1
	return open_dirs < 3

func _should_override_material(path: String) -> bool:
	for tok in NO_MAT_OVERRIDE_TOKENS:
		if path.find(tok) != -1:
			return false
	return true

func _should_auto_collide(path: String) -> bool:
	for tok in NO_AUTO_COLLISION_TOKENS:
		if path.find(tok) != -1:
			return false
	return true

func _has_collision_body(node: Node) -> bool:
	if node is CollisionObject3D:
		return true
	for child in node.get_children():
		if _has_collision_body(child):
			return true
	return false

func _ensure_trimesh_collision(node: Node) -> void:
	if node is MeshInstance3D and node.mesh != null:
		node.create_trimesh_collision()
	for child in node.get_children():
		_ensure_trimesh_collision(child)

func _apply_clutter_lod(node: Node, max_dist: float) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node
		mi.visibility_range_end = max_dist
		mi.visibility_range_end_margin = 25.0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in node.get_children():
		_apply_clutter_lod(child, max_dist)

func _finalize_native_piece(node: Node3D, path: String, mat_id: String) -> void:
	if _should_auto_collide(path) and not _has_collision_body(node):
		_ensure_trimesh_collision(node)
	_set_piece_collision(node)
	if path.find("Shrub_01") != -1 or path.find("Corpse_") != -1 or path.find("Plant_") != -1:
		_apply_clutter_lod(node, CLUTTER_VISIBILITY_END)
	var blocks = _get_blocks()
	if blocks != null:
		if path.find("sand_shelf") != -1:
			var sand_mesh := node.find_child("Sand_Shelf_Sand", true, false)
			if sand_mesh is MeshInstance3D:
				sand_mesh.material_override = blocks.get_walkable_sand_material()
		elif path.find("Shrub_01") != -1:
			var is_bb := path.ends_with(".tscn")
			_override_all_meshes(node, blocks.get_shrub_material(is_bb))
	if mat_id != "" and _should_override_material(path):
		if blocks != null:
			blocks.apply_material_override(node, mat_id)

func _override_all_meshes(node: Node, mat: Material) -> void:
	if mat == null:
		return
	if node is MeshInstance3D:
		node.material_override = mat
	for child in node.get_children():
		_override_all_meshes(child, mat)

func _should_seal_mesh(path: String) -> bool:
	for tok in NO_MESH_SEAL_TOKENS:
		if path.find(tok) != -1:
			return false
	return true

func _spawn_transform(path: String, xform: Transform3D, mat_id: String = "") -> Node3D:
	var packed := _load_packed(path)
	if packed == null:
		return null
	var node: Node3D = packed.instantiate()
	if _should_seal_mesh(path):
		_seal_open_meshes(node)
	add_child(node)
	node.transform = xform
	_finalize_native_piece(node, path, mat_id)
	return node

func _spawn_scene(path: String, pos: Vector3, rot: Vector3, scale_val, parent: Node = self, mat_id: String = "", mirror_x: bool = false) -> Node3D:
	var packed := _load_packed(path)
	if packed == null:
		return null
	var node: Node3D = packed.instantiate()
	if _should_seal_mesh(path):
		_seal_open_meshes(node)
	if mirror_x:
		_apply_mirror_x(node)
	parent.add_child(node)
	node.position = pos
	node.rotation = rot
	node.scale = scale_val if scale_val is Vector3 else Vector3.ONE * float(scale_val)
	_finalize_native_piece(node, path, mat_id)
	return node

func _seal_open_meshes(node: Node) -> void:
	if node is MeshInstance3D and node.mesh != null:
		var orig: Mesh = node.mesh
		var sealed: Mesh = _get_sealed_mesh(orig)
		if sealed != orig:
			node.mesh = sealed
			var shape := _get_sealed_concave_shape(sealed)
			if shape != null:
				_replace_owned_concave_shapes(node, shape)
	for child in node.get_children():
		_seal_open_meshes(child)

func _replace_owned_concave_shapes(owner_mesh: Node, shape: ConcavePolygonShape3D) -> void:
	for child in owner_mesh.get_children():
		if child is MeshInstance3D:
			continue
		if child is CollisionShape3D and child.shape is ConcavePolygonShape3D:
			var dup: ConcavePolygonShape3D = shape
			if child.shape.backface_collision and not shape.backface_collision:
				dup = shape.duplicate()
				dup.backface_collision = true
			child.shape = dup
		_replace_owned_concave_shapes(child, shape)

func _get_sealed_concave_shape(mesh: Mesh) -> ConcavePolygonShape3D:
	if _sealed_shapes.has(mesh):
		return _sealed_shapes[mesh]
	var shape: ConcavePolygonShape3D = mesh.create_trimesh_shape()
	_sealed_shapes[mesh] = shape
	return shape

func _get_sealed_mesh(src: Mesh) -> Mesh:
	if _sealed_meshes.has(src):
		return _sealed_meshes[src]
	var surf_count := src.get_surface_count()
	if surf_count <= 0:
		_sealed_meshes[src] = src
		return src

	var any_changed := false
	var rebuilt_arrays: Array = []
	var rebuilt_prims: Array[Mesh.PrimitiveType] = []
	var rebuilt_mats: Array = []

	for s in surf_count:
		var prim: Mesh.PrimitiveType = (src as ArrayMesh).surface_get_primitive_type(s) if src is ArrayMesh else Mesh.PRIMITIVE_TRIANGLES
		var arrays := src.surface_get_arrays(s)
		var mat := src.surface_get_material(s)
		if prim == Mesh.PRIMITIVE_TRIANGLES and arrays[Mesh.ARRAY_BONES] == null and arrays[Mesh.ARRAY_WEIGHTS] == null:
			var res := _seal_surface_arrays(arrays)
			if bool(res["changed"]):
				any_changed = true
				arrays = res["arrays"]
		rebuilt_arrays.append(arrays)
		rebuilt_prims.append(prim)
		rebuilt_mats.append(mat)

	if not any_changed:
		_sealed_meshes[src] = src
		return src

	var out := ArrayMesh.new()
	for s in surf_count:
		out.add_surface_from_arrays(rebuilt_prims[s], rebuilt_arrays[s])
		if rebuilt_mats[s] != null:
			out.surface_set_material(s, rebuilt_mats[s])
	_sealed_meshes[src] = out
	return out

func _seal_surface_arrays(arrays: Array) -> Dictionary:
	if not (arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return {"changed": false, "arrays": arrays}
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if verts.size() < 3:
		return {"changed": false, "arrays": arrays}
	var has_index := arrays[Mesh.ARRAY_INDEX] is PackedInt32Array and (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() >= 3
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if has_index else PackedInt32Array()
	var tri_count := (idx.size() / 3) if has_index else (verts.size() / 3)
	if tri_count <= 0:
		return {"changed": false, "arrays": arrays}

	# Weld duplicate seam vertices by 5mm quantized position so split-normal/UV borders are topological neighbors.
	var k2i: Dictionary = {}
	var upos: Array[Vector3] = []
	var vmap := PackedInt32Array()
	vmap.resize(verts.size())
	for i in verts.size():
		var v := verts[i]
		var key := "%d,%d,%d" % [int(round(v.x * 200.0)), int(round(v.y * 200.0)), int(round(v.z * 200.0))]
		if not k2i.has(key):
			k2i[key] = upos.size()
			upos.append(v)
		vmap[i] = int(k2i[key])

	var edge_counts: Dictionary = {}
	var half_edges: Dictionary = {}
	for t in tri_count:
		var a := vmap[idx[t * 3]] if has_index else vmap[t * 3]
		var b := vmap[idx[t * 3 + 1]] if has_index else vmap[t * 3 + 1]
		var c := vmap[idx[t * 3 + 2]] if has_index else vmap[t * 3 + 2]
		if a == b or b == c or c == a:
			continue
		for e in [[a, b], [b, c], [c, a]]:
			var u: int = e[0]
			var v: int = e[1]
			var uk := "%d_%d" % [mini(u, v), maxi(u, v)]
			edge_counts[uk] = int(edge_counts.get(uk, 0)) + 1
			half_edges["%d_%d" % [u, v]] = true

	var adj: Dictionary = {}
	var open_edge_count := 0
	for uk in edge_counts.keys():
		if int(edge_counts[uk]) != 1:
			continue
		open_edge_count += 1
		var parts := String(uk).split("_")
		var u := int(parts[0])
		var v := int(parts[1])
		if half_edges.has("%d_%d" % [u, v]):
			if not adj.has(u):
				adj[u] = []
			adj[u].append(v)
		else:
			if not adj.has(v):
				adj[v] = []
			adj[v].append(u)

	if open_edge_count == 0:
		return {"changed": false, "arrays": arrays}

	# Trace directed open half-edges into closed boundary loops.
	var used_edges: Dictionary = {}
	var loops: Array = []
	for start_u_key in adj.keys():
		var start_u: int = int(start_u_key)
		for next_v_var in adj[start_u]:
			var next_v: int = int(next_v_var)
			var start_ek := "%d_%d" % [start_u, next_v]
			if used_edges.has(start_ek):
				continue
			var lp: Array[int] = [start_u]
			var cur := start_u
			var nxt := next_v
			var closed := false
			var guard := 0
			while guard < 4096:
				guard += 1
				used_edges["%d_%d" % [cur, nxt]] = true
				if nxt == start_u:
					closed = true
					break
				lp.append(nxt)
				var cand: Array = adj.get(nxt, [])
				var found := -1
				for cv_var in cand:
					var cv: int = int(cv_var)
					if not used_edges.has("%d_%d" % [nxt, cv]):
						found = cv
						break
				if found == -1:
					break
				cur = nxt
				nxt = found
			if closed and lp.size() >= 3:
				loops.append(lp)

	if loops.is_empty():
		return {"changed": false, "arrays": arrays}

	var infos: Array[Dictionary] = []
	for lp in loops:
		infos.append(_describe_boundary_loop(lp, upos))

	var new_tris: Array[Vector3] = []
	var matched: Array[bool] = []
	matched.resize(loops.size())
	for i in loops.size():
		matched[i] = false

	# Pass 1: Bridge concentric paired loops (e.g. Chamber_Entrance's missing 20-gon rim wall).
	for i in loops.size():
		if matched[i]:
			continue
		var lp_a: Array[int] = loops[i]
		var n := lp_a.size()
		if n < 6:
			continue
		var info_a: Dictionary = infos[i]
		var norm_a: Vector3 = info_a["normal"]
		if norm_a.length_squared() < 0.25:
			continue
		var ctr_a: Vector3 = info_a["centroid"]
		var rad_a: float = float(info_a["radius"])

		var best_j := -1
		var best_score := INF
		for j in range(i + 1, loops.size()):
			if matched[j]:
				continue
			var lp_b: Array[int] = loops[j]
			if lp_b.size() != n:
				continue
			var info_b: Dictionary = infos[j]
			var norm_b: Vector3 = info_b["normal"]
			if norm_b.length_squared() < 0.25 or norm_a.dot(norm_b) > -0.70:
				continue
			var rad_b: float = float(info_b["radius"])
			var r_max := maxf(rad_a, rad_b)
			var r_min := minf(rad_a, rad_b)
			if r_max <= 0.01 or (r_min / r_max) < 0.45:
				continue
			var ctr_b: Vector3 = info_b["centroid"]
			var axis := (norm_a - norm_b).normalized()
			var delta := ctr_b - ctr_a
			var in_plane := (delta - axis * delta.dot(axis)).length()
			if in_plane > r_max * 0.35:
				continue
			var score := delta.length()
			if score < best_score:
				best_score = score
				best_j = j

		if best_j != -1:
			matched[i] = true
			matched[best_j] = true
			var lp_b: Array[int] = loops[best_j]
			var b_rev: Array[int] = []
			b_rev.resize(n)
			for k in n:
				b_rev[k] = lp_b[n - 1 - k]
			var best_shift := 0
			var best_dist_sq := INF
			for shift in n:
				var sum_sq := 0.0
				for k in n:
					sum_sq += upos[lp_a[k]].distance_squared_to(upos[b_rev[(k + shift) % n]])
				if sum_sq < best_dist_sq:
					best_dist_sq = sum_sq
					best_shift = shift
			# Existing half-edges are a0->a1 on loop A and b1->b0 on reversed loop B;
			# emitting (a1, a0, b0) and (a1, b0, b1) cancels every open half-edge with matching outward winding.
			for k in n:
				var a0: Vector3 = upos[lp_a[k]]
				var a1: Vector3 = upos[lp_a[(k + 1) % n]]
				var b0: Vector3 = upos[b_rev[(k + best_shift) % n]]
				var b1: Vector3 = upos[b_rev[(k + 1 + best_shift) % n]]
				new_tris.append(a1)
				new_tris.append(a0)
				new_tris.append(b0)
				new_tris.append(a1)
				new_tris.append(b0)
				new_tris.append(b1)

	# Pass 2: Cap individual planar holes (e.g. Structure_03_L, Structure_01_S, Structure_02_L_B, Door).
	for i in loops.size():
		if matched[i]:
			continue
		var lp: Array[int] = loops[i]
		var info: Dictionary = infos[i]
		var rad: float = float(info["radius"])
		var max_err: float = float(info["plane_err"])
		if max_err > maxf(0.08, rad * 0.20):
			continue
		var ctr: Vector3 = info["centroid"]
		var n := lp.size()
		for k in n:
			var u: Vector3 = upos[lp[k]]
			var v: Vector3 = upos[lp[(k + 1) % n]]
			new_tris.append(v)
			new_tris.append(u)
			new_tris.append(ctr)

	if new_tris.is_empty():
		return {"changed": false, "arrays": arrays}

	var out_arrays := arrays.duplicate()
	var out_verts: PackedVector3Array = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
	var has_norm := arrays[Mesh.ARRAY_NORMAL] is PackedVector3Array
	var out_norms: PackedVector3Array = (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate() if has_norm else PackedVector3Array()
	var has_tan := arrays[Mesh.ARRAY_TANGENT] is PackedFloat32Array
	var out_tans: PackedFloat32Array = (arrays[Mesh.ARRAY_TANGENT] as PackedFloat32Array).duplicate() if has_tan else PackedFloat32Array()
	var has_uv := arrays[Mesh.ARRAY_TEX_UV] is PackedVector2Array
	var out_uvs: PackedVector2Array = (arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array).duplicate() if has_uv else PackedVector2Array()
	var has_uv2 := arrays[Mesh.ARRAY_TEX_UV2] is PackedVector2Array
	var out_uvs2: PackedVector2Array = (arrays[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).duplicate() if has_uv2 else PackedVector2Array()
	var has_col := arrays[Mesh.ARRAY_COLOR] is PackedColorArray
	var out_cols: PackedColorArray = (arrays[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate() if has_col else PackedColorArray()
	var out_idx: PackedInt32Array = idx.duplicate() if has_index else PackedInt32Array()

	var ti := 0
	while ti + 2 < new_tris.size():
		var p0: Vector3 = new_tris[ti]
		var p1: Vector3 = new_tris[ti + 1]
		var p2: Vector3 = new_tris[ti + 2]
		ti += 3
		var raw_n := (p2 - p0).cross(p1 - p0)
		if raw_n.length_squared() < 1e-10:
			continue
		var nrm := raw_n.normalized()
		var tan_v := (p1 - p0)
		tan_v = tan_v - nrm * tan_v.dot(nrm)
		if tan_v.length_squared() < 1e-8:
			tan_v = Vector3.RIGHT if absf(nrm.x) < 0.9 else Vector3.UP
			tan_v = tan_v - nrm * tan_v.dot(nrm)
		tan_v = tan_v.normalized()
		var base_v := out_verts.size()
		for p in [p0, p1, p2]:
			out_verts.append(p)
			if has_norm:
				out_norms.append(nrm)
			if has_tan:
				out_tans.append(tan_v.x)
				out_tans.append(tan_v.y)
				out_tans.append(tan_v.z)
				out_tans.append(1.0)
			if has_uv or has_uv2:
				var uv := _box_project_uv(p, nrm)
				if has_uv:
					out_uvs.append(uv)
				if has_uv2:
					out_uvs2.append(uv)
			if has_col:
				out_cols.append(Color.WHITE)
		if has_index:
			out_idx.append(base_v)
			out_idx.append(base_v + 1)
			out_idx.append(base_v + 2)

	out_arrays[Mesh.ARRAY_VERTEX] = out_verts
	if has_norm:
		out_arrays[Mesh.ARRAY_NORMAL] = out_norms
	if has_tan:
		out_arrays[Mesh.ARRAY_TANGENT] = out_tans
	if has_uv:
		out_arrays[Mesh.ARRAY_TEX_UV] = out_uvs
	if has_uv2:
		out_arrays[Mesh.ARRAY_TEX_UV2] = out_uvs2
	if has_col:
		out_arrays[Mesh.ARRAY_COLOR] = out_cols
	if has_index:
		out_arrays[Mesh.ARRAY_INDEX] = out_idx
	return {"changed": true, "arrays": out_arrays}

func _describe_boundary_loop(lp: Array[int], upos: Array[Vector3]) -> Dictionary:
	var n := lp.size()
	var ctr := Vector3.ZERO
	for vi in lp:
		ctr += upos[vi]
	ctr /= float(n)
	# Newell polygon normal gives consistent orientation & plane even for slightly non-planar loops.
	var nrm := Vector3.ZERO
	for k in n:
		var a: Vector3 = upos[lp[k]] - ctr
		var b: Vector3 = upos[lp[(k + 1) % n]] - ctr
		nrm += a.cross(b)
	if nrm.length_squared() > 1e-8:
		nrm = nrm.normalized()
	else:
		nrm = Vector3.ZERO
	var rad := 0.0
	var plane_err := 0.0
	for vi in lp:
		var rel: Vector3 = upos[vi] - ctr
		rad += rel.length()
		if nrm != Vector3.ZERO:
			plane_err = maxf(plane_err, absf(rel.dot(nrm)))
	rad /= float(n)
	return {
		"centroid": ctr,
		"normal": nrm,
		"radius": rad,
		"plane_err": plane_err,
	}

func _box_project_uv(p: Vector3, n: Vector3) -> Vector2:
	var an := Vector3(absf(n.x), absf(n.y), absf(n.z))
	if an.y >= an.x and an.y >= an.z:
		return Vector2(p.x, p.z) * 0.25
	elif an.x >= an.z:
		return Vector2(p.z, p.y) * 0.25
	return Vector2(p.x, p.y) * 0.25

func _apply_mirror_x(node: Node) -> void:
	if node is MeshInstance3D and node.mesh != null:
		node.mesh = _get_mirrored_mesh(node.mesh)
	elif node is CollisionShape3D and node.shape is ConcavePolygonShape3D:
		node.shape = _get_mirrored_concave_shape(node.shape)
	for child in node.get_children():
		_apply_mirror_x(child)

func _get_mirrored_mesh(src: Mesh) -> ArrayMesh:
	if _mirrored_meshes.has(src):
		return _mirrored_meshes[src]
	var out := ArrayMesh.new()
	for s in src.get_surface_count():
		var arrays := src.surface_get_arrays(s)
		var prim: Mesh.PrimitiveType = (src as ArrayMesh).surface_get_primitive_type(s) if src is ArrayMesh else Mesh.PRIMITIVE_TRIANGLES
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for i in verts.size():
			var v := verts[i]
			verts[i] = Vector3(-v.x, v.y, v.z)
		arrays[Mesh.ARRAY_VERTEX] = verts
		if arrays[Mesh.ARRAY_NORMAL] is PackedVector3Array:
			var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			for i in norms.size():
				var n := norms[i]
				norms[i] = Vector3(-n.x, n.y, n.z)
			arrays[Mesh.ARRAY_NORMAL] = norms
		if arrays[Mesh.ARRAY_TANGENT] is PackedFloat32Array:
			var tans: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT]
			var ti := 0
			while ti + 3 < tans.size():
				tans[ti] = -tans[ti]
				tans[ti + 3] = -tans[ti + 3]
				ti += 4
			arrays[Mesh.ARRAY_TANGENT] = tans
		if prim == Mesh.PRIMITIVE_TRIANGLES:
			if arrays[Mesh.ARRAY_INDEX] is PackedInt32Array and (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() >= 3:
				var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				var ii := 0
				while ii + 2 < idx.size():
					var tmp := idx[ii + 1]
					idx[ii + 1] = idx[ii + 2]
					idx[ii + 2] = tmp
					ii += 3
				arrays[Mesh.ARRAY_INDEX] = idx
			else:
				var vi := 0
				while vi + 2 < verts.size():
					var tv := verts[vi + 1]
					verts[vi + 1] = verts[vi + 2]
					verts[vi + 2] = tv
					if arrays[Mesh.ARRAY_NORMAL] is PackedVector3Array:
						var na: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
						var tn := na[vi + 1]
						na[vi + 1] = na[vi + 2]
						na[vi + 2] = tn
						arrays[Mesh.ARRAY_NORMAL] = na
					for uv_slot in [Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]:
						if arrays[uv_slot] is PackedVector2Array:
							var uva: PackedVector2Array = arrays[uv_slot]
							var tu := uva[vi + 1]
							uva[vi + 1] = uva[vi + 2]
							uva[vi + 2] = tu
							arrays[uv_slot] = uva
					if arrays[Mesh.ARRAY_COLOR] is PackedColorArray:
						var ca: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
						var tc := ca[vi + 1]
						ca[vi + 1] = ca[vi + 2]
						ca[vi + 2] = tc
						arrays[Mesh.ARRAY_COLOR] = ca
					if arrays[Mesh.ARRAY_TANGENT] is PackedFloat32Array:
						var ta: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT]
						var b1 := (vi + 1) * 4
						var b2 := (vi + 2) * 4
						if b2 + 3 < ta.size():
							for k in 4:
								var tt := ta[b1 + k]
								ta[b1 + k] = ta[b2 + k]
								ta[b2 + k] = tt
						arrays[Mesh.ARRAY_TANGENT] = ta
					vi += 3
				arrays[Mesh.ARRAY_VERTEX] = verts
		out.add_surface_from_arrays(prim, arrays)
		var mat := src.surface_get_material(s)
		if mat != null:
			out.surface_set_material(s, mat)
	_mirrored_meshes[src] = out
	return out

func _get_mirrored_concave_shape(src: ConcavePolygonShape3D) -> ConcavePolygonShape3D:
	if _mirrored_shapes.has(src):
		return _mirrored_shapes[src]
	var faces := src.get_faces()
	var out_faces := PackedVector3Array()
	out_faces.resize(faces.size())
	var i := 0
	while i + 2 < faces.size():
		var a := faces[i]
		var b := faces[i + 1]
		var c := faces[i + 2]
		out_faces[i] = Vector3(-a.x, a.y, a.z)
		out_faces[i + 1] = Vector3(-c.x, c.y, c.z)
		out_faces[i + 2] = Vector3(-b.x, b.y, b.z)
		i += 3
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = src.backface_collision
	shape.set_faces(out_faces)
	_mirrored_shapes[src] = shape
	return shape

func _set_piece_collision(node: Node) -> void:
	if node is CollisionObject3D:
		node.collision_layer = 1
		node.collision_mask = 1
	for child in node.get_children():
		_set_piece_collision(child)

# --- Self-contained Checkpoint Groups + Live Jolt Physics Open-Air Accessibility Verification ---

func _spawn_checkpoint_group(idx: int, entry: Dictionary) -> void:
	var kiln_pos: Vector3 = entry["kiln"]
	var yaw: float = float(entry.get("yaw", 0.0))

	var group := Node3D.new()
	group.name = "CheckpointGroup_%d" % idx
	group.position = kiln_pos
	add_child(group)
	_checkpoint_groups.append(group)

	# Flat circular altar stone seated cleanly beneath the kiln (top at local y = +0.04).
	_spawn_scene(ALTAR_SCENE, Vector3(0.0, -0.75, 0.0), Vector3(0.0, yaw, 0.0), Vector3(1.6, 1.0, 1.6), group)
	# Campaign Ancient_Kiln.glb at group origin.
	_spawn_scene(KILN_SCENE, Vector3.ZERO, Vector3(0.0, yaw, 0.0), Vector3(1.15, 0.98, 1.15), group)
	# Overhead blue Pyrelight.tscn mounted DIRECTLY on top of the kiln nozzle.
	_spawn_scene(PYRELIGHT_SCENE, Vector3(0.0, 5.20, 0.0), Vector3.ZERO, Vector3(1.0, 3.365, 1.0), group)

	# Glowing cyan kiln flowers (0 physics bodies) around the flat altar.
	for fl in entry.get("flowers", []):
		_spawn_scene(
			String(fl["path"]),
			fl["offset"],
			Vector3(0.0, float(fl["yaw"]), 0.0),
			Vector3.ONE * float(fl["scale"]),
			group
		)

	# Campaign-matched kiln glow lighting the kiln base and surrounding cyan flowers.
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.20, 0.65, 0.56)
	glow.light_energy = 3.6
	glow.omni_range = 14.0
	glow.distance_fade_enabled = true
	glow.distance_fade_begin = 750.0
	glow.distance_fade_length = 250.0
	glow.position = Vector3(0.0, 3.45, 0.0)
	group.add_child(glow)

	var pool := SpotLight3D.new()
	pool.light_color = Color(0.53, 1.0, 0.87)
	pool.light_energy = 24.0
	pool.spot_range = 6.2
	pool.spot_angle = 62.0
	pool.distance_fade_enabled = true
	pool.distance_fade_begin = 750.0
	pool.distance_fade_length = 250.0
	pool.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	pool.position = Vector3(0.0, 2.35, 0.0)
	group.add_child(pool)

func _collect_rids(node: Node, out: Array[RID]) -> void:
	if node is CollisionObject3D:
		out.append(node.get_rid())
	for child in node.get_children():
		_collect_rids(child, out)

func _validate_all_checkpoints() -> void:
	var space := get_world_3d().direct_space_state
	if space == null:
		return
	var shaft_r: float = float(layout.get("shaft_radius", 146.0))
	for idx in _checkpoint_groups.size():
		var group := _checkpoint_groups[idx]
		if group == null or not is_instance_valid(group):
			continue
		var exclude: Array[RID] = []
		_collect_rids(group, exclude)
		var entry: Dictionary = _checkpoint_entries[idx]
		var kp: Vector3 = entry["kiln"]

		var best_kp := kp
		var open_dir := _check_kiln_accessibility(space, kp, exclude)
		if open_dir == Vector3.ZERO:
			var cp_center: Vector2 = entry.get("center", Vector2.ZERO)
			var relocated := _find_open_kiln_spot(space, kp, exclude, shaft_r, cp_center)
			if relocated.has("kiln"):
				best_kp = relocated["kiln"]
				open_dir = relocated["open_dir"]
				if bool(relocated.get("needs_deck", false)):
					_spawn_scene(DECK_SCENE, best_kp + Vector3(0.0, -3.2, 0.0), Vector3.ZERO, Vector3(1.5, 6.0, 1.5))
				group.global_position = best_kp
				entry["kiln"] = best_kp
				if layout.has("checkpoints") and idx < layout["checkpoints"].size() and layout["checkpoints"][idx] is Dictionary:
					layout["checkpoints"][idx]["kiln"] = best_kp

		if open_dir == Vector3.ZERO:
			open_dir = Vector3.RIGHT
		var stand_cand := best_kp + open_dir * 3.5 + Vector3(0.0, 1.48, 0.0)
		stand_cand = safe_stand_position(stand_cand)
		entry["stand"] = stand_cand
		checkpoints[idx] = stand_cand
		if layout.has("checkpoints") and idx < layout["checkpoints"].size() and layout["checkpoints"][idx] is Dictionary:
			layout["checkpoints"][idx]["stand"] = stand_cand

func _check_kiln_accessibility(space: PhysicsDirectSpaceState3D, kp: Vector3, exclude: Array[RID], require_ground: bool = true) -> Vector3:
	# 1. Solid ground directly below the kiln (unless placing a dedicated open-air deck).
	if require_ground:
		var rq_down := PhysicsRayQueryParameters3D.create(kp + Vector3(0.0, 0.9, 0.0), kp + Vector3(0.0, -2.8, 0.0), 1)
		rq_down.exclude = exclude
		if space.intersect_ray(rq_down).is_empty():
			return Vector3.ZERO

	# 2. Clear open headspace directly above (both down and up rays catch hollow enclosing Towers/TallCubes/roofs!).
	var rq_sky_down := PhysicsRayQueryParameters3D.create(kp + Vector3(0.0, 22.0, 0.0), kp + Vector3(0.0, 0.9, 0.0), 1)
	rq_sky_down.exclude = exclude
	if not space.intersect_ray(rq_sky_down).is_empty():
		return Vector3.ZERO
	var rq_sky_up := PhysicsRayQueryParameters3D.create(kp + Vector3(0.0, 0.9, 0.0), kp + Vector3(0.0, 22.0, 0.0), 1)
	rq_sky_up.exclude = exclude
	if not space.intersect_ray(rq_sky_up).is_empty():
		return Vector3.ZERO

	# 3. Clear surrounding volume around kiln + lower beam so it is never embedded inside rock/walls/pillars.
	var sphere := SphereShape3D.new()
	sphere.radius = 2.9
	var sq := PhysicsShapeQueryParameters3D.new()
	sq.shape = sphere
	sq.transform = Transform3D(Basis.IDENTITY, kp + Vector3(0.0, 3.25, 0.0))
	sq.collision_mask = 1
	sq.exclude = exclude
	if not space.intersect_shape(sq, 1).is_empty():
		return Vector3.ZERO

	# 4. Accessible from outside in at least 5 of 8 horizontal directions (testing BOTH inward & outward rays!).
	var center := kp + Vector3(0.0, 2.3, 0.0)
	var open_count := 0
	var first_open := Vector3.ZERO
	for d in 8:
		var a := TAU * float(d) / 8.0
		var dir := Vector3(cos(a), 0.0, sin(a))
		var near_pt := center + dir * 2.4
		var far_in := center + dir * 34.0
		var far_out := center + dir * 18.0
		var rq_in := PhysicsRayQueryParameters3D.create(far_in, near_pt, 1)
		rq_in.exclude = exclude
		if not space.intersect_ray(rq_in).is_empty():
			continue
		var rq_out := PhysicsRayQueryParameters3D.create(near_pt, far_out, 1)
		rq_out.exclude = exclude
		if not space.intersect_ray(rq_out).is_empty():
			continue
		open_count += 1
		if first_open == Vector3.ZERO:
			first_open = dir
	if open_count < 5:
		return Vector3.ZERO
	return first_open

func _find_open_kiln_spot(space: PhysicsDirectSpaceState3D, origin: Vector3, exclude: Array[RID], shaft_r: float, shaft_center: Vector2 = Vector2.ZERO) -> Dictionary:
	# Spiral outward searching for an existing flat open-air stone deck/ledge near the original spot.
	var radii := [8.0, 14.0, 20.0, 28.0, 36.0, 46.0, 58.0]
	for r in radii:
		for s in 16:
			var a := TAU * float(s) / 16.0
			var cx := origin.x + cos(a) * float(r)
			var cz := origin.z + sin(a) * float(r)
			if Vector2(cx - shaft_center.x, cz - shaft_center.y).length() > shaft_r - 12.0:
				continue
			var rq := PhysicsRayQueryParameters3D.create(Vector3(cx, origin.y + 20.0, cz), Vector3(cx, origin.y - 18.0, cz), 1)
			rq.exclude = exclude
			var hit := space.intersect_ray(rq)
			if hit.is_empty():
				continue
			if Vector3(hit["normal"]).y < 0.72:
				continue
			var cand := Vector3(hit["position"]) + Vector3(0.0, 0.04, 0.0)
			var open_dir := _check_kiln_accessibility(space, cand, exclude, true)
			if open_dir != Vector3.ZERO:
				return {"kiln": cand, "open_dir": open_dir, "needs_deck": false}

	# Fallback: probe all 8 compass directions (starting inward toward shaft center) until completely open air,
	# then seat a clean circular stone deck underneath so no kiln is ever left buried.
	var flat := Vector3(origin.x - shaft_center.x, 0.0, origin.z - shaft_center.y)
	var base_a := atan2(-flat.z, -flat.x) if flat.length() > 1.0 else 0.0
	for step_r in [14.0, 24.0, 36.0, 48.0, 62.0]:
		for d in 8:
			var a := base_a + TAU * float(d) / 8.0
			var cand := Vector3(origin.x + cos(a) * float(step_r), origin.y, origin.z + sin(a) * float(step_r))
			if Vector2(cand.x - shaft_center.x, cand.z - shaft_center.y).length() > shaft_r - 18.0:
				continue
			var open_dir := _check_kiln_accessibility(space, cand, exclude, false)
			if open_dir != Vector3.ZERO:
				return {"kiln": cand, "open_dir": open_dir, "needs_deck": true}
	return {}

func _mark_checkpoints_up_to_depth(depth_limit: float) -> void:
	for i in _checkpoint_entries.size():
		var st: Vector3 = _checkpoint_entries[i]["stand"]
		if maxf(0.0, -st.y) <= depth_limit + 0.5:
			_triggered_checkpoints[i] = true
			_checkpoint_dwell.erase(i)

func apply_shared_checkpoint(cp_idx: int, fallback_stand: Vector3, depth_hint: float = 0.0) -> Vector3:
	var stand: Vector3 = fallback_stand
	if cp_idx >= 0 and cp_idx < _checkpoint_entries.size():
		stand = _checkpoint_entries[cp_idx]["stand"]
	var d := maxf(depth_hint, maxf(0.0, -stand.y))
	if d <= deepest_checkpoint_depth + 0.5:
		return last_checkpoint
	deepest_checkpoint_depth = d
	checkpoint_reached_index = cp_idx
	last_checkpoint = stand
	_mark_checkpoints_up_to_depth(d)
	return stand

func _trigger_checkpoint(idx: int) -> void:
	if idx < 0 or idx >= _checkpoint_entries.size():
		return
	if allow_upward_checkpoints:
		if idx == checkpoint_reached_index:
			return
		var stand: Vector3 = _checkpoint_entries[idx]["stand"]
		var d := maxf(0.0, -stand.y)
		deepest_checkpoint_depth = d
		checkpoint_reached_index = idx
		last_checkpoint = stand
		_triggered_checkpoints.clear()
		_triggered_checkpoints[idx] = true
		_checkpoint_dwell.erase(idx)
		checkpoint_reached.emit(stand)
		return
	if _triggered_checkpoints.has(idx):
		return
	var stand_tr: Vector3 = _checkpoint_entries[idx]["stand"]
	var d_tr := maxf(0.0, -stand_tr.y)
	if d_tr <= deepest_checkpoint_depth + 0.5:
		_triggered_checkpoints[idx] = true
		_checkpoint_dwell.erase(idx)
		return
	deepest_checkpoint_depth = d_tr
	checkpoint_reached_index = idx
	last_checkpoint = stand_tr
	_mark_checkpoints_up_to_depth(d_tr)
	checkpoint_reached.emit(stand_tr)

func _finish_palette(difficulty: int) -> Dictionary:
	match difficulty:
		2:
			# Nightmare: deep, dramatic purple sanctum glow.
			return {
				"outer_beam": Color(0.38, 0.06, 0.78, 0.36),
				"inner_beam": Color(0.68, 0.22, 1.0, 0.70),
				"ring": Color(0.56, 0.12, 0.95, 0.86),
				"brazier_color": Color(0.68, 0.12, 1.18),
				"brazier_energy": 5.2,
				"brazier_range": 34.0,
				"hall_color": Color(0.52, 0.08, 1.08),
				"hall_energy": 7.4,
				"hall_range": 84.0,
				"beacon_color": Color(0.84, 0.14, 1.50),
				"beacon_energy": 9.2,
				"beacon_range": 150.0,
				"beacon_y": 18.0,
				"spot_color": Color(0.76, 0.24, 1.0),
				"spot_energy": 28.0,
			}
		0:
			# Cinder: aggressive First Kiln opening crimson-red lighting (exact ViperPit OmniLight3D13 tone).
			return {
				"outer_beam": Color(0.92, 0.06, 0.02, 0.40),
				"inner_beam": Color(1.0, 0.20, 0.05, 0.76),
				"ring": Color(1.0, 0.12, 0.03, 0.90),
				"brazier_color": Color(2.15, 0.18, 0.0),
				"brazier_energy": 5.8,
				"brazier_range": 36.0,
				"hall_color": Color(2.25, 0.20, 0.0),
				"hall_energy": 8.0,
				"hall_range": 96.0,
				"beacon_color": Color(2.4233, 0.2308, 0.0),
				"beacon_energy": 11.587,
				"beacon_range": 218.0,
				"beacon_y": 26.0,
				"spot_color": Color(1.85, 0.20, 0.04),
				"spot_energy": 30.0,
			}
		_:
			# Ash: classic warm ember-gold finish beacon.
			return {
				"outer_beam": Color(0.88, 0.36, 0.05, 0.32),
				"inner_beam": Color(0.98, 0.62, 0.14, 0.65),
				"ring": Color(0.95, 0.50, 0.09, 0.82),
				"brazier_color": Color(1.0, 0.56, 0.16),
				"brazier_energy": 4.2,
				"brazier_range": 28.0,
				"hall_color": Color(0.95, 0.46, 0.14),
				"hall_energy": 5.5,
				"hall_range": 64.0,
				"beacon_color": Color(1.0, 0.60, 0.20),
				"beacon_energy": 6.5,
				"beacon_range": 92.0,
				"beacon_y": 11.0,
				"spot_color": Color(1.0, 0.72, 0.34),
				"spot_energy": 26.0,
			}

func _add_finish() -> void:
	var finish_pos: Vector3 = layout["finish_position"]
	var finish_r: float = float(layout.get("finish_radius", 18.0))
	var pal: Dictionary = _finish_palette(int(layout.get("difficulty", 1)))

	var finish_root := Node3D.new()
	finish_root.name = "FinishGoal"
	finish_root.position = finish_pos
	add_child(finish_root)

	# Central grand finish kiln seated on a wide circular stone altar.
	_spawn_scene(ALTAR_SCENE, Vector3(0.0, -0.65, 0.0), Vector3.ZERO, Vector3(2.8, 1.15, 2.8), finish_root)
	_spawn_scene(KILN_SCENE, Vector3(0.0, 0.05, 0.0), Vector3.ZERO, Vector3(1.65, 1.45, 1.65), finish_root)

	# Glowing flower carpet circling the finish altar (0 physics bodies).
	for fl in layout.get("finish_flowers", []):
		_spawn_scene(
			String(fl["path"]),
			fl["offset"],
			Vector3(0.0, float(fl["yaw"]), 0.0),
			Vector3.ONE * float(fl["scale"]),
			finish_root
		)

	# Towering vertical light shaft (normal alpha blend so PSX dithering preserves difficulty color).
	var outer_beam := MeshInstance3D.new()
	var outer_cyl := CylinderMesh.new()
	outer_cyl.top_radius = 0.85
	outer_cyl.bottom_radius = 2.0
	outer_cyl.height = 140.0
	outer_cyl.radial_segments = 16
	outer_cyl.rings = 1
	outer_beam.mesh = outer_cyl
	outer_beam.position = Vector3(0.0, 74.0, 0.0)
	outer_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var outer_mat := StandardMaterial3D.new()
	outer_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	outer_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	outer_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	outer_mat.albedo_color = pal["outer_beam"]
	outer_beam.material_override = outer_mat
	finish_root.add_child(outer_beam)

	var inner_beam := MeshInstance3D.new()
	var inner_cyl := CylinderMesh.new()
	inner_cyl.top_radius = 0.32
	inner_cyl.bottom_radius = 0.68
	inner_cyl.height = 140.0
	inner_cyl.radial_segments = 12
	inner_cyl.rings = 1
	inner_beam.mesh = inner_cyl
	inner_beam.position = Vector3(0.0, 74.0, 0.0)
	inner_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var inner_mat := StandardMaterial3D.new()
	inner_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	inner_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	inner_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	inner_mat.albedo_color = pal["inner_beam"]
	inner_beam.material_override = inner_mat
	finish_root.add_child(inner_beam)

	# Glowing floor ring outlining the exact circular finish trigger boundary.
	var ring_mesh := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = finish_r - 0.42
	torus.outer_radius = finish_r + 0.42
	torus.rings = 44
	torus.ring_segments = 10
	ring_mesh.mesh = torus
	ring_mesh.position = Vector3(0.0, 0.25, 0.0)
	ring_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring_mat := StandardMaterial3D.new()
	ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring_mat.albedo_color = pal["ring"]
	ring_mesh.material_override = ring_mat
	finish_root.add_child(ring_mesh)

	# 6 perimeter mini-kiln braziers ringing the finish circle + high arena torchlights illuminating surrounding monuments!
	for i in 6:
		var a := TAU * float(i) / 6.0
		var marker_pos := Vector3(cos(a) * finish_r, 0.0, sin(a) * finish_r)
		_spawn_scene(KILN_SCENE, marker_pos, Vector3(0.0, -a, 0.0), Vector3(0.58, 0.55, 0.58), finish_root)
		var mlight := OmniLight3D.new()
		mlight.name = "FinishBrazierLight_%d" % i
		mlight.light_color = pal["brazier_color"]
		mlight.light_energy = float(pal["brazier_energy"])
		mlight.omni_range = float(pal["brazier_range"])
		mlight.distance_fade_enabled = true
		mlight.distance_fade_begin = 800.0
		mlight.distance_fade_length = 250.0
		mlight.set_meta("finish_tier", 2)
		mlight.position = marker_pos + Vector3(0.0, 3.2, 0.0)
		finish_root.add_child(mlight)

	for i in 4:
		var a := TAU * float(i) / 4.0 + PI * 0.25
		var hall_light := OmniLight3D.new()
		hall_light.name = "FinishHallLight_%d" % i
		hall_light.light_color = pal["hall_color"]
		hall_light.light_energy = float(pal["hall_energy"])
		hall_light.omni_range = float(pal["hall_range"])
		hall_light.set_meta("finish_tier", 1)
		hall_light.position = Vector3(cos(a) * 42.0, 18.0, sin(a) * 42.0)
		finish_root.add_child(hall_light)

	# Central illumination beacon + overhead pool lighting the entire circular finish dais.
	var beacon := OmniLight3D.new()
	beacon.name = "FinishBeaconLight"
	beacon.light_color = pal["beacon_color"]
	beacon.light_energy = float(pal["beacon_energy"])
	beacon.omni_range = float(pal["beacon_range"])
	beacon.set_meta("finish_tier", 1)
	beacon.position = Vector3(0.0, float(pal["beacon_y"]), 0.0)
	finish_root.add_child(beacon)

	var pool := SpotLight3D.new()
	pool.name = "FinishPoolLight"
	pool.light_color = pal["spot_color"]
	pool.light_energy = float(pal["spot_energy"])
	pool.spot_range = 44.0
	pool.spot_angle = 68.0
	pool.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	pool.set_meta("finish_tier", 1)
	pool.position = Vector3(0.0, 24.0, 0.0)
	finish_root.add_child(pool)

	# Instant finish trigger volume matching the golden boundary ring (triggers even on lethal landing!).
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 4
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = finish_r
	cyl.height = 16.0
	shape.shape = cyl
	area.add_child(shape)
	area.position = Vector3(0.0, 6.0, 0.0)
	area.body_entered.connect(func(body: Node3D):
		if _finish_armed and body == Game.climber:
			finished.emit()
	)
	finish_root.add_child(area)

func check_finish(player_position: Vector3) -> bool:
	if not _finish_armed:
		return false
	var finish_pos: Vector3 = layout["finish_position"]
	var finish_r: float = float(layout.get("finish_radius", 18.0))
	var horiz_dist := Vector2(player_position.x - finish_pos.x, player_position.z - finish_pos.z).length()
	var dy := player_position.y - finish_pos.y
	return horiz_dist <= finish_r and dy >= -6.0 and dy <= 14.0

func _add_catch_floor() -> void:
	var kill := Area3D.new()
	kill.collision_layer = 0
	kill.collision_mask = 4
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	var catch_r: float = float(layout.get("max_radius", float(layout["shaft_radius"]) + 12.0))
	box.size = Vector3(catch_r * 2.4, 2.4, catch_r * 2.4)
	shape.shape = box
	kill.add_child(shape)
	kill.position = Vector3(0.0, float(layout["bottom_y"]) - 10.0, 0.0)
	kill.body_entered.connect(func(body: Node3D):
		if body == Game.climber:
			fell_out.emit()
	)
	add_child(kill)

func safe_stand_position(pos: Vector3, climber: Node3D = null) -> Vector3:
	if not is_inside_tree():
		return pos
	var space := get_world_3d().direct_space_state
	if space == null:
		return pos
	var shape := CapsuleShape3D.new()
	shape.radius = 0.54
	shape.height = 1.68
	var test := pos
	for i in 24:
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = shape
		query.transform = Transform3D(Basis.IDENTITY, test)
		query.collision_mask = 1
		if climber is CollisionObject3D:
			query.exclude = [climber.get_rid()]
		if space.intersect_shape(query, 1).is_empty():
			return test
		test.y += 0.45
	return test

func update_checkpoints(delta: float, climber: Node3D) -> void:
	if climber == null or not is_instance_valid(climber):
		_checkpoint_dwell.clear()
		return
	var alive: bool = float(climber.health) > 0.0 and not bool(climber.lethalDamageHandled)
	if not alive:
		_checkpoint_dwell.clear()
		return
	var player_position := climber.global_position
	for idx in _checkpoint_entries.size():
		if _triggered_checkpoints.has(idx):
			_checkpoint_dwell.erase(idx)
			continue
		var kiln_pos: Vector3 = _checkpoint_entries[idx]["kiln"]
		var inside := player_position.distance_to(kiln_pos + Vector3(0.0, 1.5, 0.0)) < 6.5 and absf(player_position.y - kiln_pos.y) < 4.5
		if inside:
			var dwell: float = float(_checkpoint_dwell.get(idx, 0.0)) + delta
			_checkpoint_dwell[idx] = dwell
			if dwell >= CHECKPOINT_DWELL_SECONDS:
				_checkpoint_dwell.erase(idx)
				_trigger_checkpoint(idx)
		else:
			_checkpoint_dwell.erase(idx)

func _box(pos: Vector3, size: Vector3, rot: Vector3) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 1
	body.position = pos
	body.rotation = rot
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	add_child(body)
