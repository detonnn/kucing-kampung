extends SceneTree

## Tes headless M1.5: verifikasi vektor hidung vs vektor velocity pada 8 arah (berbagai sudut kamera),
## transparansi penghalang kamera, penutupan area, dan genangan organik.


func _init() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var packed: PackedScene = load("res://scenes/world/pasar_map.tscn") as PackedScene
	if packed == null:
		push_error("Gagal memuat res://scenes/world/pasar_map.tscn")
		quit(1)
		return

	var map_root: Node3D = packed.instantiate() as Node3D
	root.add_child(map_root)

	for _i: int in range(15):
		await physics_frame

	var player: CatController = map_root.get_node("PlayerCat") as CatController
	var cam: ThirdPersonCamera = map_root.get_node("PlayerCat/CameraRig") as ThirdPersonCamera
	var gang: KampungGangSliceBuilder = map_root.get_node("KampungGangSlice") as KampungGangSliceBuilder

	# 1. Cek spawn awal menapak lantai & kit stats
	print("CHECK_SPAWN pos=", player.global_position, " on_floor=", player.is_on_floor())
	if not player.is_on_floor():
		push_error("PlayerCat tidak menapak lantai di area awal!")
		quit(1)
		return
	print("CHECK_KIT_STATS ", gang.get_kit_stats())

	# 2. Cek 8 arah gerak di area datar Pasar (mempertahankan rotasi spawn PlayerCat -90 deg + uji 2 sudut kamera)
	var directions: Array[Dictionary] = [
		{"name": "W (Maju)", "input": Vector2(0.0, -1.0)},
		{"name": "W+D (Maju-Kanan)", "input": Vector2(1.0, -1.0).normalized()},
		{"name": "D (Kanan)", "input": Vector2(1.0, 0.0)},
		{"name": "S+D (Mundur-Kanan)", "input": Vector2(1.0, 1.0).normalized()},
		{"name": "S (Mundur)", "input": Vector2(0.0, 1.0)},
		{"name": "S+A (Mundur-Kiri)", "input": Vector2(-1.0, 1.0).normalized()},
		{"name": "A (Kiri)", "input": Vector2(-1.0, 0.0)},
		{"name": "W+A (Maju-Kiri)", "input": Vector2(-1.0, -1.0).normalized()},
	]

	var camera_angles: Array[float] = [-90.0, 35.0]
	var min_dot: float = 1.0

	for cam_deg: float in camera_angles:
		cam.set_yaw_degrees(cam_deg)
		print("--- TEST 8 ARAH (CameraYaw=%.1f deg, PlayerSpawnRotY=%.1f deg) ---" % [cam_deg, rad_to_deg(player.rotation.y)])
		for entry: Dictionary in directions:
			# Reset ke tengah lapang Pasar yang bebas halangan
			player.global_position = Vector3(0.0, 0.1, 0.0)
			player.velocity = Vector3.ZERO
			var dir_input: Vector2 = entry["input"] as Vector2
			player.set_test_move_input(dir_input, true)

			for _step: int in range(45):
				await physics_frame

			var vel_xz: Vector3 = Vector3(player.velocity.x, 0.0, player.velocity.z)
			if vel_xz.length() < 0.5:
				push_error("Velocity terlalu kecil pada arah %s" % String(entry["name"]))
				quit(1)
				return

			var vel_dir: Vector3 = vel_xz.normalized()
			var nose_dir: Vector3 = player.get_nose_forward()
			var dot_val: float = nose_dir.dot(vel_dir)
			min_dot = minf(min_dot, dot_val)
			print("  %-18s nose=(%.3f, %.3f) vel=(%.3f, %.3f) dot=%.5f" % [
				String(entry["name"]), nose_dir.x, nose_dir.z, vel_dir.x, vel_dir.z, dot_val
			])
			if dot_val < 0.99:
				push_error("BUG ARAH: hidung tidak sejajar velocity pada %s (dot=%.4f)" % [String(entry["name"]), dot_val])
				quit(1)
				return

	player.set_test_move_input(Vector2.ZERO, false)
	print("CHECK_8_DIR PASS (min_dot=%.5f)" % min_dot)

	# 3. Cek transparansi penghalang kamera (letakkan kucing di balik TiangListrik1 di x=19.3, z=1.85)
	player.global_position = Vector3(20.6, 0.1, 1.85)
	player.velocity = Vector3.ZERO
	cam.set_yaw_degrees(-90.0)
	for _f: int in range(25):
		await physics_frame
		await process_frame

	var pole_mesh: MeshInstance3D = _find_first_mesh(gang.get_node("TiangListrik1"))
	if pole_mesh == null:
		push_error("Mesh TiangListrik1 tidak ditemukan setelah batching!")
		quit(1)
		return
	print("CHECK_OCCLUDER TiangListrik1 transparency=%.3f" % pole_mesh.transparency)
	if pole_mesh.transparency <= 0.05:
		push_error("Penghalang kamera (TiangListrik1) tidak menjadi transparan!")
		quit(1)
		return

	# 4. Cek penutupan keliling kampung penuh (tidak ada celah terbuka ke luar selain pintu Pasar)
	var space_state: PhysicsDirectSpaceState3D = map_root.get_world_3d().direct_space_state
	var boundary_probes: Array[Dictionary] = [
		{"name": "MasukSelatan", "from": Vector3(17.9, 0.8, 1.2), "to": Vector3(17.9, 0.8, 4.5)},
		{"name": "MasukUtara", "from": Vector3(18.5, 0.8, 0.6), "to": Vector3(18.5, 0.8, -2.5)},
		{"name": "SudutSelatanBelok", "from": Vector3(31.6, 0.8, 1.2), "to": Vector3(31.6, 0.8, 4.8)},
		{"name": "UjungBuntuTimur", "from": Vector3(34.2, 0.8, 0.65), "to": Vector3(38.0, 0.8, 0.65)},
		{"name": "BuntuUtaraBarat", "from": Vector3(20.0, 0.8, -18.5), "to": Vector3(16.0, 0.8, -18.5)},
		{"name": "BuntuSelatan", "from": Vector3(21.0, 0.8, 10.2), "to": Vector3(16.5, 0.8, 10.2)},
		{"name": "TepiTimurLapangan", "from": Vector3(47.5, 0.8, -4.5), "to": Vector3(53.0, 0.8, -4.5)},
	]
	for probe: Dictionary in boundary_probes:
		var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(probe["from"] as Vector3, probe["to"] as Vector3, 1)
		var hit: Dictionary = space_state.intersect_ray(q)
		if hit.is_empty():
			push_error("CELAH TERBUKA terdeteksi di %s!" % String(probe["name"]))
			quit(1)
			return
		print("  BOUNDARY %-18s TERTUTUP oleh %s" % [String(probe["name"]), (hit["collider"] as Node).name])

	# 5. Cek landmark M1.6 & kehidupan kampung hadir (Warung, Pos Ronda, Musala, Gerobak Bakso, Ayam, Jemuran bergoyang)
	var required_nodes: Array[String] = [
		"WarungKelontong", "PosRonda", "MusalaKecil", "GerobakBakso",
		"MotorGangUtama", "MotorWarung", "GalonAwal", "SapuAwal",
		"AyamLapangan1", "AyamSelatan", "JemuranAwal", "BatchedStaticVisuals"
	]
	for req_name: String in required_nodes:
		if not gang.has_node(req_name):
			push_error("Node M1.6 wajib tidak ditemukan: %s" % req_name)
			quit(1)
			return
	print("CHECK_M16_LANDMARKS PASS (%d node utama terverifikasi)" % required_nodes.size())

	print("ALL_M16_TESTS_PASSED")
	quit(0)


func _find_first_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for child: Node in node.get_children():
		var found: MeshInstance3D = _find_first_mesh(child)
		if found != null:
			return found
	return null
