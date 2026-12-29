class_name CatPlaceholderVisual
extends Node3D

## Visual placeholder kucing kampung dari primitive Godot, bereaksi lewat signal CatController.

@export var controller_path: NodePath = NodePath("..")
@export var fur_base_color: Color = Color(0.95, 0.90, 0.80, 1.0)
@export var fur_patch_color: Color = Color(0.84, 0.45, 0.16, 1.0)
@export var fur_dark_color: Color = Color(0.24, 0.19, 0.16, 1.0)
@export var nose_color: Color = Color(0.92, 0.56, 0.58, 1.0)
@export var stride_frequency: float = 11.0
@export var stride_angle_deg: float = 28.0

var _body_pivot: Node3D = null
var _tail_pivot: Node3D = null
var _leg_fl: Node3D = null
var _leg_fr: Node3D = null
var _leg_bl: Node3D = null
var _leg_br: Node3D = null

var _state: StringName = &"idle"
var _speed_ratio: float = 0.0
var _anim_time: float = 0.0
var _squash_amount: float = 0.0


func _ready() -> void:
	_build_cat_primitives()
	_connect_controller_signals()


func _process(delta: float) -> void:
	_anim_time += delta * (1.0 + _speed_ratio * stride_frequency)
	_squash_amount = move_toward(_squash_amount, 0.0, delta * 4.5)

	if _body_pivot != null:
		var scale_y: float = 1.0 - _squash_amount * 0.25
		var scale_xz: float = 1.0 + _squash_amount * 0.14
		_body_pivot.scale = Vector3(scale_xz, scale_y, scale_xz)

		var bob: float = 0.0
		if _state == &"walk" or _state == &"sprint":
			bob = absf(sin(_anim_time)) * (0.045 * _speed_ratio)
		elif _state == &"idle":
			bob = sin(_anim_time * 2.2) * 0.008
		_body_pivot.position.y = bob

	var swing: float = 0.0
	if _state == &"walk" or _state == &"sprint":
		swing = sin(_anim_time) * deg_to_rad(stride_angle_deg) * clampf(_speed_ratio * 1.4, 0.3, 1.2)
	elif _state == &"air":
		swing = deg_to_rad(22.0)

	if _leg_fl != null:
		_leg_fl.rotation.x = swing
	if _leg_br != null:
		_leg_br.rotation.x = swing
	if _leg_fr != null:
		_leg_fr.rotation.x = -swing
	if _leg_bl != null:
		_leg_bl.rotation.x = -swing

	if _tail_pivot != null:
		_tail_pivot.rotation.z = sin(_anim_time * 0.9) * deg_to_rad(16.0)
		_tail_pivot.rotation.x = deg_to_rad(42.0 if _state != &"sprint" else 18.0)


func _connect_controller_signals() -> void:
	if not has_node(controller_path):
		return
	var node: Node = get_node(controller_path)
	if node is CatController:
		var controller: CatController = node as CatController
		controller.movement_state_changed.connect(_on_movement_state_changed)
		controller.speed_ratio_changed.connect(_on_speed_ratio_changed)
		controller.jumped.connect(_on_jumped)
		controller.landed.connect(_on_landed)


func _on_movement_state_changed(state_name: StringName) -> void:
	_state = state_name


func _on_speed_ratio_changed(speed_ratio: float) -> void:
	_speed_ratio = speed_ratio


func _on_jumped() -> void:
	_squash_amount = -0.55


func _on_landed(impact_speed: float) -> void:
	_squash_amount = clampf(impact_speed / 10.0, 0.25, 0.85)


