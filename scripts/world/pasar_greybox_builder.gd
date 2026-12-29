class_name PasarGreyboxBuilder
extends Node3D

## Membangun greybox map Pasar dengan palet kusam (anti silau), genangan organik gelap, dan 1 jalan tembus ke gang kampung.

@export_group("Ukuran Area")
@export var market_width: float = 34.0
@export var market_depth: float = 28.0
@export var wall_height: float = 4.6
@export var kampung_gate_z_center: float = 0.9
@export var kampung_gate_width: float = 2.25

@export_group("Palet Warna Kusam Pasar")
@export var palette: KampungPalette
@export var ground_color: Color = Color(0.42, 0.41, 0.38, 1.0)
@export var alley_ground_color: Color = Color(0.30, 0.31, 0.30, 1.0)
@export var wall_color: Color = Color(0.52, 0.51, 0.47, 1.0)
@export var wall_moss_color: Color = Color(0.19, 0.27, 0.16, 1.0)
@export var wood_color: Color = Color(0.38, 0.26, 0.17, 1.0)
@export var tarp_blue_color: Color = Color(0.14, 0.34, 0.56, 1.0)
@export var tarp_terracotta_color: Color = Color(0.58, 0.28, 0.18, 1.0)
@export var tarp_green_color: Color = Color(0.17, 0.37, 0.28, 1.0)
@export var sack_color: Color = Color(0.52, 0.47, 0.38, 1.0)
@export var fish_tray_color: Color = Color(0.54, 0.60, 0.64, 1.0)
@export var cardboard_color: Color = Color(0.48, 0.39, 0.28, 1.0)
@export var trash_color: Color = Color(0.19, 0.31, 0.23, 1.0)

var _mat_cache: Dictionary = {}
var _box_cache: Dictionary = {}
var _cyl_cache: Dictionary = {}
var _kit: KampungModularKit = null


func _ready() -> void:
	_kit = KampungModularKit.new(palette)
	_build_ground_and_walls()
	_build_fish_stall_ibu()
	_build_market_stalls()
	_build_gerobak(Vector3(-4.5, 0.0, 2.5), deg_to_rad(18.0), "GerobakSayur", "tarp_green", tarp_green_color)
	_build_gerobak(Vector3(3.8, 0.0, 5.2), deg_to_rad(-24.0), "GerobakGorengan", "tarp_terra", tarp_terracotta_color)
	_build_sack_clusters()
	_build_gang_becek()
	_build_jump_crates()
	StaticMeshBatcher.batch_subtree(self)


func _build_ground_and_walls() -> void:
	_add_solid_box(self, "LantaiPasar", Vector3(market_width, 0.4, market_depth), Vector3(0.0, -0.2, 0.0), _mat("ground", ground_color, 0.94))

	var half_w: float = market_width * 0.5
	var half_d: float = market_depth * 0.5
	var wall_mat: StandardMaterial3D = _mat("wall", wall_color, 0.93)
	var moss_mat: StandardMaterial3D = _mat("moss", wall_moss_color, 0.97)
	var wall_y: float = wall_height * 0.5

	_add_solid_box(self, "TembokUtara", Vector3(market_width + 0.6, wall_height, 0.6), Vector3(0.0, wall_y, -half_d), wall_mat)
	_add_visual_box(self, "LumutUtara", Vector3(market_width, 0.45, 0.66), Vector3(0.0, 0.225, -half_d), moss_mat)
	_add_solid_box(self, "TembokSelatan", Vector3(market_width + 0.6, wall_height, 0.6), Vector3(0.0, wall_y, half_d), wall_mat)
	_add_visual_box(self, "LumutSelatan", Vector3(market_width, 0.45, 0.66), Vector3(0.0, 0.225, half_d), moss_mat)
	_add_solid_box(self, "TembokBarat", Vector3(0.6, wall_height, market_depth + 0.6), Vector3(-half_w, wall_y, 0.0), wall_mat)
	_add_visual_box(self, "LumutBarat", Vector3(0.66, 0.45, market_depth), Vector3(-half_w, 0.225, 0.0), moss_mat)

	# Tembok Timur terbagi 2 untuk membuka tepat 1 jalan tembus ke gang kampung
	var gate_min_z: float = kampung_gate_z_center - kampung_gate_width * 0.5
	var gate_max_z: float = kampung_gate_z_center + kampung_gate_width * 0.5
	var north_len: float = gate_min_z - (-half_d)
	var south_len: float = half_d - gate_max_z

	if north_len > 0.2:
		var north_z: float = -half_d + north_len * 0.5
		_add_solid_box(self, "TembokTimurUtara", Vector3(0.6, wall_height, north_len), Vector3(half_w, wall_y, north_z), wall_mat)
		_add_visual_box(self, "LumutTimurUtara", Vector3(0.66, 0.45, north_len), Vector3(half_w, 0.225, north_z), moss_mat)
	if south_len > 0.2:
		var south_z: float = gate_max_z + south_len * 0.5
		_add_solid_box(self, "TembokTimurSelatan", Vector3(0.6, wall_height, south_len), Vector3(half_w, wall_y, south_z), wall_mat)
		_add_visual_box(self, "LumutTimurSelatan", Vector3(0.66, 0.45, south_len), Vector3(half_w, 0.225, south_z), moss_mat)


