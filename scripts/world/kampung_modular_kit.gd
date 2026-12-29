class_name KampungModularKit
extends RefCounted

## Kit modular low-poly kampung Indonesia dengan pemakaian ulang mesh & material, tembok bertekstur warna, dan genangan organik gelap.

var _palette: KampungPalette
var _mat_cache: Dictionary = {}
var _box_cache: Dictionary = {}
var _cyl_cache: Dictionary = {}
var _prism_cache: Dictionary = {}
var _puddle_cache: Dictionary = {}
var _mesh_instances_created: int = 0


func _init(palette: KampungPalette) -> void:
	_palette = palette if palette != null else KampungPalette.new()


func get_stats() -> Dictionary:
	return {
		"unique_materials": _mat_cache.size(),
		"unique_meshes": _box_cache.size() + _cyl_cache.size() + _prism_cache.size() + _puddle_cache.size(),
		"mesh_instances": _mesh_instances_created,
	}


func get_mat(key: StringName) -> StandardMaterial3D:
	if _mat_cache.has(key):
		return _mat_cache[key] as StandardMaterial3D

	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.roughness = 0.90
	match key:
		&"brick_red":
			mat.albedo_color = _palette.brick_red
			mat.roughness = 0.95
		&"brick_dark":
			mat.albedo_color = _palette.brick_dark
			mat.roughness = 0.96
		&"brick_light":
			mat.albedo_color = _palette.brick_light
			mat.roughness = 0.94
		&"plaster_weathered":
			mat.albedo_color = _palette.plaster_weathered
			mat.roughness = 0.93
		&"plaster_warm_grey":
			mat.albedo_color = _palette.plaster_warm_grey
			mat.roughness = 0.94
		&"plaster_stain":
			mat.albedo_color = _palette.plaster_stain
			mat.roughness = 0.96
		&"plaster_sage":
			mat.albedo_color = _palette.plaster_sage
			mat.roughness = 0.92
		&"plaster_dusty_blue":
			mat.albedo_color = _palette.plaster_dusty_blue
			mat.roughness = 0.92
		&"plaster_cream_muted":
			mat.albedo_color = _palette.plaster_cream_muted
			mat.roughness = 0.92
		&"moss_dark":
			mat.albedo_color = _palette.moss_dark
			mat.roughness = 0.97
		&"concrete_trim":
			mat.albedo_color = _palette.concrete_trim
			mat.roughness = 0.92
		&"genteng_terracotta":
			mat.albedo_color = _palette.genteng_terracotta
			mat.roughness = 0.86
		&"genteng_weathered":
			mat.albedo_color = _palette.genteng_weathered
			mat.roughness = 0.90
		&"seng_grey":
			mat.albedo_color = _palette.seng_grey
			mat.metallic = 0.30
			mat.roughness = 0.62
		&"seng_rust":
			mat.albedo_color = _palette.seng_rust
			mat.metallic = 0.22
			mat.roughness = 0.78
		&"tarp_blue":
			mat.albedo_color = _palette.tarp_blue
			mat.roughness = 0.74
		&"tarp_dark_teal":
			mat.albedo_color = _palette.tarp_dark_teal
			mat.roughness = 0.76
		&"paving_grey":
			mat.albedo_color = _palette.paving_grey
			mat.roughness = 0.94
		&"paving_red_muted":
			mat.albedo_color = _palette.paving_red_muted
			mat.roughness = 0.94
		&"curb_concrete":
			mat.albedo_color = _palette.curb_concrete
			mat.roughness = 0.92
		&"drain_wall":
			mat.albedo_color = _palette.drain_wall
			mat.roughness = 0.95
		&"drain_water":
			mat.albedo_color = _palette.drain_water
			mat.roughness = 0.38
			mat.metallic = 0.0
			mat.metallic_specular = 0.18
		&"puddle_dark":
			mat.albedo_color = _palette.puddle_dark
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.roughness = 0.44
			mat.metallic = 0.0
			mat.metallic_specular = 0.16
		&"puddle_edge":
			mat.albedo_color = _palette.puddle_edge
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.roughness = 0.85
			mat.metallic = 0.0
			mat.metallic_specular = 0.05
		&"wood_dark":
			mat.albedo_color = _palette.wood_dark
			mat.roughness = 0.88
		&"wood_frame":
			mat.albedo_color = _palette.wood_frame
			mat.roughness = 0.86
		&"glass_nako":
			mat.albedo_color = _palette.glass_nako
			mat.roughness = 0.30
			mat.metallic = 0.12
		&"iron_dark":
			mat.albedo_color = _palette.iron_dark
			mat.metallic = 0.40
			mat.roughness = 0.58
		&"iron_blue":
			mat.albedo_color = _palette.iron_blue
			mat.metallic = 0.25
			mat.roughness = 0.62
		&"iron_green":
			mat.albedo_color = _palette.iron_green
			mat.metallic = 0.25
			mat.roughness = 0.62
		&"cable_black":
			mat.albedo_color = _palette.cable_black
			mat.roughness = 0.88
		&"pole_concrete":
			mat.albedo_color = _palette.pole_concrete
			mat.roughness = 0.90
		&"pot_terracotta":
			mat.albedo_color = _palette.pot_terracotta
			mat.roughness = 0.88
		&"foliage_dark":
			mat.albedo_color = _palette.foliage_dark
			mat.roughness = 0.85
		&"foliage_bright":
			mat.albedo_color = _palette.foliage_bright
			mat.roughness = 0.82
		&"laundry_red":
			mat.albedo_color = _palette.laundry_red
			mat.roughness = 0.92
		&"laundry_blue":
			mat.albedo_color = _palette.laundry_blue
			mat.roughness = 0.92
		&"laundry_white":
			mat.albedo_color = _palette.laundry_white
			mat.roughness = 0.92
		&"warung_mint":
			mat.albedo_color = _palette.warung_mint
			mat.roughness = 0.91
		&"musala_green":
			mat.albedo_color = _palette.musala_green
			mat.roughness = 0.88
		&"dome_silver":
			mat.albedo_color = _palette.dome_silver
			mat.metallic = 0.45
			mat.roughness = 0.42
		&"galon_blue":
			mat.albedo_color = _palette.galon_blue
			mat.roughness = 0.30
			mat.metallic = 0.08
		&"gas_green":
			mat.albedo_color = _palette.gas_green
			mat.roughness = 0.58
			mat.metallic = 0.15
		&"moto_red":
			mat.albedo_color = _palette.moto_red
			mat.roughness = 0.48
			mat.metallic = 0.20
		&"broom_straw":
			mat.albedo_color = _palette.broom_straw
			mat.roughness = 0.94
		_:
			mat.albedo_color = _palette.plaster_weathered

	_mat_cache[key] = mat
	return mat