func _build_cat_primitives() -> void:
	var mat_base: StandardMaterial3D = _make_mat(fur_base_color, 0.85)
	var mat_patch: StandardMaterial3D = _make_mat(fur_patch_color, 0.85)
	var mat_dark: StandardMaterial3D = _make_mat(fur_dark_color, 0.8)
	var mat_nose: StandardMaterial3D = _make_mat(nose_color, 0.6)

	_body_pivot = Node3D.new()
	_body_pivot.name = "BodyPivot"
	add_child(_body_pivot)

	# Badan utama (menghadap -Z)
	_add_box(_body_pivot, "Torso", Vector3(0.30, 0.26, 0.56), Vector3(0.0, 0.30, 0.02), mat_base)
	_add_box(_body_pivot, "BackPatch", Vector3(0.31, 0.14, 0.24), Vector3(0.0, 0.37, 0.08), mat_patch)
	_add_box(_body_pivot, "HipPatch", Vector3(0.31, 0.12, 0.16), Vector3(0.0, 0.34, 0.22), mat_dark)

	# Kepala + kuping + moncong + mata (depan = -Z)
	var head: Node3D = Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 0.44, -0.32)
	_body_pivot.add_child(head)

	_add_box(head, "Skull", Vector3(0.26, 0.23, 0.25), Vector3.ZERO, mat_base)
	_add_box(head, "HeadPatch", Vector3(0.14, 0.12, 0.16), Vector3(0.07, 0.07, 0.02), mat_patch)
	_add_box(head, "Muzzle", Vector3(0.12, 0.08, 0.08), Vector3(0.0, -0.04, -0.14), mat_base)
	_add_box(head, "Nose", Vector3(0.05, 0.035, 0.03), Vector3(0.0, -0.02, -0.185), mat_nose)
	_add_box(head, "EyeL", Vector3(0.04, 0.045, 0.02), Vector3(-0.065, 0.025, -0.125), mat_dark)
	_add_box(head, "EyeR", Vector3(0.04, 0.045, 0.02), Vector3(0.065, 0.025, -0.125), mat_dark)

	# Telinga segitiga low-poly (PrismMesh)
	_add_ear(head, "EarL", Vector3(-0.085, 0.155, -0.01), mat_patch)
	_add_ear(head, "EarR", Vector3(0.085, 0.155, -0.01), mat_dark)

	# 4 Kaki
	_leg_fl = _create_leg("LegFL", Vector3(-0.095, 0.20, -0.17), mat_base)
	_leg_fr = _create_leg("LegFR", Vector3(0.095, 0.20, -0.17), mat_base)
	_leg_bl = _create_leg("LegBL", Vector3(-0.095, 0.20, 0.20), mat_patch)
	_leg_br = _create_leg("LegBR", Vector3(0.095, 0.20, 0.20), mat_base)
	_body_pivot.add_child(_leg_fl)
	_body_pivot.add_child(_leg_fr)
	_body_pivot.add_child(_leg_bl)
	_body_pivot.add_child(_leg_br)

	# Ekor
	_tail_pivot = Node3D.new()
	_tail_pivot.name = "TailPivot"
	_tail_pivot.position = Vector3(0.0, 0.36, 0.29)
	_body_pivot.add_child(_tail_pivot)
	_add_box(_tail_pivot, "TailBase", Vector3(0.065, 0.24, 0.065), Vector3(0.0, 0.11, 0.05), mat_dark)
	_add_box(_tail_pivot, "TailTip", Vector3(0.055, 0.18, 0.055), Vector3(0.0, 0.28, 0.09), mat_patch)


func _create_leg(leg_name: String, pos: Vector3, mat: StandardMaterial3D) -> Node3D:
	var pivot: Node3D = Node3D.new()
	pivot.name = leg_name
	pivot.position = pos
	_add_box(pivot, "Mesh", Vector3(0.08, 0.20, 0.08), Vector3(0.0, -0.10, 0.0), mat)
	return pivot


func _add_ear(parent: Node3D, ear_name: String, pos: Vector3, mat: StandardMaterial3D) -> void:
	var ear_mesh: PrismMesh = PrismMesh.new()
	ear_mesh.size = Vector3(0.08, 0.10, 0.05)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = ear_name
	mi.mesh = ear_mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)


func _add_box(parent: Node3D, node_name: String, box_size: Vector3, pos: Vector3, mat: StandardMaterial3D) -> void:
	var box: BoxMesh = BoxMesh.new()
	box.size = box_size
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = box
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)


func _make_mat(col: Color, roughness_val: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = roughness_val
	return mat
