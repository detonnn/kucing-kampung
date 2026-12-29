class_name FpsCounterOverlay
extends CanvasLayer

## Penghitung FPS & draw calls ringan yang di-toggle lewat tombol F3.

signal visibility_toggled(is_visible: bool)

@export var update_interval: float = 0.25
@export var start_visible: bool = false

var _panel: PanelContainer = null
var _label: Label = null
var _elapsed: float = 0.0


func _ready() -> void:
	layer = 20
	_build_ui()
	visible = start_visible


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_fps"):
		visible = not visible
		visibility_toggled.emit(visible)
		if visible:
			_refresh_metrics()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible:
		return
	_elapsed += delta
	if _elapsed >= update_interval:
		_elapsed = 0.0
		_refresh_metrics()


func _refresh_metrics() -> void:
	if _label == null:
		return
	var fps: int = Engine.get_frames_per_second()
	var draw_calls: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var objects: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	_label.text = "FPS: %d  |  Draw Calls: %d  |  Obj: %d" % [fps, draw_calls, objects]


func _build_ui() -> void:
	var margin: MarginContainer = MarginContainer.new()
	margin.anchor_left = 0.0
	margin.anchor_top = 0.0
	margin.offset_left = 12.0
	margin.offset_top = 12.0
	add_child(margin)

	_panel = PanelContainer.new()
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.09, 0.11, 0.78)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	_panel.add_theme_stylebox_override("panel", style)
	margin.add_child(_panel)

	_label = Label.new()
	_label.text = "FPS: --"
	_label.add_theme_font_size_override("font_size", 14)
	_label.add_theme_color_override("font_color", Color(0.75, 0.95, 0.76, 1.0))
	_panel.add_child(_label)