func build_brick_wall(parent: Node3D, wall_name: String, pos: Vector3, yaw: float, length: float, height: float, thickness: float = 0.36) -> Node3D:
	## 1. Tembok bata ekspos bertekstur warna (sabuk bata gelap/terang, tambalan plester kusam, dasar berlumut, topi beton).
	var root: Node3D = _make_root(parent, wall_name, pos, yaw)
	add_solid_box(root, "BataUtama", Vector3(length, height, thickness), Vector3(0.0, height * 0.5, 0.0), &"brick_red")
	# Dasar lembap berlumut di kedua sisi (tanpa cast shadow berlebih)
	var moss: MeshInstance3D = add_visual_box(root, "LumutBawah", Vector3(length + 0.02, 0.42, thickness + 0.04), Vector3(0.0, 0.21, 0.0), &"moss_dark")
	moss.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Variasi warna bata horizontal & tambalan batu bata acak (tekstur warna low-poly)
	var course_count: int = maxi(1, int(floor(height / 0.65)))
	for i: int in range(course_count):
		var cy: float = 0.56 + float(i) * 0.62
		if cy < height - 0.25:
			var course_mat: StringName = &"brick_dark" if (i % 2 == 0) else &"brick_light"
			var cb: MeshInstance3D = add_visual_box(root, "SabukBata_%d" % i, Vector3(length + 0.01, 0.14, thickness + 0.022), Vector3(0.0, cy, 0.0), course_mat)
			cb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var patch_cols: int = maxi(2, int(floor(length / 1.4)))
	for p: int in range(patch_cols):
		var t: float = (float(p) + 0.5) / float(patch_cols)
		var px: float = -length * 0.5 + t * length
		var py: float = 0.85 + float(p % 3) * 0.62
		if py < height - 0.45:
			var p_mat: StringName = &"brick_dark" if (p % 2 == 0) else &"plaster_stain"
			var pb: MeshInstance3D = add_visual_box(root, "TambalBata_%d" % p, Vector3(0.62, 0.34, thickness + 0.032), Vector3(px, py, 0.0), p_mat)
			pb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	add_visual_box(root, "TopiBeton", Vector3(length + 0.06, 0.10, thickness + 0.08), Vector3(0.0, height + 0.02, 0.0), &"concrete_trim")
	return root


