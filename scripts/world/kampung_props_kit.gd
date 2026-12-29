class_name KampungPropsKit
extends RefCounted

## Kit landmark & properti kehidupan kampung (warung kelontong, pos ronda, musala kecil, motor parkir, gerobak bakso, galon, sapu lidi).

var _kit: KampungModularKit


func _init(kit: KampungModularKit) -> void:
	_kit = kit


func build_warung_kelontong(parent: Node3D, node_name: String, pos: Vector3, yaw: float) -> Node3D:
	## Warung kelontong khas kampung: etalase, jajanan gantung, galon, tabung gas melon, kanopi seng walkable, bangku kayu.
	var root: Node3D = _make_root(parent, node_name, pos, yaw)
	var w: float = 4.6
	var d: float = 3.6
	var h: float = 3.0

	# Badan warung
	_kit.add_solid_box(root, "BadanWarung", Vector3(w, h, d), Vector3(0.0, h * 0.5, 0.0), &"warung_mint")
	_kit.add_visual_box(root, "LumutWarung", Vector3(w + 0.04, 0.40, d + 0.04), Vector3(0.0, 0.20, 0.0), &"moss_dark")

	# Jendela jualan terbuka & etalase kaca di fasad depan (+Z)
	var fz: float = d * 0.5
	_kit.add_solid_box(root, "MejaEtalase", Vector3(2.6, 0.92, 0.65), Vector3(-0.3, 0.46, fz + 0.22), &"wood_frame")
	_kit.add_visual_box(root, "KacaEtalase", Vector3(2.4, 0.56, 0.48), Vector3(-0.3, 1.20, fz + 0.18), &"glass_nako")
	_kit.add_visual_box(root, "PapanNamaWarung", Vector3(2.8, 0.42, 0.08), Vector3(0.0, 2.62, fz + 0.08), &"tarp_blue")

	# Deretan sachet jajanan warna-warni menggantung di depan etalase
	var snack_mats: Array[StringName] = [&"laundry_red", &"laundry_white", &"laundry_blue", &"gas_green"]
	for i: int in range(4):
		var sx: float = -1.25 + float(i) * 0.62
		var sm: MeshInstance3D = _kit.add_visual_box(root, "Sachet_%d" % i, Vector3(0.16, 0.62, 0.06), Vector3(sx, 1.85, fz + 0.36), snack_mats[i])
		sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Pintu samping warung
	_kit.build_door_and_nako(root, Vector3(1.55, 0.0, fz + 0.03), 0.0, true, 1.8)

	# Kanopi seng depan walkable (y = 2.30m) + atap seng utama (y = 3.12m) -> jalur parkour!
	var canopy: StaticBody3D = _kit.add_solid_box(root, "KanopiWarung", Vector3(w + 0.6, 0.10, 1.55), Vector3(0.0, 2.32, fz + 0.72), &"seng_grey")
	canopy.rotation.x = deg_to_rad(8.0)
	_kit.add_solid_cyl(root, "TiangWarungKiri", 0.05, 2.25, Vector3(-w * 0.48, 1.12, fz + 1.32), &"wood_dark", 6)
	_kit.add_solid_cyl(root, "TiangWarungKanan", 0.05, 2.25, Vector3(w * 0.48, 1.12, fz + 1.32), &"wood_dark", 6)
	var main_roof: StaticBody3D = _kit.add_solid_box(root, "AtapWarung", Vector3(w + 0.6, 0.14, d + 0.6), Vector3(0.0, h + 0.14, 0.0), &"seng_rust")
	main_roof.rotation.x = deg_to_rad(5.0)

	# Bangku kayu panjang, galon, & tabung gas elpiji 3kg (hijau melon) di depan warung
	_kit.add_solid_box(root, "BangkuWarung", Vector3(1.75, 0.46, 0.42), Vector3(-0.9, 0.23, fz + 1.12), &"wood_dark")
	build_galon_cluster(root, "GalonWarung", Vector3(1.45, 0.0, fz + 0.85), 0.2, 3)
	_kit.add_solid_cyl(root, "GasMelon1", 0.14, 0.34, Vector3(-1.95, 0.17, fz + 0.65), &"gas_green", 8)
	_kit.add_solid_cyl(root, "GasMelon2", 0.14, 0.34, Vector3(-1.62, 0.17, fz + 0.68), &"gas_green", 8)
	return root