func _build_fish_stall_ibu() -> void:
	var stall: Node3D = Node3D.new()
	stall.name = "LapakIkanIbu"
	stall.position = Vector3(-1.0, 0.0, -9.2)
	add_child(stall)

	var wood: StandardMaterial3D = _mat("wood", wood_color, 0.88)
	var tarp_blue: StandardMaterial3D = _mat("tarp_blue", tarp_blue_color, 0.74)
	var tray_mat: StandardMaterial3D = _mat("tray", fish_tray_color, 0.45)
	var fish_mat: StandardMaterial3D = _mat("fish", Color(0.42, 0.52, 0.60, 1.0), 0.38)

	_add_solid_box(stall, "MejaLapak", Vector3(5.4, 0.92, 1.8), Vector3(0.0, 0.46, 0.0), wood)
	_add_solid_box(stall, "TiangBL", Vector3(0.16, 2.7, 0.16), Vector3(-2.55, 1.35, -0.8), wood)
	_add_solid_box(stall, "TiangBR", Vector3(0.16, 2.7, 0.16), Vector3(2.55, 1.35, -0.8), wood)
	_add_solid_box(stall, "TiangFL", Vector3(0.16, 2.4, 0.16), Vector3(-2.55, 1.2, 0.8), wood)
	_add_solid_box(stall, "TiangFR", Vector3(0.16, 2.4, 0.16), Vector3(2.55, 1.2, 0.8), wood)
	var roof: StaticBody3D = _add_solid_box(stall, "AtapTerpal", Vector3(6.0, 0.1, 2.7), Vector3(0.0, 2.6, 0.0), tarp_blue)
	roof.rotation.x = deg_to_rad(10.0)

	_add_visual_box(stall, "NampanIkan1", Vector3(1.2, 0.12, 0.85), Vector3(-1.3, 0.98, 0.15), tray_mat)
	_add_visual_box(stall, "NampanIkan2", Vector3(1.2, 0.12, 0.85), Vector3(0.2, 0.98, 0.15), tray_mat)
	_add_visual_box(stall, "Ikan1", Vector3(0.32, 0.08, 0.14), Vector3(-1.4, 1.07, 0.12), fish_mat)
	_add_visual_box(stall, "Ikan2", Vector3(0.30, 0.08, 0.13), Vector3(-1.05, 1.07, 0.25), fish_mat)
	_add_visual_box(stall, "Ikan3", Vector3(0.34, 0.08, 0.14), Vector3(0.15, 1.07, 0.15), fish_mat)
	_add_solid_cylinder(stall, "EmberIkan", 0.34, 0.55, Vector3(3.2, 0.275, 0.2), tarp_blue)