func build_mossy_plaster_wall(parent: Node3D, wall_name: String, pos: Vector3, yaw: float, length: float, height: float, thickness: float = 0.36, wall_mat_key: StringName = &"plaster_weathered") -> Node3D:
	## 2. Tembok plester kusam berlumut & bertekstur warna (pilaster beton, bercak kusam, plester terkelupas menampakkan bata).
	var root: Node3D = _make_root(parent, wall_name, pos, yaw)
	add_solid_box(root, "PlesterUtama", Vector3(length, height, thickness), Vector3(0.0, height * 0.5, 0.0), wall_mat_key)
	var moss_d: MeshInstance3D = add_visual_box(root, "LumutDasar", Vector3(length + 0.02, 0.46, thickness + 0.04), Vector3(0.0, 0.23, 0.0), &"moss_dark")
	moss_d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Noda lembap & plester terkelupas memperlihatkan bata di bawahnya
	var seg_count: int = maxi(2, int(floor(length / 1.7)))
	for i: int in range(seg_count):
		var t: float = (float(i) + 0.5) / float(seg_count)
		var sx: float = -length * 0.5 + t * length
		var stain_h: float = minf(height * 0.52, 1.25)
		var st_m: MeshInstance3D = add_visual_box(root, "NodaLembap_%d" % i, Vector3(0.88, stain_h, thickness + 0.022), Vector3(sx, 0.55 + float(i % 2) * 0.35, 0.0), &"plaster_stain")
		st_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if i % 2 == 0 and height > 1.6:
			var kb_m: MeshInstance3D = add_visual_box(root, "KelupasBata_%d" % i, Vector3(0.58, 0.42, thickness + 0.03), Vector3(sx + 0.18, 1.05 + float(i % 3) * 0.28, 0.0), &"brick_red")
			kb_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	add_visual_box(root, "TopiPlester", Vector3(length + 0.05, 0.10, thickness + 0.08), Vector3(0.0, height + 0.02, 0.0), &"concrete_trim")

	# Pilaster kolom beton
	var pilaster_step: float = 1.85
	var count: int = maxi(2, int(floor(length / pilaster_step)) + 1)
	var start_x: float = -length * 0.5 + 0.25
	var usable_len: float = maxf(0.2, length - 0.5)
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count - 1))
		var px: float = start_x + t * usable_len
		add_visual_box(root, "Pilaster_%d" % i, Vector3(0.22, height + 0.04, thickness + 0.12), Vector3(px, height * 0.5, 0.0), &"concrete_trim")
	return root


func build_house(
	parent: Node3D,
	house_name: String,
	pos: Vector3,
	yaw: float,
	width: float,
	depth: float,
	floors: int = 1,
	wall_mat_key: StringName = &"plaster_weathered",
	upper_mat_key: StringName = &"brick_red",
	roof_type: StringName = &"genteng",
	has_front_door: bool = true,
	has_terpal: bool = false,
	terpal_mat_key: StringName = &"tarp_blue"
) -> Node3D:
	## 3 & 4. Rumah kampung 1-2 lantai bertekstur warna kusam, pintu/jendela nako, kanopi, atap genteng/seng, dan terpal.
	var root: Node3D = _make_root(parent, house_name, pos, yaw)
	var floor1_h: float = 3.0
	var floor2_h: float = 2.75
	var front_z: float = depth * 0.5

	add_solid_box(root, "Lantai1", Vector3(width, floor1_h, depth), Vector3(0.0, floor1_h * 0.5, 0.0), wall_mat_key)
	add_visual_box(root, "PlintLumut", Vector3(width + 0.04, 0.44, depth + 0.04), Vector3(0.0, 0.22, 0.0), &"moss_dark")
	# Bercak cuaca pada fasad supaya tembok tidak polos
	add_visual_box(root, "BercakFasad1", Vector3(width * 0.34, 0.85, 0.03), Vector3(-width * 0.25, 1.85, front_z + 0.01), &"plaster_stain")
	add_visual_box(root, "BercakFasad2", Vector3(width * 0.28, 0.65, 0.03), Vector3(width * 0.26, 0.95, front_z + 0.01), &"plaster_warm_grey")

	build_door_and_nako(root, Vector3(0.0, 0.0, front_z + 0.03), 0.0, has_front_door, width)

	var roof_base_y: float = floor1_h
	if floors >= 2:
		add_solid_box(root, "KanopiLantai2", Vector3(width + 0.35, 0.16, 0.85), Vector3(0.0, floor1_h + 0.02, front_z + 0.38), &"concrete_trim")
		add_solid_box(root, "Lantai2", Vector3(width - 0.15, floor2_h, depth - 0.15), Vector3(0.0, floor1_h + floor2_h * 0.5, 0.0), upper_mat_key)
		add_visual_box(root, "SabukLantai2", Vector3(width - 0.10, 0.22, depth - 0.10), Vector3(0.0, floor1_h + 1.35, 0.0), &"brick_dark")
		build_door_and_nako(root, Vector3(-width * 0.18, floor1_h + 0.05, front_z - 0.04), 0.0, false, width * 0.6)
		build_door_and_nako(root, Vector3(width * 0.22, floor1_h + 0.05, front_z - 0.04), 0.0, false, width * 0.6)
		roof_base_y = floor1_h + floor2_h

	if roof_type == &"seng":
		_build_seng_roof(root, width + 0.5, depth + 0.55, roof_base_y)
	else:
		_build_genteng_roof(root, width + 0.55, depth + 0.55, roof_base_y)

	if has_terpal:
		build_terpal_awning(root, "TerpalTeras", Vector3(0.0, 0.0, front_z + 0.55), 0.0, width * 0.86, 1.15, 2.25, terpal_mat_key)

	return root