func build_pos_ronda(parent: Node3D, node_name: String, pos: Vector3, yaw: float) -> Node3D:
	## Pos ronda kayu/beton berpanggung dengan kentongan, papan jadwal, bangku, dan atap genteng walkable.
	var root: Node3D = _make_root(parent, node_name, pos, yaw)
	var w: float = 2.8
	var d: float = 2.4

	# Panggung beton + anak tangga kecil
	_kit.add_solid_box(root, "PanggungRonda", Vector3(w, 0.48, d), Vector3(0.0, 0.24, 0.0), &"concrete_trim")
	_kit.add_solid_box(root, "TanggaRonda", Vector3(1.1, 0.24, 0.45), Vector3(0.0, 0.12, d * 0.5 + 0.22), &"concrete_trim")

	# 4 Tiang kayu sudut + pagar sandaran belakang & samping
	var hx: float = w * 0.44
	var hz: float = d * 0.44
	_kit.add_solid_box(root, "TiangRondaBL", Vector3(0.12, 2.35, 0.12), Vector3(-hx, 1.62, -hz), &"wood_dark")
	_kit.add_solid_box(root, "TiangRondaBR", Vector3(0.12, 2.35, 0.12), Vector3(hx, 1.62, -hz), &"wood_dark")
	_kit.add_solid_box(root, "TiangRondaFL", Vector3(0.12, 2.35, 0.12), Vector3(-hx, 1.62, hz), &"wood_dark")
	_kit.add_solid_box(root, "TiangRondaFR", Vector3(0.12, 2.35, 0.12), Vector3(hx, 1.62, hz), &"wood_dark")
	_kit.add_solid_box(root, "SandaranBelakang", Vector3(w - 0.1, 0.95, 0.10), Vector3(0.0, 0.95, -hz), &"wood_frame")
	_kit.add_solid_box(root, "SandaranKiri", Vector3(0.10, 0.85, d - 0.2), Vector3(-hx, 0.90, 0.0), &"wood_frame")
	_kit.add_solid_box(root, "BangkuRonda", Vector3(w - 0.4, 0.38, 0.55), Vector3(0.0, 0.67, -hz + 0.35), &"wood_dark")

	# Kentongan kayu menggantung di tiang depan kanan + papan jadwal ronda
	_kit.add_visual_cyl(root, "Kentongan", 0.08, 0.58, Vector3(hx + 0.14, 1.85, hz), &"wood_frame", 8)
	_kit.add_visual_box(root, "PapanJadwal", Vector3(0.85, 0.55, 0.05), Vector3(0.0, 1.85, -hz + 0.08), &"plaster_weathered")

	# Atap genteng limas/pelana walkable pada ketinggian ~2.95m
	_kit.add_solid_box(root, "AlasAtapRonda", Vector3(w + 0.65, 0.14, d + 0.65), Vector3(0.0, 2.84, 0.0), &"genteng_weathered")
	var s1: StaticBody3D = _kit.add_solid_box(root, "AtapRondaDepan", Vector3(w + 0.65, 0.10, (d + 0.65) * 0.58), Vector3(0.0, 3.08, d * 0.22), &"genteng_terracotta")
	s1.rotation.x = deg_to_rad(20.0)
	var s2: StaticBody3D = _kit.add_solid_box(root, "AtapRondaBelakang", Vector3(w + 0.65, 0.10, (d + 0.65) * 0.58), Vector3(0.0, 3.08, -d * 0.22), &"genteng_weathered")
	s2.rotation.x = deg_to_rad(-20.0)

	build_sapu_lidi(root, "SapuPosRonda", Vector3(-hx - 0.16, 0.0, hz - 0.2), deg_to_rad(25.0))
	return root


