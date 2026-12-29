class_name ThirdPersonCamera
extends Node3D

## Kamera orang ketiga adaptif untuk ruang terbuka & gang sempit:
## Menjamin seluruh tubuh kucing selalu utuh di layar (dynamic FOV + vertical lift + aim langsung ke pusat kucing)
## serta men-transparankan tiang/pagar/tembok penghalang secara halus.

signal mouse_capture_changed(is_captured: bool)

@export_group("Kontrol Mouse")
@export var mouse_sensitivity: float = 0.003
@export var min_pitch_deg: float = -44.0
@export var max_pitch_deg: float = 22.0
@export var initial_pitch_deg: float = -16.0

@export_group("Framing Utuh & Adaptasi Gang Sempit")
@export var follow_smoothness: float = 16.0
@export var spring_length: float = 3.4
@export var min_camera_distance: float = 1.32
@export var base_fov: float = 66.0
@export var narrow_fov: float = 80.0
@export var collision_sphere_radius: float = 0.22
@export var cat_focus_height: float = 0.30
@export var target_offset: Vector3 = Vector3(0.0, 0.56, 0.0)
@export var narrow_lift_height: float = 0.72
@export var ceiling_probe_height: float = 1.65
@export var wall_probe_distance: float = 1.20
@export var max_lateral_shift: float = 0.30
@export var pull_in_speed: float = 24.0
@export var pull_out_speed: float = 6.5

@export_group("Transparansi Penghalang")
@export_range(0.0, 0.95, 0.05) var occluder_transparency: float = 0.80
@export var occluder_fade_speed: float = 12.0
@export var occluder_check_radius: float = 0.24

@onready var _pitch_pivot: Node3D = $PitchPivot
@onready var _spring_arm: SpringArm3D = $PitchPivot/SpringArm3D
@onready var _camera: Camera3D = $PitchPivot/Camera3D

var _follow_target: Node3D = null
var _yaw: float = 0.0
var _pitch: float = 0.0
var _is_captured: bool = false
var _is_headless: bool = false
var _current_distance: float = 3.4
var _current_lateral: float = 0.0
var _current_lift: float = 0.0
var _faded_meshes: Dictionary = {}


func _ready() -> void:
	_is_headless = DisplayServer.get_name() == "headless"
	var parent_node: Node = get_parent()
	if parent_node is Node3D:
		_follow_target = parent_node as Node3D

	top_level = true
	_pitch = deg_to_rad(initial_pitch_deg)
	_current_distance = spring_length

	if _spring_arm != null:
		var sphere: SphereShape3D = SphereShape3D.new()
		sphere.radius = collision_sphere_radius
		_spring_arm.shape = sphere
		_spring_arm.spring_length = spring_length
		_spring_arm.margin = 0.14
		if _follow_target is CollisionObject3D:
			_spring_arm.add_excluded_object((_follow_target as CollisionObject3D).get_rid())

	if _camera != null:
		_camera.fov = base_fov

	if _follow_target != null:
		global_position = _follow_target.global_position + target_offset
		_yaw = _follow_target.global_rotation.y

	_apply_rotation()
	_sync_capture_state()


func set_yaw_degrees(yaw_deg: float) -> void:
	_yaw = deg_to_rad(yaw_deg)
	_apply_rotation()


func get_camera_node() -> Camera3D:
	return _camera


func _unhandled_input(event: InputEvent) -> void:
	if _is_headless:
		return

	if event is InputEventMouseButton:
		var mouse_btn: InputEventMouseButton = event as InputEventMouseButton
		if mouse_btn.pressed and mouse_btn.button_index == MOUSE_BUTTON_LEFT and not _is_captured:
			set_mouse_captured(true)
			get_viewport().set_input_as_handled()
			return

	if event.is_action_pressed("pause") and _is_captured:
		set_mouse_captured(false)
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseMotion and _is_captured:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		_yaw -= motion.relative.x * mouse_sensitivity
		_pitch -= motion.relative.y * mouse_sensitivity
		_pitch = clampf(_pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
		_apply_rotation()


func _process(delta: float) -> void:
	if _follow_target != null:
		_update_narrow_alley_framing(delta)
		_update_occluder_fade(delta)

	if not _is_headless:
		_sync_capture_state()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _is_captured:
		set_mouse_captured(false)


func set_mouse_captured(captured: bool) -> void:
	if _is_headless:
		return
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED if captured else Input.MOUSE_MODE_VISIBLE)
	_sync_capture_state()