func build_terpal_awning(parent: Node3D, awning_name: String, pos: Vector3, yaw: float, width: float, depth: float, height: float, mat_key: StringName = &"tarp_blue") -> Node3D:
	## 5. Terpal miring + tiang penyangga (dengan collider agar kamera mendeteksi & men-transparankan tiang penghalang).
	var root: Node3D = _make_root(parent, awning_name, pos, yaw)
	var roof_body: StaticBody3D = add_solid_box(root, "LembarTerpal", Vector3(width, 0.08, depth), Vector3(0.0, height, 0.0), mat_key)
	roof_body.rotation.x = deg_to_rad(8.0)
	add_visual_box(root, "LipatanDepan", Vector3(width, 0.16, 0.04), Vector3(0.0, height - 0.14, depth * 0.48), mat_key)
	var pole_x: float = width * 0.46
	var pole_z: float = depth * 0.44
	add_solid_cyl(root, "TiangTerpalKiri", 0.045, height - 0.1, Vector3(-pole_x, (height - 0.1) * 0.5, pole_z), &"wood_dark", 6)
	add_solid_cyl(root, "TiangTerpalKanan", 0.045, height - 0.1, Vector3(pole_x, (height - 0.1) * 0.5, pole_z), &"wood_dark", 6)
	return root


func build_door_and_nako(parent: Node3D, pos: Vector3, yaw: float, include_door: bool, facade_width: float = 4.5) -> Node3D:
	## 6. Pintu kayu + jendela nako (kisi kaca horizontal) + lubang angin roster.
	var root: Node3D = _make_root(parent, "PintuJendelaNako", pos, yaw)

	if include_door:
		var door_x: float = -minf(1.05, facade_width * 0.24)
		add_visual_box(root, "KusenPintu", Vector3(0.96, 2.08, 0.10), Vector3(door_x, 1.04, 0.0), &"wood_frame")
		add_visual_box(root, "DaunPintu", Vector3(0.82, 1.98, 0.07), Vector3(door_x, 1.00, 0.03), &"wood_dark")
		add_visual_box(root, "RosterPintu", Vector3(0.84, 0.20, 0.09), Vector3(door_x, 2.26, 0.0), &"concrete_trim")
		add_visual_box(root, "LubangRoster1", Vector3(0.18, 0.10, 0.11), Vector3(door_x - 0.22, 2.26, 0.01), &"iron_dark")
		add_visual_box(root, "LubangRoster2", Vector3(0.18, 0.10, 0.11), Vector3(door_x + 0.22, 2.26, 0.01), &"iron_dark")

	var win_x: float = minf(0.85, facade_width * 0.20) if include_door else 0.0
	var win_y: float = 1.48
	add_visual_box(root, "KusenNako", Vector3(1.12, 1.16, 0.10), Vector3(win_x, win_y, 0.0), &"wood_frame")
	add_visual_box(root, "RonggaNako", Vector3(0.96, 1.00, 0.06), Vector3(win_x, win_y, 0.02), &"iron_dark")
	for i: int in range(5):
		var slat_y: float = (win_y - 0.36) + float(i) * 0.18
		var slat: MeshInstance3D = add_visual_box(root, "KisiNako_%d" % i, Vector3(0.92, 0.11, 0.03), Vector3(win_x, slat_y, 0.06), &"glass_nako")
		slat.rotation.x = deg_to_rad(-24.0)
	add_visual_box(root, "RosterJendela", Vector3(1.00, 0.18, 0.08), Vector3(win_x, win_y + 0.76, 0.0), &"concrete_trim")
	return root