func build_musala_kecil(parent: Node3D, node_name: String, pos: Vector3, yaw: float) -> Node3D:
	## Musala kecil kampung: ruang salat, serambi bertiang, tempat wudhu ubin biru, rak sandal, dan atap berkubah kecil.
	var root: Node3D = _make_root(parent, node_name, pos, yaw)
	var w: float = 5.4
	var d: float = 4.6
	var h: float = 3.25

	# Ruang utama & pelataran serambi (+Z)
	_kit.add_solid_box(root, "RuangMusala", Vector3(w, h, d), Vector3(0.0, h * 0.5, 0.0), &"plaster_cream_muted")
	_kit.add_visual_box(root, "LisHijauMusala", Vector3(w + 0.05, 0.52, d + 0.05), Vector3(0.0, 0.26, 0.0), &"musala_green")
	_kit.add_visual_box(root, "LisAtasMusala", Vector3(w + 0.06, 0.24, d + 0.06), Vector3(0.0, h - 0.18, 0.0), &"musala_green")

	var fz: float = d * 0.5
	_kit.add_solid_box(root, "LantaiSerambi", Vector3(w + 0.4, 0.26, 1.8), Vector3(0.0, 0.13, fz + 0.90), &"curb_concrete")
	# 3 Tiang serambi
	for px: float in [-2.2, 0.0, 2.2]:
		_kit.add_solid_box(root, "TiangSerambi_%d" % roundi(px + 3.0), Vector3(0.22, 2.65, 0.22), Vector3(px, 1.55, fz + 1.55), &"musala_green")
	# Atap serambi
	_kit.add_solid_box(root, "AtapSerambi", Vector3(w + 0.6, 0.16, 2.1), Vector3(0.0, 2.95, fz + 0.95), &"musala_green")

	# Pintu & jendela musala
	_kit.build_door_and_nako(root, Vector3(0.0, 0.20, fz + 0.03), 0.0, true, 4.4)

	# Tempat wudhu di samping kiri serambi + keran
	_kit.add_solid_box(root, "BakWudhu", Vector3(1.4, 0.55, 1.1), Vector3(-w * 0.5 - 0.72, 0.275, fz - 0.4), &"tarp_blue")
	_kit.add_visual_box(root, "PipaWudhu", Vector3(1.2, 0.06, 0.06), Vector3(-w * 0.5 - 0.72, 0.92, fz - 0.85), &"iron_dark")

	# Rak sandal di tepi serambi
	_kit.add_solid_box(root, "RakSandal", Vector3(0.95, 0.42, 0.32), Vector3(2.0, 0.47, fz + 0.45), &"wood_frame")

	# Atap bertingkat + kubah mini perak
	_kit.add_solid_box(root, "AtapMusala1", Vector3(w + 0.8, 0.32, d + 0.8), Vector3(0.0, h + 0.16, 0.0), &"musala_green")
	_kit.add_solid_box(root, "AtapMusala2", Vector3(w * 0.68, 0.55, d * 0.68), Vector3(0.0, h + 0.58, 0.0), &"musala_green")
	_kit.add_visual_cyl(root, "LeherKubah", 0.78, 0.45, Vector3(0.0, h + 1.05, 0.0), &"plaster_weathered", 10)
	_kit.add_visual_cyl(root, "KubahAtas", 0.62, 0.52, Vector3(0.0, h + 1.48, 0.0), &"dome_silver", 10)
	_kit.add_visual_cyl(root, "PuncakKubah", 0.06, 0.52, Vector3(0.0, h + 1.92, 0.0), &"dome_silver", 6)

	build_sapu_lidi(root, "SapuMusala", Vector3(2.55, 0.26, fz + 0.25), deg_to_rad(-20.0))
	return root