func _build_market_stalls() -> void:
	var wood: StandardMaterial3D = _mat("wood", wood_color, 0.88)
	var tarp_terra: StandardMaterial3D = _mat("tarp_terra", tarp_terracotta_color, 0.76)
	var tarp_green: StandardMaterial3D = _mat("tarp_green", tarp_green_color, 0.76)
	var tarp_blue: StandardMaterial3D = _mat("tarp_blue", tarp_blue_color, 0.74)

	_build_simple_stall("LapakSayur", Vector3(-12.2, 0.0, -2.0), deg_to_rad(90.0), wood, tarp_green)
	_build_simple_stall("LapakSembako", Vector3(-12.2, 0.0, 5.5), deg_to_rad(90.0), wood, tarp_blue)
	_build_simple_stall("LapakRempah", Vector3(-9.5, 0.0, -9.8), 0.0, wood, tarp_terra)


func _build_simple_stall(stall_name: String, pos: Vector3, yaw: float, wood: StandardMaterial3D, tarp: StandardMaterial3D) -> void:
	var stall: Node3D = Node3D.new()
	stall.name = stall_name
	stall.position = pos
	stall.rotation.y = yaw
	add_child(stall)

	_add_solid_box(stall, "Meja", Vector3(4.4, 0.88, 1.5), Vector3(0.0, 0.44, 0.0), wood)
	_add_solid_box(stall, "TiangL", Vector3(0.14, 2.5, 0.14), Vector3(-2.05, 1.25, -0.65), wood)
	_add_solid_box(stall, "TiangR", Vector3(0.14, 2.5, 0.14), Vector3(2.05, 1.25, -0.65), wood)
	var roof: StaticBody3D = _add_solid_box(stall, "Atap", Vector3(4.8, 0.1, 2.3), Vector3(0.0, 2.5, 0.15), tarp)
	roof.rotation.x = deg_to_rad(9.0)


func _build_gerobak(pos: Vector3, yaw: float, cart_name: String, tarp_key: String, tarp_col: Color) -> void:
	var cart: Node3D = Node3D.new()
	cart.name = cart_name
	cart.position = pos
	cart.rotation.y = yaw
	add_child(cart)

	var wood: StandardMaterial3D = _mat("wood", wood_color, 0.88)
	var wheel_mat: StandardMaterial3D = _mat("wheel", Color(0.14, 0.14, 0.15, 1.0), 0.92)
	var tarp_mat: StandardMaterial3D = _mat(tarp_key, tarp_col, 0.76)

	_add_solid_box(cart, "BadanGerobak", Vector3(2.1, 0.95, 1.15), Vector3(0.0, 0.85, 0.0), wood)
	_add_solid_box(cart, "AtapGerobak", Vector3(2.3, 0.1, 1.3), Vector3(0.0, 2.1, 0.0), tarp_mat)
	_add_solid_box(cart, "Tiang1", Vector3(0.1, 1.2, 0.1), Vector3(-0.95, 1.5, -0.5), wood)
	_add_solid_box(cart, "Tiang2", Vector3(0.1, 1.2, 0.1), Vector3(0.95, 1.5, -0.5), wood)
	_add_solid_box(cart, "Tiang3", Vector3(0.1, 1.2, 0.1), Vector3(-0.95, 1.5, 0.5), wood)
	_add_solid_box(cart, "Tiang4", Vector3(0.1, 1.2, 0.1), Vector3(0.95, 1.5, 0.5), wood)

	var w_left: StaticBody3D = _add_solid_cylinder(cart, "RodaKiri", 0.42, 0.14, Vector3(-0.6, 0.42, -0.64), wheel_mat)
	w_left.rotation.x = deg_to_rad(90.0)
	var w_right: StaticBody3D = _add_solid_cylinder(cart, "RodaKanan", 0.42, 0.14, Vector3(-0.6, 0.42, 0.64), wheel_mat)
	w_right.rotation.x = deg_to_rad(90.0)
	_add_solid_box(cart, "Gagang", Vector3(0.8, 0.08, 0.08), Vector3(1.4, 0.95, -0.4), wood)
	_add_solid_box(cart, "Gagang2", Vector3(0.8, 0.08, 0.08), Vector3(1.4, 0.95, 0.4), wood)


