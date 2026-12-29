class_name CatAnimationController
extends Node3D

## Mengendalikan AnimationPlayer pada model .glb kucing berdasarkan signal CatController.
## Menjamin animasi idle/walk/run loop mulus dan kecepatan langkah selaras dengan kecepatan gerak (anti meluncur).

@export var controller_path: NodePath = NodePath("..")
@export var model_path: NodePath = NodePath("CatModel")

@export_group("Kecepatan Referensi (Anti Kaki Meluncur)")
@export var walk_reference_speed: float = 2.6
@export var run_reference_speed: float = 5.4
@export var min_locomotion_scale: float = 0.65
@export var max_locomotion_scale: float = 1.95
@export var blend_locomotion: float = 0.14
@export var blend_action: float = 0.06

var _anim_player: AnimationPlayer = null
var _state: StringName = &"idle"
var _horizontal_speed: float = 0.0
var _playing_land: bool = false
var _clip_names: Dictionary = {}


func _ready() -> void:
	_find_animation_player()
	_configure_loop_modes()
	_connect_controller_signals()
	_play_clip(&"idle", 0.0)


func get_animation_names() -> PackedStringArray:
	if _anim_player == null:
		return PackedStringArray()
	return _anim_player.get_animation_list()


func get_current_animation() -> StringName:
	if _anim_player == null:
		return &""
	return StringName(_anim_player.current_animation)


func _find_animation_player() -> void:
	var search_root: Node = get_node_or_null(model_path)
	if search_root == null:
		search_root = self
	_anim_player = _find_node_by_type(search_root)
	if _anim_player != null:
		_anim_player.animation_finished.connect(_on_animation_finished)
		for anim_name: String in _anim_player.get_animation_list():
			var lower: String = anim_name.to_lower()
			if lower.contains("idle"):
				_clip_names[&"idle"] = anim_name
			elif lower.contains("walk"):
				_clip_names[&"walk"] = anim_name
			elif lower.contains("run"):
				_clip_names[&"run"] = anim_name
			elif lower.contains("jump"):
				_clip_names[&"jump"] = anim_name
			elif lower.contains("land"):
				_clip_names[&"land"] = anim_name


func _configure_loop_modes() -> void:
	if _anim_player == null:
		return
	for key: StringName in [&"idle", &"walk", &"run"]:
		if _clip_names.has(key):
			var anim: Animation = _anim_player.get_animation(String(_clip_names[key]))
			if anim != null:
				anim.loop_mode = Animation.LOOP_LINEAR
	for key: StringName in [&"jump", &"land"]:
		if _clip_names.has(key):
			var anim: Animation = _anim_player.get_animation(String(_clip_names[key]))
			if anim != null:
				anim.loop_mode = Animation.LOOP_NONE


func _connect_controller_signals() -> void:
	if not has_node(controller_path):
		return
	var node: Node = get_node(controller_path)
	if node is CatController:
		var ctrl: CatController = node as CatController
		ctrl.movement_state_changed.connect(_on_movement_state_changed)
		ctrl.speed_mps_changed.connect(_on_speed_mps_changed)
		ctrl.jumped.connect(_on_jumped)
		ctrl.landed.connect(_on_landed)


func _on_movement_state_changed(state_name: StringName) -> void:
	_state = state_name
	if _playing_land and state_name != &"air":
		return
	_sync_locomotion_clip()


func _on_speed_mps_changed(speed_mps: float) -> void:
	_horizontal_speed = speed_mps
	if _anim_player == null or _playing_land:
		return
	if _state == &"walk":
		_anim_player.speed_scale = clampf(_horizontal_speed / maxf(walk_reference_speed, 0.1), min_locomotion_scale, max_locomotion_scale)
	elif _state == &"sprint":
		_anim_player.speed_scale = clampf(_horizontal_speed / maxf(run_reference_speed, 0.1), min_locomotion_scale, max_locomotion_scale)
	else:
		_anim_player.speed_scale = 1.0


func _on_jumped() -> void:
	_playing_land = false
	if _anim_player != null:
		_anim_player.speed_scale = 1.0
	_play_clip(&"jump", blend_action)


func _on_landed(_impact_speed: float) -> void:
	if _clip_names.has(&"land"):
		_playing_land = true
		if _anim_player != null:
			_anim_player.speed_scale = 1.15
		_play_clip(&"land", blend_action)
	else:
		_sync_locomotion_clip()


func _on_animation_finished(anim_name: StringName) -> void:
	if _clip_names.has(&"land") and String(anim_name) == String(_clip_names[&"land"]):
		_playing_land = false
		_sync_locomotion_clip()


func _sync_locomotion_clip() -> void:
	match _state:
		&"idle":
			if _anim_player != null:
				_anim_player.speed_scale = 1.0
			_play_clip(&"idle", blend_locomotion)
		&"walk":
			_play_clip(&"walk", blend_locomotion)
		&"sprint":
			_play_clip(&"run", blend_locomotion)
		&"air":
			if _anim_player != null:
				_anim_player.speed_scale = 1.0
			_play_clip(&"jump", blend_action)


func _play_clip(key: StringName, blend: float) -> void:
	if _anim_player == null or not _clip_names.has(key):
		return
	var target_name: String = String(_clip_names[key])
	if _anim_player.current_animation == target_name and _anim_player.is_playing():
		return
	_anim_player.play(target_name, blend)


func _find_node_by_type(root_node: Node) -> AnimationPlayer:
	if root_node is AnimationPlayer:
		return root_node as AnimationPlayer
	for child: Node in root_node.get_children():
		var found: AnimationPlayer = _find_node_by_type(child)
		if found != null:
			return found
	return null
