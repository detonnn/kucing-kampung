class_name KampungChicken
extends Node3D

## Ayam kampung low-poly yang berkeliaran dan mematuk tanah sebagai kehidupan latar (belum ada interaksi gameplay).

@export var patrol_radius: float = 3.6
@export var walk_speed: float = 1.15
@export var turn_speed: float = 6.5
@export var peck_duration_min: float = 1.2
@export var peck_duration_max: float = 2.8
@export var walk_duration_min: float = 1.5
@export var walk_duration_max: float = 3.5
@export var feather_color: Color = Color(0.54, 0.36, 0.22, 1.0)
@export var wing_color: Color = Color(0.32, 0.22, 0.15, 1.0)
@export var seed_offset: int = 1

var _home_pos: Vector3 = Vector3.ZERO
var _body_pivot: Node3D = null
var _leg_l: Node3D = null
var _leg_r: Node3D = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _is_walking: bool = false
var _state_timer: float = 1.0
var _target_dir: Vector3 = Vector3.FORWARD
var _anim_time: float = 0.0


func _ready() -> void:
	set_meta("dynamic_visual", true)
	_home_pos = global_position
	_rng.seed = 9001 + seed_offset * 137
	_build_chicken_visual()
	_pick_next_state()


func _process(delta: float) -> void:
	_anim_time += delta
	_state_timer -= delta
	if _state_timer <= 0.0:
		_pick_next_state()

	if _is_walking:
		_step_walk(delta)
	else:
		_step_peck(delta)


func _step_walk(delta: float) -> void:
	# Cek halangan dinding/properti di depan dengan raycast ringan
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if space_state != null:
		var origin: Vector3 = global_position + Vector3(0.0, 0.22, 0.0)
		var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, origin + _target_dir * 0.65, 1)
		var hit: Dictionary = space_state.intersect_ray(q)
		if not hit.is_empty():
			_target_dir = (-_target_dir).rotated(Vector3.UP, _rng.randf_range(-0.9, 0.9)).normalized()

	# Jaga agar tetap di sekitar titik patroli
	var offset_from_home: Vector3 = global_position - _home_pos
	offset_from_home.y = 0.0
	if offset_from_home.length() > patrol_radius:
		_target_dir = (-offset_from_home).normalized()

	global_position += _target_dir * walk_speed * delta
	var target_yaw: float = atan2(-_target_dir.x, -_target_dir.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, turn_speed * delta)

	if _body_pivot != null:
		_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.0, 8.0 * delta)
		_body_pivot.position.y = absf(sin(_anim_time * 12.0)) * 0.025
	var leg_swing: float = sin(_anim_time * 12.0) * deg_to_rad(28.0)
	if _leg_l != null:
		_leg_l.rotation.x = leg_swing
	if _leg_r != null:
		_leg_r.rotation.x = -leg_swing


func _step_peck(delta: float) -> void:
	var peck_wave: float = maxf(0.0, sin(_anim_time * 6.5))
	if _body_pivot != null:
		_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, -peck_wave * deg_to_rad(38.0), 10.0 * delta)
		_body_pivot.position.y = 0.0
	if _leg_l != null:
		_leg_l.rotation.x = lerpf(_leg_l.rotation.x, 0.0, 8.0 * delta)
	if _leg_r != null:
		_leg_r.rotation.x = lerpf(_leg_r.rotation.x, 0.0, 8.0 * delta)


func _pick_next_state() -> void:
	_is_walking = not _is_walking
	if _is_walking:
		_state_timer = _rng.randf_range(walk_duration_min, walk_duration_max)
		var angle: float = _rng.randf_range(0.0, TAU)
		_target_dir = Vector3(cos(angle), 0.0, sin(angle)).normalized()
	else:
		_state_timer = _rng.randf_range(peck_duration_min, peck_duration_max)


func _build_chicken_visual() -> void:
	var mat_body: StandardMaterial3D = _make_mat(feather_color, 0.88)
	var mat_wing: StandardMaterial3D = _make_mat(wing_color, 0.90)
	var mat_comb: StandardMaterial3D = _make_mat(Color(0.68, 0.16, 0.14, 1.0), 0.78)
	var mat_beak: StandardMaterial3D = _make_mat(Color(0.76, 0.58, 0.18, 1.0), 0.76)

	_body_pivot = Node3D.new()
	_body_pivot.name = "BodyPivot"
	add_child(_body_pivot)

	# Badan, sayap, ekor, kepala menghadap -Z
	_add_box(_body_pivot, "Torso", Vector3(0.18, 0.17, 0.28), Vector3(0.0, 0.20, 0.0), mat_body)
	_add_box(_body_pivot, "WingL", Vector3(0.04, 0.12, 0.20), Vector3(-0.10, 0.20, 0.02), mat_wing)
	_add_box(_body_pivot, "WingR", Vector3(0.04, 0.12, 0.20), Vector3(0.10, 0.20, 0.02), mat_wing)
	var tail: MeshInstance3D = _add_box(_body_pivot, "Tail", Vector3(0.08, 0.14, 0.10), Vector3(0.0, 0.28, 0.16), mat_wing)
	tail.rotation.x = deg_to_rad(-28.0)

	_add_box(_body_pivot, "Head", Vector3(0.11, 0.13, 0.12), Vector3(0.0, 0.32, -0.14), mat_body)
	_add_box(_body_pivot, "Comb", Vector3(0.03, 0.055, 0.09), Vector3(0.0, 0.40, -0.14), mat_comb)
	_add_box(_body_pivot, "Beak", Vector3(0.04, 0.035, 0.07), Vector3(0.0, 0.31, -0.22), mat_beak)

	_leg_l = Node3D.new()
	_leg_l.position = Vector3(-0.045, 0.12, 0.0)
	_add_box(_leg_l, "LegMeshL", Vector3(0.028, 0.12, 0.028), Vector3(0.0, -0.06, 0.0), mat_beak)
	add_child(_leg_l)

	_leg_r = Node3D.new()
	_leg_r.position = Vector3(0.045, 0.12, 0.0)
	_add_box(_leg_r, "LegMeshR", Vector3(0.028, 0.12, 0.028), Vector3(0.0, -0.06, 0.0), mat_beak)
	add_child(_leg_r)


func _add_box(parent: Node3D, node_name: String, box_size: Vector3, pos: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var box: BoxMesh = BoxMesh.new()
	box.size = box_size
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = box
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _make_mat(col: Color, rough: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = rough
	return mat
