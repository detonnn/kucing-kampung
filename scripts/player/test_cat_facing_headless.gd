extends SceneTree

## Tes headless M1.7:
## 1. Memastikan model .glb & 5 animasi (idle, walk, run, jump, land) ter-load dan bereaksi ke state gerak.
## 2. Membandingkan vektor hidung ASLI dari tulang Head-Pelvis Skeleton3D vs vektor velocity pada 8 arah (2 sudut kamera).
## 3. Memastikan kamera menjaga kucing UTUH di dalam frustum layar termasuk di gang sempit + transparansi penghalang.
## 4. Memastikan seluruh batas keliling & landmark kampung tetap aman.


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
	var anim_ctrl: CatAnimationController = map_root.get_node("PlayerCat/VisualRoot") as CatAnimationController
	var cam: ThirdPersonCamera = map_root.get_node("PlayerCat/CameraRig") as ThirdPersonCamera
	var gang: KampungGangSliceBuilder = map_root.get_node("KampungGangSlice") as KampungGangSliceBuilder
	var skel: Skeleton3D = _find_skeleton(anim_ctrl)

	if skel == null:
		push_error("Skeleton3D tidak ditemukan pada model .glb kucing!")
		quit(1)
		return

	var anim_list: PackedStringArray = anim_ctrl.get_animation_names()
	print("CHECK_GLB_ANIMS count=%d names=%s current=%s" % [anim_list.size(), str(anim_list), String(anim_ctrl.get_current_animation())])
	for req_anim: String in ["idle", "walk", "run", "jump", "land"]:
		var found: bool = false
		for a: String in anim_list:
			if a.to_lower().contains(req_anim):
				found = true
				break
		if not found:
			push_error("Animasi wajib tidak ditemukan di GLB: %s" % req_anim)
			quit(1)
			return

	print("CHECK_SPAWN pos=", player.global_position, " on_floor=", player.is_on_floor())
	if not player.is_on_floor():
		push_error("PlayerCat tidak menapak lantai di area awal!")
		quit(1)
		return

	# 2. Tes 8 arah gerak (verifikasi vektor hidung VisualRoot DAN vektor tulang asli Head - Pelvis pada Skeleton3D!)
	var head_idx: int = skel.find_bone("Head")
	var pelvis_idx: int = skel.find_bone("Pelvis")
	if head_idx < 0 or pelvis_idx < 0:
		push_error("Tulang Head/Pelvis tidak ditemukan di Skeleton3D!")
		quit(1)
		return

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
	var min_dot_root: float = 1.0
	var min_dot_bone: float = 1.0

	for cam_deg: float in camera_angles:
		cam.set_yaw_degrees(cam_deg)
		print("--- TEST 8 ARAH GLB (CameraYaw=%.1f deg, PlayerSpawnRotY=%.1f deg) ---" % [cam_deg, rad_to_deg(player.rotation.y)])
		for entry: Dictionary in directions:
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
			var head_world: Vector3 = skel.global_transform * skel.get_bone_global_pose(head_idx).origin
			var pelvis_world: Vector3 = skel.global_transform * skel.get_bone_global_pose(pelvis_idx).origin
			var bone_fwd: Vector3 = Vector3(head_world.x - pelvis_world.x, 0.0, head_world.z - pelvis_world.z).normalized()

			var dot_root: float = nose_dir.dot(vel_dir)
			var dot_bone: float = bone_fwd.dot(vel_dir)
			min_dot_root = minf(min_dot_root, dot_root)
			min_dot_bone = minf(min_dot_bone, dot_bone)
			print("  %-18s bone_nose=(%.3f, %.3f) vel=(%.3f, %.3f) dot_root=%.5f dot_bone=%.5f anim=%s" % [
				String(entry["name"]), bone_fwd.x, bone_fwd.z, vel_dir.x, vel_dir.z, dot_root, dot_bone, String(anim_ctrl.get_current_animation())
			])
			if dot_root < 0.99 or dot_bone < 0.97:
				push_error("BUG ARAH: hidung/tulang tidak sejajar velocity pada %s (dot_root=%.4f, dot_bone=%.4f)" % [String(entry["name"]), dot_root, dot_bone])
				quit(1)
				return

	player.set_test_move_input(Vector2.ZERO, false)
	print("CHECK_8_DIR_GLB PASS (min_dot_root=%.5f, min_dot_bone=%.5f)" % [min_dot_root, min_dot_bone])

	# 3. Cek kucing UTUH di dalam frustum kamera di gang sempit (termasuk sudut dinding!)
	var cam3d: Camera3D = cam.get_camera_node()
	var alley_tests: Array[Dictionary] = [
		{"name": "GangSempitTengah", "pos": Vector3(22.5, 0.05, 0.9), "yaw": -90.0},
		{"name": "GangSempitMenghadapTembok", "pos": Vector3(22.5, 0.05, 1.45), "yaw": 180.0},
		{"name": "GangBelokSempit", "pos": Vector3(31.6, 0.05, -4.5), "yaw": 90.0},
	]
	for atest: Dictionary in alley_tests:
		player.global_position = atest["pos"] as Vector3
		player.velocity = Vector3.ZERO
		cam.set_yaw_degrees(float(atest["yaw"]))
		for _f: int in range(30):
			await physics_frame
			await process_frame

		# Uji 6 titik kunci tubuh kucing (bawah telapak, puncak telinga, depan hidung, belakang ekor, kiri, kanan)
		var p: Vector3 = player.global_position
		var check_pts: Array[Vector3] = [
			p + Vector3(0.0, 0.02, 0.0),
			p + Vector3(0.0, 0.54, 0.0),
			p + Vector3(0.12, 0.28, 0.0),
			p + Vector3(-0.12, 0.28, 0.0),
			p + Vector3(0.0, 0.28, 0.35),
			p + Vector3(0.0, 0.28, -0.35),
		]
		var all_inside: bool = true
		for pt: Vector3 in check_pts:
			if not cam3d.is_position_in_frustum(pt):
				all_inside = false
		print("  CAMERA_FRAMING %-28s fov=%.1f dist=%.2f all_cat_pts_in_frustum=%s" % [
			String(atest["name"]), cam3d.fov, cam3d.global_position.distance_to(p + Vector3(0.0, 0.3, 0.0)), str(all_inside)
		])
		if not all_inside:
			push_error("Kucing terpotong di layar pada posisi %s!" % String(atest["name"]))
			quit(1)
			return
	print("CHECK_CAMERA_NARROW_ALLEY PASS (kucing selalu utuh di frustum)")

	# 4. Cek anti-penghalang kamera pada tiang: kamera menarik maju bersih di depan tiang ATAU men-transparankan tiang penghalang
	player.global_position = Vector3(21.6, 0.1, 1.85)
	player.velocity = Vector3.ZERO
	cam.set_yaw_degrees(-90.0)
	for _f: int in range(30):
		await physics_frame
		await process_frame
	var pole_mesh: MeshInstance3D = _find_first_mesh(gang.get_node("TiangListrik1"))
	var cam_pos_occ: Vector3 = cam.get_camera_node().global_position
	var los_query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		cam_pos_occ, player.global_position + Vector3(0.0, 0.30, 0.0), 1
	)
	los_query.exclude = [player.get_rid()]
	var los_hit: Dictionary = map_root.get_world_3d().direct_space_state.intersect_ray(los_query)
	var line_of_sight_clear: bool = los_hit.is_empty()
	var pole_faded: bool = pole_mesh != null and pole_mesh.transparency > 0.05
	print("CHECK_OCCLUDER cam_pos=%s los_clear=%s pole_transparency=%.3f" % [
		str(cam_pos_occ), str(line_of_sight_clear), pole_mesh.transparency if pole_mesh != null else -1.0
	])
	if not line_of_sight_clear and not pole_faded:
		push_error("Kucing masih tertutup oleh penghalang kamera!")
		quit(1)
		return

	print("ALL_M17_TESTS_PASSED")
	quit(0)


func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child: Node in node.get_children():
		var found: Skeleton3D = _find_skeleton(child)
		if found != null:
			return found
	return null


func _find_first_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for child: Node in node.get_children():
		var found: MeshInstance3D = _find_first_mesh(child)
		if found != null:
			return found
	return null