func build_open_drain(parent: Node3D, drain_name: String, pos: Vector3, yaw: float, length: float, width: float = 0.48, depth: float = 0.38, has_grate: bool = true, has_bridge: bool = true) -> Node3D:
	## 7. Got terbuka pinggir gang: bibir beton, dinding parit, air gelap tidak menyala, jeruji besi, jembatan pelat.
	var root: Node3D = _make_root(parent, drain_name, pos, yaw)
	var half_w: float = width * 0.5
	var curb_w: float = 0.12

	add_solid_box(root, "BibirGotKiri", Vector3(length, 0.10, curb_w), Vector3(0.0, 0.03, -(half_w + curb_w * 0.5)), &"curb_concrete")
	add_solid_box(root, "BibirGotKanan", Vector3(length, 0.10, curb_w), Vector3(0.0, 0.03, (half_w + curb_w * 0.5)), &"curb_concrete")
	add_visual_box(root, "DindingGotKiri", Vector3(length, depth, 0.06), Vector3(0.0, -depth * 0.5, -half_w), &"drain_wall")
	add_visual_box(root, "DindingGotKanan", Vector3(length, depth, 0.06), Vector3(0.0, -depth * 0.5, half_w), &"drain_wall")
	add_solid_box(root, "DasarGot", Vector3(length, 0.10, width), Vector3(0.0, -depth, 0.0), &"drain_wall")
	add_visual_box(root, "AirGot", Vector3(length, 0.03, width - 0.04), Vector3(0.0, -depth + 0.14, 0.0), &"drain_water")

	if has_grate:
		var grate_x: float = -length * 0.28
		add_solid_box(root, "FrameJeruji", Vector3(1.2, 0.04, width + 0.08), Vector3(grate_x, 0.03, 0.0), &"iron_dark")
		for i: int in range(6):
			var bx: float = grate_x - 0.48 + float(i) * 0.19
			add_visual_box(root, "BatangJeruji_%d" % i, Vector3(0.05, 0.05, width + 0.06), Vector3(bx, 0.04, 0.0), &"iron_dark")

	if has_bridge:
		add_solid_box(root, "JembatanGot", Vector3(1.4, 0.09, width + 0.30), Vector3(length * 0.22, 0.045, 0.0), &"curb_concrete")

	return root