func build_parked_motorcycle(parent: Node3D, node_name: String, pos: Vector3, yaw: float, body_mat_key: StringName = &"moto_red") -> Node3D:
	## Motor bebek/matic parkir low-poly miring di standar samping (bisa dijadikan pijakan lompat rendah!).
	var root: Node3D = _make_root(parent, node_name, pos, yaw)
	var body_tilt: Node3D = Node3D.new()
	body_tilt.name = "Tilt"
	body_tilt.rotation.z = deg_to_rad(6.0)
	root.add_child(body_tilt)

	# Collider motor sederhana
	var col_body: StaticBody3D = StaticBody3D.new()
	col_body.name = "ColliderMotor"
	col_body.collision_layer = 1
	col_body.collision_mask = 0
	var col: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(0.62, 0.88, 1.72)
	col.shape = shape
	col.position = Vector3(0.0, 0.44, 0.0)
	col_body.add_child(col)
	root.add_child(col_body)

	# 2 Roda
	var w_front: MeshInstance3D = _kit.add_visual_cyl(body_tilt, "RodaDepan", 0.27, 0.11, Vector3(0.0, 0.27, -0.58), &"cable_black", 10)
	w_front.rotation.z = deg_to_rad(90.0)
	var w_back: MeshInstance3D = _kit.add_visual_cyl(body_tilt, "RodaBelakang", 0.27, 0.12, Vector3(0.0, 0.27, 0.56), &"cable_black", 10)
	w_back.rotation.z = deg_to_rad(90.0)

	# Bodi, sayap depan, jok, setang, spion, knalpot
	_kit.add_visual_box(body_tilt, "RangkaBawah", Vector3(0.30, 0.28, 1.10), Vector3(0.0, 0.40, 0.02), &"iron_dark")
	_kit.add_visual_box(body_tilt, "BodiBelakang", Vector3(0.36, 0.26, 0.78), Vector3(0.0, 0.58, 0.30), body_mat_key)
	var shield: MeshInstance3D = _kit.add_visual_box(body_tilt, "SayapDepan", Vector3(0.42, 0.56, 0.20), Vector3(0.0, 0.64, -0.44), body_mat_key)
	shield.rotation.x = deg_to_rad(-16.0)
	_kit.add_visual_box(body_tilt, "Jok", Vector3(0.30, 0.12, 0.68), Vector3(0.0, 0.74, 0.22), &"cable_black")
	_kit.add_visual_box(body_tilt, "KepalaSetang", Vector3(0.58, 0.12, 0.16), Vector3(0.0, 0.96, -0.42), body_mat_key)
	_kit.add_visual_box(body_tilt, "SpionL", Vector3(0.08, 0.12, 0.04), Vector3(-0.24, 1.10, -0.42), &"iron_dark")
	_kit.add_visual_box(body_tilt, "SpionR", Vector3(0.08, 0.12, 0.04), Vector3(0.24, 1.10, -0.42), &"iron_dark")
	var exhaust: MeshInstance3D = _kit.add_visual_cyl(body_tilt, "Knalpot", 0.05, 0.65, Vector3(0.18, 0.32, 0.34), &"seng_grey", 6)
	exhaust.rotation.x = deg_to_rad(80.0)
	return root


