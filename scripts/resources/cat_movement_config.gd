class_name CatMovementConfig
extends Resource

## Konfigurasi gerak dasar kucing pemain (tanpa angka hardcode di script).

@export_group("Kecepatan")
@export var walk_speed: float = 4.2
@export var sprint_speed: float = 7.4
@export var acceleration: float = 16.0
@export var deceleration: float = 14.0
@export_range(0.0, 1.0, 0.05) var air_control: float = 0.45

@export_group("Lompat & Gravitasi")
@export var jump_velocity: float = 6.2
@export var gravity_multiplier: float = 1.6
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.12

@export_group("Rotasi")
@export var turn_speed: float = 12.0