func build_paving_strip(parent: Node3D, strip_name: String, pos: Vector3, yaw: float, length: float, width: float = 2.0) -> Node3D:
	## 8. Jalan paving block dengan pola batu selang-seling abu-abu & merah kusam serta kanstin tepi.
	var root: Node3D = _make_root(parent, strip_name, pos, yaw)
	var base_body: StaticBody3D = add_solid_box(root, "AlasPaving", Vector3(length, 0.20, width), Vector3(0.0, -0.10, 0.0), &"paving_grey")
	(base_body.get_child(0) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var k1: MeshInstance3D = add_visual_box(root, "KanstinKiri", Vector3(length, 0.05, 0.12), Vector3(0.0, 0.015, -width * 0.5 + 0.06), &"curb_concrete")
	var k2: MeshInstance3D = add_visual_box(root, "KanstinKanan", Vector3(length, 0.05, 0.12), Vector3(0.0, 0.015, width * 0.5 - 0.06), &"curb_concrete")
	k1.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	k2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var seg_len: float = 1.6
	var count: int = maxi(1, int(floor(length / seg_len)))
	var start_x: float = -length * 0.5 + seg_len * 0.5
	for i: int in range(count):
		var sx: float = start_x + float(i) * seg_len
		var mat_key: StringName = &"paving_red_muted" if (i % 2 == 0) else &"paving_grey"
		var tile: MeshInstance3D = add_visual_box(root, "BatuPaving_%d" % i, Vector3(seg_len - 0.10, 0.025, width - 0.34), Vector3(sx, 0.008, 0.0), mat_key)
		tile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root


func build_organic_puddle(parent: Node3D, puddle_name: String, pos: Vector3, radius_x: float, radius_z: float, yaw: float = 0.0, variant: int = 0) -> Node3D:
	## Genangan air gelap, tipis (tanpa blok tebal), bentuk poligon organik tidak kotak, tidak menyala.
	var root: Node3D = _make_root(parent, puddle_name, pos, yaw)

	var edge_mi: MeshInstance3D = MeshInstance3D.new()
	edge_mi.name = "TepiLembap"
	edge_mi.mesh = _get_organic_puddle_mesh(variant)
	edge_mi.material_override = get_mat(&"puddle_edge")
	edge_mi.scale = Vector3(radius_x * 1.18, 1.0, radius_z * 1.18)
	edge_mi.position = Vector3(0.0, 0.022, 0.0)
	edge_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(edge_mi)
	_mesh_instances_created += 1

	var core_mi: MeshInstance3D = MeshInstance3D.new()
	core_mi.name = "AirGenangan"
	core_mi.mesh = _get_organic_puddle_mesh(variant)
	core_mi.material_override = get_mat(&"puddle_dark")
	core_mi.scale = Vector3(radius_x, 1.0, radius_z)
	core_mi.position = Vector3(0.0, 0.026, 0.0)
	core_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(core_mi)
	_mesh_instances_created += 1

	return root


func build_potted_plant(parent: Node3D, pot_name: String, pos: Vector3, scale_factor: float = 1.0) -> Node3D:
	## 9. Pot tanaman pinggir gang khas kampung.
	var root: Node3D = _make_root(parent, pot_name, pos, 0.0)
	root.scale = Vector3.ONE * scale_factor
	add_solid_cyl(root, "Pot", 0.20, 0.34, Vector3(0.0, 0.17, 0.0), &"pot_terracotta", 8)
	add_visual_box(root, "DaunBawah", Vector3(0.46, 0.32, 0.46), Vector3(0.0, 0.48, 0.0), &"foliage_dark")
	var mid: MeshInstance3D = add_visual_box(root, "DaunTengah", Vector3(0.36, 0.34, 0.36), Vector3(0.03, 0.72, -0.02), &"foliage_bright")
	mid.rotation.y = deg_to_rad(35.0)
	var top_leaf: MeshInstance3D = add_visual_box(root, "DaunAtas", Vector3(0.24, 0.24, 0.24), Vector3(-0.02, 0.94, 0.02), &"foliage_dark")
	top_leaf.rotation.y = deg_to_rad(18.0)
	return root


func build_laundry_line(parent: Node3D, line_name: String, start_pos: Vector3, end_pos: Vector3) -> Node3D:
	## 10. Jemuran melintang di atas gang dengan baju/handuk low-poly yang bergoyang tertiup angin.
	var root: SwayingLaundry = SwayingLaundry.new()
	root.name = line_name
	root.set_meta("dynamic_visual", true)
	parent.add_child(root)

	build_power_cable(root, "TaliJemuran", start_pos, end_pos, 0.14)
	var cloth_mats: Array[StringName] = [&"laundry_red", &"laundry_white", &"laundry_blue", &"laundry_white"]
	var span: Vector3 = end_pos - start_pos
	var yaw: float = atan2(span.x, span.z)
	for i: int in range(cloth_mats.size()):
		var t: float = 0.22 + float(i) * 0.19
		var top_pos: Vector3 = start_pos.lerp(end_pos, t)
		top_pos.y -= sin(t * PI) * 0.14
		var pivot: Node3D = Node3D.new()
		pivot.name = "ClothPivot_%d" % i
		pivot.position = top_pos
		pivot.rotation.y = yaw
		root.add_child(pivot)

		var cloth_h: float = 0.42 if (i % 2 == 0) else 0.52
		var cloth: MeshInstance3D = add_visual_box(pivot, "Baju_%d" % i, Vector3(0.04, cloth_h, 0.34), Vector3(0.0, -cloth_h * 0.5, 0.0), cloth_mats[i])
		cloth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root


func build_utility_pole(parent: Node3D, pole_name: String, pos: Vector3, height: float = 6.2) -> Node3D:
	## 11a. Tiang listrik pinggir gang (ditandai occluder agar bisa transparan individual saat menghalangi kucing).
	var root: Node3D = _make_root(parent, pole_name, pos, 0.0)
	root.set_meta("camera_occluder_group", true)
	add_solid_cyl(root, "BatangTiang", 0.11, height, Vector3(0.0, height * 0.5, 0.0), &"pole_concrete", 8)
	add_visual_box(root, "AlasBeton", Vector3(0.36, 0.28, 0.36), Vector3(0.0, 0.14, 0.0), &"concrete_trim")
	add_visual_box(root, "PalangAtas", Vector3(1.15, 0.08, 0.08), Vector3(0.0, height - 0.45, 0.0), &"iron_dark")
	add_visual_box(root, "PalangBawah", Vector3(0.85, 0.07, 0.07), Vector3(0.0, height - 1.05, 0.0), &"iron_dark")
	add_visual_box(root, "LampuGang", Vector3(0.28, 0.12, 0.42), Vector3(0.0, height - 1.55, 0.35), &"iron_dark")
	return root


func build_power_cable(parent: Node3D, cable_name: String, start_pos: Vector3, end_pos: Vector3, sag: float = 0.35) -> Node3D:
	## 11b. Kabel listrik hitam melengkung (4 segmen low-poly reusable).
	var root: Node3D = Node3D.new()
	root.name = cable_name
	parent.add_child(root)

	var segments: int = 4
	for i: int in range(segments):
		var t0: float = float(i) / float(segments)
		var t1: float = float(i + 1) / float(segments)
		var p0: Vector3 = start_pos.lerp(end_pos, t0)
		var p1: Vector3 = start_pos.lerp(end_pos, t1)
		p0.y -= sin(t0 * PI) * sag
		p1.y -= sin(t1 * PI) * sag

		var mid: Vector3 = (p0 + p1) * 0.5
		var seg_vec: Vector3 = p1 - p0
		var seg_len: float = seg_vec.length()
		if seg_len < 0.02:
			continue
		var seg: MeshInstance3D = add_visual_box(root, "Seg_%d" % i, Vector3(0.028, 0.028, seg_len), mid, &"cable_black")
		var dir: Vector3 = seg_vec / seg_len
		var up_vec: Vector3 = Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.98 else Vector3.RIGHT
		seg.basis = Basis.looking_at(dir, up_vec)
	return root


func build_iron_fence(parent: Node3D, fence_name: String, pos: Vector3, yaw: float, length: float, height: float = 1.45, iron_mat_key: StringName = &"iron_blue") -> Node3D:
	## 12. Pagar besi khas kampung dengan collider solid (ditandai occluder agar tetap bisa transparan per pagar).
	var root: Node3D = _make_root(parent, fence_name, pos, yaw)
	root.set_meta("camera_occluder_group", true)
	var base_h: float = minf(0.45, height * 0.35)
	var rail_h: float = height - base_h

	var col_body: StaticBody3D = StaticBody3D.new()
	col_body.name = "ColliderPagar"
	col_body.collision_layer = 1
	col_body.collision_mask = 0
	var col_shape: CollisionShape3D = CollisionShape3D.new()
	var box_shape: BoxShape3D = BoxShape3D.new()
	box_shape.size = Vector3(length, height, 0.16)
	col_shape.shape = box_shape
	col_shape.position = Vector3(0.0, height * 0.5, 0.0)
	col_body.add_child(col_shape)
	root.add_child(col_body)

	add_visual_box(root, "PondasiPagar", Vector3(length, base_h, 0.16), Vector3(0.0, base_h * 0.5, 0.0), &"concrete_trim")
	add_visual_box(root, "PalangAtas", Vector3(length, 0.06, 0.06), Vector3(0.0, height - 0.04, 0.0), iron_mat_key)
	add_visual_box(root, "PalangTengah", Vector3(length, 0.05, 0.05), Vector3(0.0, base_h + rail_h * 0.45, 0.0), iron_mat_key)

	var bar_step: float = 0.24
	var count: int = maxi(2, int(floor(length / bar_step)) + 1)
	var start_x: float = -length * 0.5 + 0.08
	var usable_len: float = maxf(0.1, length - 0.16)
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count - 1))
		var bx: float = start_x + t * usable_len
		add_visual_box(root, "Jeruji_%d" % i, Vector3(0.035, rail_h, 0.035), Vector3(bx, base_h + rail_h * 0.5, 0.0), iron_mat_key)
	return root