func build_gerobak_bakso(parent: Node3D, node_name: String, pos: Vector3, yaw: float) -> Node3D:
	## Gerobak bakso kayu-biru khas Indonesia dengan etalase, dandang aluminium, botol saus, dan 2 kursi bakso.
	var root: Node3D = _make_root(parent, node_name, pos, yaw)
	_kit.add_solid_box(root, "BadanGerobakBakso", Vector3(1.85, 0.92, 0.88), Vector3(0.0, 0.82, 0.0), &"tarp_blue")
	_kit.add_solid_box(root, "EtalaseBakso", Vector3(0.95, 0.62, 0.72), Vector3(-0.36, 1.56, 0.0), &"glass_nako")
	_kit.add_visual_box(root, "BingkaiEtalase", Vector3(1.00, 0.06, 0.76), Vector3(-0.36, 1.88, 0.0), &"wood_frame")
	_kit.add_visual_cyl(root, "DandangBakso", 0.28, 0.42, Vector3(0.50, 1.44, 0.0), &"dome_silver", 10)
	_kit.add_visual_cyl(root, "BotolSaus", 0.045, 0.18, Vector3(-0.62, 1.38, 0.20), &"laundry_red", 6)
	_kit.add_visual_cyl(root, "BotolKecap", 0.045, 0.18, Vector3(-0.48, 1.38, 0.20), &"cable_black", 6)

	# Tiang & atap terpal kecil
	_kit.add_solid_box(root, "AtapGerobakBakso", Vector3(2.1, 0.08, 1.15), Vector3(0.0, 2.25, 0.0), &"tarp_dark_teal")
	for sx: float in [-0.86, 0.86]:
		for sz: float in [-0.38, 0.38]:
			_kit.add_visual_box(root, "TiangB_%d_%d" % [roundi(sx + 2.0), roundi(sz + 2.0)], Vector3(0.06, 1.0, 0.06), Vector3(sx, 1.75, sz), &"wood_dark")

	# Roda & gagang
	var wl: MeshInstance3D = _kit.add_visual_cyl(root, "RodaBaksoL", 0.38, 0.10, Vector3(-0.42, 0.38, -0.48), &"cable_black", 10)
	wl.rotation.x = deg_to_rad(90.0)
	var wr: MeshInstance3D = _kit.add_visual_cyl(root, "RodaBaksoR", 0.38, 0.10, Vector3(-0.42, 0.38, 0.48), &"cable_black", 10)
	wr.rotation.x = deg_to_rad(90.0)
	_kit.add_visual_box(root, "KakiPenyangga", Vector3(0.08, 0.40, 0.72), Vector3(0.75, 0.20, 0.0), &"wood_dark")
	_kit.add_visual_box(root, "GagangBakso", Vector3(0.55, 0.06, 0.06), Vector3(1.15, 1.02, -0.32), &"wood_dark")
	_kit.add_visual_box(root, "GagangBakso2", Vector3(0.55, 0.06, 0.06), Vector3(1.15, 1.02, 0.32), &"wood_dark")

	# 2 Bangku plastik di samping gerobak
	_kit.add_solid_box(root, "KursiBakso1", Vector3(0.36, 0.44, 0.36), Vector3(-0.45, 0.22, 1.05), &"laundry_red")
	_kit.add_solid_box(root, "KursiBakso2", Vector3(0.36, 0.44, 0.36), Vector3(0.35, 0.22, 1.08), &"tarp_blue")
	return root


func build_galon_cluster(parent: Node3D, node_name: String, pos: Vector3, yaw: float, count: int = 2) -> Node3D:
	## Kumpulan 1-3 galon air biru khas Indonesia.
	var root: Node3D = _make_root(parent, node_name, pos, yaw)
	var offsets: Array[Vector3] = [
		Vector3(0.0, 0.0, 0.0),
		Vector3(0.34, 0.0, 0.08),
		Vector3(0.16, 0.0, -0.30),
	]
	for i: int in range(mini(count, offsets.size())):
		var gpos: Vector3 = offsets[i]
		_kit.add_solid_cyl(root, "Galon_%d" % i, 0.145, 0.36, gpos + Vector3(0.0, 0.18, 0.0), &"galon_blue", 8)
		_kit.add_visual_cyl(root, "LeherGalon_%d" % i, 0.055, 0.10, gpos + Vector3(0.0, 0.41, 0.0), &"galon_blue", 6)
		_kit.add_visual_cyl(root, "TutupGalon_%d" % i, 0.06, 0.035, gpos + Vector3(0.0, 0.47, 0.0), &"laundry_white", 6)
	return root


func build_sapu_lidi(parent: Node3D, node_name: String, pos: Vector3, yaw: float) -> Node3D:
	## Sapu lidi bersandar miring di tembok.
	var root: Node3D = _make_root(parent, node_name, pos, yaw)
	var lean: Node3D = Node3D.new()
	lean.name = "Lean"
	lean.rotation.x = deg_to_rad(-18.0)
	root.add_child(lean)

	var bristle: MeshInstance3D = _kit.add_visual_cyl(lean, "LidiBawah", 0.09, 0.48, Vector3(0.0, 0.24, 0.0), &"broom_straw", 6)
	bristle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tie: MeshInstance3D = _kit.add_visual_cyl(lean, "IkatanSapu", 0.06, 0.08, Vector3(0.0, 0.48, 0.0), &"laundry_red", 6)
	tie.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var handle: MeshInstance3D = _kit.add_visual_cyl(lean, "GagangSapu", 0.032, 0.72, Vector3(0.0, 0.84, 0.0), &"broom_straw", 6)
	handle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root


func _make_root(parent: Node3D, node_name: String, pos: Vector3, yaw: float) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = node_name
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	return root
