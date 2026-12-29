class_name SwayingLaundry
extends Node3D

## Menggerakkan baju/handuk pada jemuran agar bergoyang lembut tertiup angin kampung.

@export var wind_speed: float = 2.0
@export var wind_amplitude_deg: float = 11.0
@export var phase_spread: float = 0.85

var _cloth_pivots: Array[Node3D] = []
var _time: float = 0.0


func _ready() -> void:
	set_meta("dynamic_visual", true)
	for child: Node in get_children():
		if child is Node3D and child.name.begins_with("ClothPivot_"):
			_cloth_pivots.append(child as Node3D)


func _process(delta: float) -> void:
	_time += delta * wind_speed
	var amp_rad: float = deg_to_rad(wind_amplitude_deg)
	for i: int in range(_cloth_pivots.size()):
		var pivot: Node3D = _cloth_pivots[i]
		var phase: float = _time + float(i) * phase_spread
		pivot.rotation.z = sin(phase) * amp_rad + sin(phase * 1.7) * (amp_rad * 0.28)