func add_solid_box(parent: Node3D, node_name: String, box_size: Vector3, pos: Vector3, mat_key: StringName) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = _get_box_mesh(box_size)
	mi.material_override = get_mat(mat_key)
	body.add_child(mi)
	_mesh_instances_created += 1

	var col: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = box_size
	col.shape = shape
	body.add_child(col)

	parent.add_child(body)
	return body


func add_solid_cyl(parent: Node3D, node_name: String, radius: float, height: float, pos: Vector3, mat_key: StringName, segs: int = 8) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = _get_cyl_mesh(radius, height, segs)
	mi.material_override = get_mat(mat_key)
	body.add_child(mi)
	_mesh_instances_created += 1

	var col: CollisionShape3D = CollisionShape3D.new()
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	col.shape = shape
	body.add_child(col)

	parent.add_child(body)
	return body


func add_visual_box(parent: Node3D, node_name: String, box_size: Vector3, pos: Vector3, mat_key: StringName) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = _get_box_mesh(box_size)
	mi.material_override = get_mat(mat_key)
	mi.position = pos
	parent.add_child(mi)
	_mesh_instances_created += 1
	return mi


func add_visual_cyl(parent: Node3D, node_name: String, radius: float, height: float, pos: Vector3, mat_key: StringName, segs: int = 8) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = _get_cyl_mesh(radius, height, segs)
	mi.material_override = get_mat(mat_key)
	mi.position = pos
	parent.add_child(mi)
	_mesh_instances_created += 1
	return mi


func _build_seng_roof(parent: Node3D, width: float, depth: float, base_y: float) -> void:
	var roof_body: StaticBody3D = add_solid_box(parent, "AtapSeng", Vector3(width, 0.14, depth), Vector3(0.0, base_y + 0.16, 0.0), &"seng_grey")
	roof_body.rotation.x = deg_to_rad(6.0)
	var rib_count: int = maxi(3, int(floor(width / 0.85)))
	for i: int in range(rib_count):
		var t: float = float(i) / float(maxi(1, rib_count - 1))
		var rx: float = -width * 0.45 + t * (width * 0.90)
		var mat_key: StringName = &"seng_rust" if (i % 3 == 0) else &"seng_grey"
		add_visual_box(roof_body, "RusukSeng_%d" % i, Vector3(0.10, 0.06, depth + 0.02), Vector3(rx, 0.09, 0.0), mat_key)