func get_flat_forward() -> Vector3:
	var forward: Vector3 = -global_transform.basis.z
	forward.y = 0.0
	if forward.length_squared() > 0.0001:
		return forward.normalized()
	return Vector3.FORWARD


func get_flat_right() -> Vector3:
	var right: Vector3 = global_transform.basis.x
	right.y = 0.0
	if right.length_squared() > 0.0001:
		return right.normalized()
	return Vector3.RIGHT


func _update_narrow_alley_framing(delta: float) -> void:
	var cat_focus: Vector3 = _follow_target.global_position + Vector3(0.0, cat_focus_height, 0.0)
	var base_target: Vector3 = _follow_target.global_position + target_offset
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state

	# 1. Probe dinding kiri & kanan agar pivot bergeser ke ruang lebih lega di tengah gang
	var desired_lateral: float = 0.0
	var max_allowed_lift: float = narrow_lift_height
	if space_state != null:
		var right_dir: Vector3 = get_flat_right()
		var left_dist: float = _probe_wall_distance(space_state, base_target, -right_dir, wall_probe_distance)
		var right_dist: float = _probe_wall_distance(space_state, base_target, right_dir, wall_probe_distance)
		var clearance_diff: float = (right_dist - left_dist) / maxf(wall_probe_distance, 0.01)
		desired_lateral = clampf(clearance_diff * max_lateral_shift, -max_lateral_shift, max_lateral_shift)

		# Cek ketinggian langit-langit / kanopi di atas kucing agar lift tidak menembus terpal/atap
		var ceil_dist: float = _probe_wall_distance(space_state, cat_focus, Vector3.UP, ceiling_probe_height)
		max_allowed_lift = clampf(ceil_dist - (target_offset.y - cat_focus_height) - 0.25, 0.0, narrow_lift_height)

	_current_lateral = lerpf(_current_lateral, desired_lateral, 1.0 - exp(-8.0 * delta))

	# 2. Baca jarak tabrakan SpringArm3D
	var hit_dist: float = spring_length
	if _spring_arm != null:
		hit_dist = _spring_arm.get_hit_length()

	var target_dist: float = clampf(hit_dist, min_camera_distance, spring_length)
	var dist_rate: float = pull_in_speed if target_dist < _current_distance else pull_out_speed
	_current_distance = lerpf(_current_distance, target_dist, 1.0 - exp(-dist_rate * delta))

	# 3. Saat jarak menyempit di gang, angkat pivot di atas kucing & perlebar FOV supaya kucing SELALU UTUH di layar!
	var squeeze_ratio: float = 1.0 - clampf((hit_dist - min_camera_distance) / maxf(spring_length - min_camera_distance, 0.01), 0.0, 1.0)
	var desired_lift: float = squeeze_ratio * max_allowed_lift
	_current_lift = lerpf(_current_lift, desired_lift, 1.0 - exp(-10.0 * delta))

	var desired_pos: Vector3 = base_target + (get_flat_right() * _current_lateral) + Vector3(0.0, _current_lift, 0.0)

	# 4. Pastikan pivot sendiri tidak pernah terhalang tiang/dinding dari pusat kucing
	if space_state != null:
		var pivot_query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(cat_focus, desired_pos, 1)
		if _follow_target is CollisionObject3D:
			pivot_query.exclude = [(_follow_target as CollisionObject3D).get_rid()]
		var pivot_hit: Dictionary = space_state.intersect_ray(pivot_query)
		if not pivot_hit.is_empty():
			var hit_point: Vector3 = pivot_hit["position"] as Vector3
			var dir_to_pivot: Vector3 = (desired_pos - cat_focus).normalized()
			desired_pos = hit_point - dir_to_pivot * 0.12

	var follow_weight: float = 1.0 - exp(-follow_smoothness * delta)
	global_position = global_position.lerp(desired_pos, follow_weight)

	if _camera != null:
		# Perlebar FOV halus di ruang sempit agar seluruh badan + ekor + telinga selalu muat di layar
		var target_fov: float = lerpf(base_fov, narrow_fov, squeeze_ratio)
		_camera.fov = lerpf(_camera.fov, target_fov, 1.0 - exp(-10.0 * delta))

		# Jarak kamera aman (tidak menembus tembok & tidak menempel terlalu dekat ke kucing)
		var safe_z: float = minf(_current_distance, maxf(hit_dist, 0.95))
		_camera.position = Vector3(0.0, squeeze_ratio * 0.12, safe_z)

		# Arahkan kamera tepat ke pusat kucing (cat_focus) saat sempit agar kaki/kepala tidak terpotong tepi layar!
		var cam_world: Vector3 = _camera.global_position
		var to_cat: Vector3 = cat_focus - cam_world
		if to_cat.length_squared() > 0.04:
			var aim_target: Vector3 = cat_focus + Vector3(0.0, (1.0 - squeeze_ratio) * 0.16, 0.0)
			_camera.look_at(aim_target, Vector3.UP)


