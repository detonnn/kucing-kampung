class_name CatController
extends CharacterBody3D

## Mengatur fisika gerak kucing pemain (WASD, lari, lompat, rotasi kepala selalu menghadap arah gerak).

signal movement_state_changed(state_name: StringName)
signal speed_ratio_changed(speed_ratio: float)
signal speed_mps_changed(speed_mps: float)
signal jumped()
signal landed(impact_speed: float)

@export var movement_config: CatMovementConfig
@export var camera_rig_path: NodePath = NodePath("CameraRig")
@export var visual_root_path: NodePath = NodePath("VisualRoot")

var _camera_rig: ThirdPersonCamera = null
var _visual_root: Node3D = null
var _gravity: float = 9.8
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _was_on_floor: bool = false
var _last_vertical_velocity: float = 0.0
var _current_state: StringName = &"idle"
var _test_move_input: Vector2 = Vector2.ZERO
var _use_test_input: bool = false


func _ready() -> void:
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	if movement_config == null:
		movement_config = CatMovementConfig.new()
	if has_node(camera_rig_path):
		var cam_node: Node = get_node(camera_rig_path)
		if cam_node is ThirdPersonCamera:
			_camera_rig = cam_node as ThirdPersonCamera
	if has_node(visual_root_path):
		var vis_node: Node = get_node(visual_root_path)
		if vis_node is Node3D:
			_visual_root = vis_node as Node3D


func set_test_move_input(input_vec: Vector2, enabled: bool = true) -> void:
	## Dipakai oleh skrip verifikasi headless untuk menguji 8 arah gerak secara deterministik.
	_test_move_input = input_vec
	_use_test_input = enabled


func get_nose_forward() -> Vector3:
	## Mengembalikan vektor arah depan (hidung) kucing di ruang dunia pada bidang datar XZ.
	var basis_ref: Basis = _visual_root.global_transform.basis if _visual_root != null else global_transform.basis
	var forward: Vector3 = -basis_ref.z
	forward.y = 0.0
	if forward.length_squared() > 0.0001:
		return forward.normalized()
	return Vector3.FORWARD


func _physics_process(delta: float) -> void:
	var on_floor: bool = is_on_floor()

	if on_floor:
		_coyote_timer = movement_config.coyote_time
		if not _was_on_floor and _last_vertical_velocity < -1.0:
			landed.emit(absf(_last_vertical_velocity))
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)
		velocity.y -= _gravity * movement_config.gravity_multiplier * delta

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = movement_config.jump_buffer_time
	else:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)

	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = movement_config.jump_velocity
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
		jumped.emit()

	var move_dir: Vector3 = _get_move_direction()
	var is_sprinting: bool = Input.is_action_pressed("sprint") and move_dir.length_squared() > 0.01
	var target_speed: float = movement_config.sprint_speed if is_sprinting else movement_config.walk_speed
	var target_horizontal: Vector3 = move_dir * target_speed

	var control_scale: float = 1.0 if on_floor else movement_config.air_control
	var rate: float = (movement_config.acceleration if move_dir.length_squared() > 0.01 else movement_config.deceleration) * control_scale

	velocity.x = move_toward(velocity.x, target_horizontal.x, rate * delta)
	velocity.z = move_toward(velocity.z, target_horizontal.z, rate * delta)

	# Konversi arah gerak dunia ke ruang lokal PlayerCat supaya tidak terpengaruh rotasi spawn PlayerCat
	if move_dir.length_squared() > 0.01 and _visual_root != null:
		var local_dir: Vector3 = global_transform.basis.inverse() * move_dir
		local_dir.y = 0.0
		if local_dir.length_squared() > 0.0001:
			var target_local_yaw: float = atan2(-local_dir.x, -local_dir.z)
			_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, target_local_yaw, movement_config.turn_speed * delta)

	_last_vertical_velocity = velocity.y
	_was_on_floor = on_floor
	move_and_slide()

	_update_state_signals(is_sprinting)


func _get_move_direction() -> Vector3:
	var input_vec: Vector2 = _test_move_input if _use_test_input else Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if input_vec.length_squared() < 0.0001:
		return Vector3.ZERO

	var forward: Vector3 = -global_transform.basis.z
	var right: Vector3 = global_transform.basis.x
	if _camera_rig != null:
		forward = _camera_rig.get_flat_forward()
		right = _camera_rig.get_flat_right()

	var direction: Vector3 = (right * input_vec.x) + (forward * -input_vec.y)
	direction.y = 0.0
	if direction.length_squared() > 0.0001:
		return direction.normalized()
	return Vector3.ZERO


func _update_state_signals(is_sprinting: bool) -> void:
	var horizontal_speed: float = Vector2(velocity.x, velocity.z).length()
	var max_speed: float = maxf(movement_config.sprint_speed, 0.01)
	speed_ratio_changed.emit(clampf(horizontal_speed / max_speed, 0.0, 1.0))
	speed_mps_changed.emit(horizontal_speed)

	var next_state: StringName = &"idle"
	if not is_on_floor():
		next_state = &"air"
	elif horizontal_speed > 0.25:
		next_state = &"sprint" if is_sprinting else &"walk"

	if next_state != _current_state:
		_current_state = next_state
		movement_state_changed.emit(_current_state)