func _build_genteng_roof(parent: Node3D, width: float, depth: float, base_y: float) -> void:
	var roof_h: float = 0.95
	add_solid_box(parent, "AlasAtapGenteng", Vector3(width, 0.16, depth), Vector3(0.0, base_y + 0.08, 0.0), &"genteng_weathered")
	var slope_depth: float = depth * 0.56
	var front_slope: StaticBody3D = add_solid_box(parent, "GentengDepan", Vector3(width, 0.12, slope_depth), Vector3(0.0, base_y + roof_h * 0.42, depth * 0.24), &"genteng_terracotta")
	front_slope.rotation.x = deg_to_rad(22.0)
	var back_slope: StaticBody3D = add_solid_box(parent, "GentengBelakang", Vector3(width, 0.12, slope_depth), Vector3(0.0, base_y + roof_h * 0.42, -depth * 0.24), &"genteng_weathered")
	back_slope.rotation.x = deg_to_rad(-22.0)
	add_visual_box(parent, "BubunganGenteng", Vector3(width + 0.06, 0.16, 0.24), Vector3(0.0, base_y + roof_h * 0.78, 0.0), &"genteng_weathered")

	var gable_mesh: PrismMesh = _get_prism_mesh(Vector3(depth * 0.92, roof_h * 0.72, width - 0.35))
	var gable: MeshInstance3D = MeshInstance3D.new()
	gable.name = "GevelAtap"
	gable.mesh = gable_mesh
	gable.material_override = get_mat(&"plaster_warm_grey")
	gable.position = Vector3(0.0, base_y + roof_h * 0.36, 0.0)
	gable.rotation.y = deg_to_rad(90.0)
	parent.add_child(gable)
	_mesh_instances_created += 1


func _get_organic_puddle_mesh(variant: int) -> ArrayMesh:
	var key: int = variant % 3
	if _puddle_cache.has(key):
		return _puddle_cache[key] as ArrayMesh

	# 11 titik kontur organik tidak simetris (bukan kotak)
	var radii: Array[float]
	match key:
		0:
			radii = [1.00, 0.78, 0.92, 0.68, 0.85, 1.05, 0.82, 0.62, 0.90, 0.74, 0.88]
		1:
			radii = [0.85, 1.04, 0.72, 0.95, 0.80, 0.66, 0.98, 0.88, 0.70, 0.96, 0.78]
		_:
			radii = [0.92, 0.68, 0.86, 1.02, 0.74, 0.90, 0.64, 0.84, 1.00, 0.79, 0.70]

	var n: int = radii.size()
	var verts: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var indices: PackedInt32Array = PackedInt32Array()

	verts.append(Vector3.ZERO)
	normals.append(Vector3.UP)
	for i: int in range(n):
		var angle: float = (TAU * float(i)) / float(n)
		var r: float = radii[i]
		verts.append(Vector3(cos(angle) * r, 0.0, sin(angle) * r))
		normals.append(Vector3.UP)

	for i: int in range(n):
		var next_i: int = (i + 1) % n
		indices.append(0)
		indices.append(i + 1)
		indices.append(next_i + 1)

	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices

	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_puddle_cache[key] = mesh
	return mesh


func _make_root(parent: Node3D, node_name: String, pos: Vector3, yaw: float) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = node_name
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	return root


func _get_box_mesh(box_size: Vector3) -> BoxMesh:
	var key: String = "%d_%d_%d" % [roundi(box_size.x * 100.0), roundi(box_size.y * 100.0), roundi(box_size.z * 100.0)]
	if _box_cache.has(key):
		return _box_cache[key] as BoxMesh
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = box_size
	_box_cache[key] = mesh
	return mesh


func _get_cyl_mesh(radius: float, height: float, segs: int) -> CylinderMesh:
	var key: String = "%d_%d_%d" % [roundi(radius * 100.0), roundi(height * 100.0), segs]
	if _cyl_cache.has(key):
		return _cyl_cache[key] as CylinderMesh
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = segs
	_cyl_cache[key] = mesh
	return mesh


func _get_prism_mesh(prism_size: Vector3) -> PrismMesh:
	var key: String = "%d_%d_%d" % [roundi(prism_size.x * 100.0), roundi(prism_size.y * 100.0), roundi(prism_size.z * 100.0)]
	if _prism_cache.has(key):
		return _prism_cache[key] as PrismMesh
	var mesh: PrismMesh = PrismMesh.new()
	mesh.size = prism_size
	_prism_cache[key] = mesh
	return mesh