func _build_sack_clusters() -> void:
	var sack_mat: StandardMaterial3D = _mat("sack", sack_color, 0.96)
	var cluster_positions: Array[Vector3] = [
		Vector3(-5.8, 0.0, -7.2),
		Vector3(3.4, 0.0, -6.4),
		Vector3(-7.8, 0.0, 7.6),
		Vector3(0.5, 0.0, 9.2),
	]
	for i: int in range(cluster_positions.size()):
		var base_pos: Vector3 = cluster_positions[i]
		var group: Node3D = Node3D.new()
		group.name = "TumpukanKarung_%d" % (i + 1)
		group.position = base_pos
		add_child(group)
		_add_solid_box(group, "Karung1", Vector3(0.85, 0.55, 0.65), Vector3(0.0, 0.275, 0.0), sack_mat)
		_add_solid_box(group, "Karung2", Vector3(0.8, 0.5, 0.65), Vector3(0.82, 0.25, 0.15), sack_mat)
		_add_solid_box(group, "KarungAtas", Vector3(0.75, 0.45, 0.6), Vector3(0.38, 0.72, 0.05), sack_mat)


func _build_gang_becek() -> void:
	var gang: Node3D = Node3D.new()
	gang.name = "GangBecek"
	add_child(gang)

	var wall_mat: StandardMaterial3D = _mat("wall", wall_color, 0.93)
	var moss_mat: StandardMaterial3D = _mat("moss", wall_moss_color, 0.97)
	var alley_mat: StandardMaterial3D = _mat("alley", alley_ground_color, 0.90)
	var trash_mat: StandardMaterial3D = _mat("trash", trash_color, 0.86)
	var box_mat: StandardMaterial3D = _mat("cardboard", cardboard_color, 0.92)

	_add_solid_box(gang, "SekatGangUtara", Vector3(0.7, 3.8, 10.2), Vector3(8.5, 1.9, -8.6), wall_mat)
	_add_visual_box(gang, "LumutSekatUtara", Vector3(0.76, 0.44, 10.2), Vector3(8.5, 0.22, -8.6), moss_mat)
	_add_solid_box(gang, "SekatGangSelatan", Vector3(0.7, 3.8, 7.8), Vector3(8.5, 1.9, 6.4), wall_mat)
	_add_visual_box(gang, "LumutSekatSelatan", Vector3(0.76, 0.44, 7.8), Vector3(8.5, 0.22, 6.4), moss_mat)

	_add_visual_box(gang, "LantaiGang", Vector3(7.8, 0.02, 27.2), Vector3(12.7, 0.01, 0.0), alley_mat)

	# Genangan air gelap, tipis, bentuk organik (tidak kotak dan tidak menyala)
	_kit.build_organic_puddle(gang, "Genangan1", Vector3(11.6, 0.0, -2.5), 1.15, 1.45, 0.35, 0)
	_kit.build_organic_puddle(gang, "Genangan2", Vector3(13.2, 0.0, 3.4), 0.92, 1.05, -0.5, 1)
	_kit.build_organic_puddle(gang, "Genangan3", Vector3(11.4, 0.0, 8.2), 1.05, 0.88, 0.8, 2)

	# Properti area transisi Pasar <-> Gang Kampung (pot, jemuran, pintu)
	_kit.build_potted_plant(gang, "PotPintuPasar1", Vector3(16.1, 0.0, -0.5), 0.95)
	_kit.build_potted_plant(gang, "PotPintuPasar2", Vector3(16.1, 0.0, 2.3), 0.85)
	_kit.build_laundry_line(gang, "JemuranGangPasar", Vector3(9.0, 2.7, 3.5), Vector3(16.5, 2.6, 4.2))

	_add_solid_cylinder(gang, "TongSampah1", 0.42, 0.95, Vector3(15.2, 0.475, -1.8), trash_mat)
	_add_solid_cylinder(gang, "TongSampah2", 0.36, 0.80, Vector3(15.3, 0.40, -0.7), trash_mat)

	var sleep_nook: Node3D = Node3D.new()
	sleep_nook.name = "SpotTidurKardus"
	sleep_nook.position = Vector3(14.5, 0.0, 11.4)
	gang.add_child(sleep_nook)
	_add_solid_box(sleep_nook, "AlasKardus", Vector3(1.5, 0.12, 1.2), Vector3(0.0, 0.06, 0.0), box_mat)
	_add_solid_box(sleep_nook, "DindingKardusBelakang", Vector3(1.5, 0.65, 0.1), Vector3(0.0, 0.35, 0.55), box_mat)
	_add_solid_box(sleep_nook, "DindingKardusKanan", Vector3(0.1, 0.65, 1.2), Vector3(0.7, 0.35, 0.0), box_mat)