func _update_occluder_fade(delta: float) -> void:
	if _camera == null or _follow_target == null:
		return
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if space_state == null:
		return

	var cam_pos: Vector3 = _camera.global_position
	var cat_center: Vector3 = _follow_target.global_position + Vector3(0.0, cat_focus_height, 0.0)
	var right_vec: Vector3 = get_flat_right() * occluder_check_radius
	var sample_targets: Array[Vector3] = [
		cat_center,
		cat_center + right_vec,
		cat_center - right_vec,
		cat_center + Vector3(0.0, 0.24, 0.0),
	]

	var currently_blocking: Dictionary = {}
	var base_exclude: Array[RID] = []
	if _follow_target is CollisionObject3D:
		base_exclude.append((_follow_target as CollisionObject3D).get_rid())

	for target_point: Vector3 in sample_targets:
		var exclude_rids: Array[RID] = base_exclude.duplicate()
		for _step: int in range(5):
			var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(cam_pos, target_point, 1)
			query.exclude = exclude_rids
			query.hit_from_inside = true
			var hit: Dictionary = space_state.intersect_ray(query)
			if hit.is_empty():
				break
			var collider_obj: Object = hit["collider"] as Object
			if collider_obj is CollisionObject3D:
				var col_node: CollisionObject3D = collider_obj as CollisionObject3D
				exclude_rids.append(col_node.get_rid())
				_collect_occluder_meshes(col_node, currently_blocking)
			else:
				break

	for mesh_key: Variant in currently_blocking.keys():
		if not _faded_meshes.has(mesh_key):
			_faded_meshes[mesh_key] = 0.0

	var to_remove: Array[MeshInstance3D] = []
	var fade_weight: float = 1.0 - exp(-occluder_fade_speed * delta)
	for mesh_key: Variant in _faded_meshes.keys():
		if not is_instance_valid(mesh_key):
			to_remove.append(mesh_key as MeshInstance3D)
			continue
		var mi: MeshInstance3D = mesh_key as MeshInstance3D
		var target_alpha: float = occluder_transparency if currently_blocking.has(mi) else 0.0
		var next_alpha: float = lerpf(mi.transparency, target_alpha, fade_weight)
		if not currently_blocking.has(mi) and next_alpha < 0.015:
			mi.transparency = 0.0
			to_remove.append(mi)
		else:
			mi.transparency = next_alpha
			_faded_meshes[mi] = next_alpha

	for dead_mi: MeshInstance3D in to_remove:
		_faded_meshes.erase(dead_mi)


func _collect_occluder_meshes(col_node: CollisionObject3D, out_map: Dictionary) -> void:
	var lower_name: String = col_node.name.to_lower()
	if lower_name.contains("lantai") or lower_name.contains("paving") or lower_name.contains("dasar"):
		return
	var search_root: Node = col_node
	if col_node.name == "ColliderPagar" or col_node.name == "BatangTiang":
		if col_node.get_parent() != null:
			search_root = col_node.get_parent()
	_gather_meshes_recursive(search_root, out_map)


func _gather_meshes_recursive(node: Node, out_map: Dictionary) -> void:
	if node is MeshInstance3D:
		out_map[node as MeshInstance3D] = true
	for child: Node in node.get_children():
		_gather_meshes_recursive(child, out_map)


func _probe_wall_distance(space_state: PhysicsDirectSpaceState3D, origin: Vector3, direction: Vector3, max_dist: float) -> float:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, origin + direction * max_dist, 1)
	if _follow_target is CollisionObject3D:
		query.exclude = [(_follow_target as CollisionObject3D).get_rid()]
	var hit: Dictionary = space_state.intersect_ray(query)
	if hit.is_empty():
		return max_dist
	var hit_pos: Vector3 = hit["position"] as Vector3
	return origin.distance_to(hit_pos)


func _apply_rotation() -> void:
	rotation = Vector3(0.0, _yaw, 0.0)
	if _pitch_pivot != null:
		_pitch_pivot.rotation = Vector3(_pitch, 0.0, 0.0)


func _sync_capture_state() -> void:
	var current: bool = Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
	if current != _is_captured:
		_is_captured = current
		mouse_capture_changed.emit(_is_captured)
