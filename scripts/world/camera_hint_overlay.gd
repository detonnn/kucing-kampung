class_name CameraHintOverlay
extends CanvasLayer

## Menampilkan petunjuk kontrol kamera & gerak dasar di browser berdasarkan signal ThirdPersonCamera.

@export var camera_path: NodePath

@onready var _hint_label: Label = $MarginContainer/PanelContainer/HintLabel

const HINT_UNLOCKED: String = "Klik layar untuk kunci kamera | WASD Gerak | Shift Lari | Space Lompat | F3 FPS"
const HINT_LOCKED: String = "WASD Gerak | Shift Lari | Space Lompat | F3 FPS | Esc Lepas kursor"


func _ready() -> void:
	_update_hint(false)
	if not camera_path.is_empty() and has_node(camera_path):
		var cam_node: Node = get_node(camera_path)
		if cam_node is ThirdPersonCamera:
			var cam: ThirdPersonCamera = cam_node as ThirdPersonCamera
			cam.mouse_capture_changed.connect(_on_mouse_capture_changed)


func _on_mouse_capture_changed(is_captured: bool) -> void:
	_update_hint(is_captured)


func _update_hint(is_captured: bool) -> void:
	if _hint_label != null:
		_hint_label.text = HINT_LOCKED if is_captured else HINT_UNLOCKED