func _build_jump_crates() -> void:
	var wood: StandardMaterial3D = _mat("wood", wood_color, 0.88)
	_add_solid_box(self, "PetiLompat1", Vector3(1.1, 0.55, 1.1), Vector3(6.8, 0.275, -3.6), wood)
	_add_solid_box(self, "PetiLompat2", Vector3(1.1, 1.1, 1.1), Vector3(6.8, 0.55, -4.8), wood)
	_add_solid_box(self, "PetiLompat3", Vector3(1.2, 0.6, 1.0), Vector3(-6.2, 0.3, -1.6), wood)


func _add_solid_box(parent: Node3D, node_name: String, box_size: Vector3, pos: Vector3, mat: StandardMaterial3D) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0

	var mesh_inst: MeshInstance3D = MeshInstance3D.new()
	mesh_inst.mesh = _get_box(box_size)
	mesh_inst.material_override = mat
	body.add_child(mesh_inst)

	var col: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = box_size
	col.shape = shape
	body.add_child(col)

	parent.add_child(body)
	return body


func _add_solid_cylinder(parent: Node3D, node_name: String, radius: float, height: float, pos: Vector3, mat: StandardMaterial3D) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0

	var mesh_inst: MeshInstance3D = MeshInstance3D.new()
	mesh_inst.mesh = _get_cyl(radius, height)
	mesh_inst.material_override = mat
	body.add_child(mesh_inst)

	var col: CollisionShape3D = CollisionShape3D.new()
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	col.shape = shape
	body.add_child(col)

	parent.add_child(body)
	return body


func _add_visual_box(parent: Node3D, node_name: String, box_size: Vector3, pos: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var mesh_inst: MeshInstance3D = MeshInstance3D.new()
	mesh_inst.name = node_name
	mesh_inst.mesh = _get_box(box_size)
	mesh_inst.material_override = mat
	mesh_inst.position = pos
	parent.add_child(mesh_inst)
	return mesh_inst


func _get_box(box_size: Vector3) -> BoxMesh:
	var key: String = "%d_%d_%d" % [roundi(box_size.x * 100.0), roundi(box_size.y * 100.0), roundi(box_size.z * 100.0)]
	if _box_cache.has(key):
		return _box_cache[key] as BoxMesh
	var box_mesh: BoxMesh = BoxMesh.new()
	box_mesh.size = box_size
	_box_cache[key] = box_mesh
	return box_mesh


func _get_cyl(radius: float, height: float) -> CylinderMesh:
	var key: String = "%d_%d" % [roundi(radius * 100.0), roundi(height * 100.0)]
	if _cyl_cache.has(key):
		return _cyl_cache[key] as CylinderMesh
	var cyl_mesh: CylinderMesh = CylinderMesh.new()
	cyl_mesh.top_radius = radius
	cyl_mesh.bottom_radius = radius
	cyl_mesh.height = height
	cyl_mesh.radial_segments = 10
	_cyl_cache[key] = cyl_mesh
	return cyl_mesh


func _mat(key: String, col: Color, roughness_val: float) -> StandardMaterial3D:
	if _mat_cache.has(key):
		return _mat_cache[key] as StandardMaterial3D
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = roughness_val
	_mat_cache[key] = mat
	return mat
