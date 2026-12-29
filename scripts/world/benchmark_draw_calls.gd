extends SceneTree

## Benchmark draw calls pada beberapa titik kamera terberat (dipakai untuk laporan sebelum & sesudah optimasi M1.6).


func _init() -> void:
	call_deferred("_run_benchmark")


func _run_benchmark() -> void:
	var packed: PackedScene = load("res://scenes/world/pasar_map.tscn") as PackedScene
	if packed == null:
		push_error("Gagal memuat pasar_map.tscn")
		quit(1)
		return

	var map_root: Node3D = packed.instantiate() as Node3D
	root.add_child(map_root)

	# Matikan input capture player camera, pakai kamera benchmark di beberapa sudut terberat
	var bench_cam: Camera3D = Camera3D.new()
	bench_cam.fov = 75.0
	bench_cam.far = 160.0
	map_root.add_child(bench_cam)
	bench_cam.make_current()

	# Tunggu 2 frame agar queue_free() dari StaticMeshBatcher sudah bersih sebelum hitung node aktif
	await process_frame
	await process_frame

	var mesh_counts: Dictionary = _count_nodes(map_root)
	print("BENCH_NODES mesh_instances=%d multimesh_instances=%d" % [
		int(mesh_counts["mesh"]), int(mesh_counts["multimesh"])
	])

	var vantage_points: Array[Dictionary] = [
		{"name": "GangAwalTimur", "pos": Vector3(18.0, 1.4, 0.9), "look": Vector3(31.0, 1.4, 0.9)},
		{"name": "PasarKeGang", "pos": Vector3(-8.0, 4.5, 8.0), "look": Vector3(26.0, 1.5, 0.0)},
		{"name": "AtapOverview", "pos": Vector3(16.0, 12.0, 14.0), "look": Vector3(38.0, 1.0, -6.0)},
		{"name": "LapanganKampung", "pos": Vector3(41.0, 2.2, 1.5), "look": Vector3(45.0, 1.6, -11.0)},
		{"name": "MusalaOverview", "pos": Vector3(28.0, 3.0, -17.0), "look": Vector3(38.0, 1.8, -18.2)},
	]

	var max_draw_calls: int = 0
	var max_point_name: String = ""
	for vp: Dictionary in vantage_points:
		bench_cam.global_position = vp["pos"] as Vector3
		bench_cam.look_at(vp["look"] as Vector3, Vector3.UP)
		for _i: int in range(6):
			await process_frame
		var dc: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		var objs: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
		var prims: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		print("BENCH_VIEW %-16s draw_calls=%d objects=%d primitives=%d" % [String(vp["name"]), dc, objs, prims])
		if dc > max_draw_calls:
			max_draw_calls = dc
			max_point_name = String(vp["name"])

	print("BENCH_PEAK point=%s max_draw_calls=%d" % [max_point_name, max_draw_calls])
	quit(0)


func _count_nodes(node: Node) -> Dictionary:
	var counts: Dictionary = {"mesh": 0, "multimesh": 0}
	_walk(node, counts)
	return counts


func _walk(node: Node, counts: Dictionary) -> void:
	if node is MeshInstance3D:
		counts["mesh"] = int(counts["mesh"]) + 1
	elif node is MultiMeshInstance3D:
		counts["multimesh"] = int(counts["multimesh"]) + 1
	for child: Node in node.get_children():
		_walk(child, counts)
