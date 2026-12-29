class_name KampungGangSliceBuilder
extends Node3D

## Membangun seluruh area kampung padat di sekitar Pasar: gang bercabang, warung kelontong, pos ronda,
## musala kecil, lapangan sempit, jalur parkour atap, kehidupan (motor, bakso, galon, sapu lidi, ayam, jemuran),
## tertutup rapat tanpa celah jatuh, lalu di-batch dengan StaticMeshBatcher (MultiMesh + merged ArrayMesh).

signal slice_built(stats: Dictionary)

@export var palette: KampungPalette
@export var alley_width: float = 2.05

var _kit: KampungModularKit = null
var _props: KampungPropsKit = null


func _ready() -> void:
	_kit = KampungModularKit.new(palette)
	_props = KampungPropsKit.new(_kit)

	_build_gang_utama_dan_awal()
	_build_gang_musala_dan_utara()
	_build_gang_warung_dan_lapangan()
	_build_gang_selatan_berkelok()
	_build_perimeter_penutup_penuh()
	_build_parkour_dan_kabel()
	_spawn_ayam_kampung()

	var batch_stats: Dictionary = StaticMeshBatcher.batch_subtree(self)
	var full_stats: Dictionary = _kit.get_stats()
	full_stats["batch"] = batch_stats
	slice_built.emit(full_stats)


func get_kit_stats() -> Dictionary:
	if _kit == null:
		return {}
	return _kit.get_stats()


func _build_gang_utama_dan_awal() -> void:
	## Area awal & Gang Utama M1.5 (1 jalan tembus ke Pasar di x=17.0, z=0.9)
	_kit.build_paving_strip(self, "PavingTembusPasar", Vector3(18.6, 0.0, 0.9), 0.0, 3.6, alley_width)
	_kit.build_terpal_awning(self, "TerpalPintuPasar", Vector3(18.3, 0.0, 0.9), 0.0, 2.3, 2.35, 2.65, &"tarp_blue")

	# Penutup rapat sisi selatan & utara pintu masuk Pasar->Gang
	_kit.build_mossy_plaster_wall(self, "TembokMasukSelatan", Vector3(17.85, 0.0, 2.32), 0.0, 2.1, 3.3, 0.42, &"plaster_warm_grey")
	_kit.build_door_and_nako(self, Vector3(17.95, 0.0, 2.10), PI, true, 2.0)

	_kit.build_brick_wall(self, "TembokBataAwalUtara", Vector3(20.25, 0.0, -0.32), 0.0, 6.7, 3.1, 0.38)
	_kit.build_door_and_nako(self, Vector3(19.9, 0.0, -0.10), 0.0, true, 4.0)

	# Area awal: pot, jemuran bergoyang, sapu lidi, galon
	_kit.build_potted_plant(self, "PotAwal1", Vector3(18.1, 0.0, 0.02), 0.95)
	_kit.build_potted_plant(self, "PotAwal2", Vector3(21.4, 0.0, 0.02), 0.85)
	_kit.build_potted_plant(self, "PotAwal3", Vector3(18.6, 0.0, 1.72), 0.88)
	_props.build_sapu_lidi(self, "SapuAwal", Vector3(20.85, 0.0, -0.05), 0.0)
	_props.build_galon_cluster(self, "GalonAwal", Vector3(19.0, 0.0, 0.08), 0.4, 2)
	_kit.build_laundry_line(self, "JemuranAwal", Vector3(20.9, 2.68, -0.12), Vector3(21.7, 2.62, 2.35))

	# Gang Utama ke Timur (x = 20.0 .. 31.6)
	_kit.build_paving_strip(self, "PavingGangUtama", Vector3(25.9, 0.0, 0.9), 0.0, 11.6, alley_width)
	_kit.build_open_drain(self, "GotGangUtama", Vector3(24.7, 0.0, 2.22), 0.0, 11.6, 0.48, 0.38, true, true)
	_kit.build_organic_puddle(self, "GenanganGang1", Vector3(21.2, 0.0, 1.48), 0.55, 0.36, 0.3, 0)
	_kit.build_organic_puddle(self, "GenanganGang2", Vector3(27.5, 0.0, 1.38), 0.62, 0.40, -0.4, 1)

	# Alas paving teras di dalam footprint gang
	_add_floor_slab("AlasTerasUtara", Vector3(7.0, 0.20, 1.2), Vector3(26.6, -0.10, -0.55))
	_add_floor_slab("AlasTerasSelatan", Vector3(14.0, 0.20, 1.3), Vector3(25.4, -0.10, 2.75))

	# Rumah 2 lantai sisi utara & pagar besi
	_kit.build_house(
		self, "RumahDuaLantaiUtara",
		Vector3(26.6, 0.0, -2.95), 0.0,
		6.4, 4.4, 2,
		&"plaster_sage", &"brick_red", &"genteng",
		true, false
	)
	_kit.build_iron_fence(self, "PagarDepanRumah2L", Vector3(26.8, 0.0, -0.25), 0.0, 3.2, 1.35, &"iron_green")
	_kit.build_potted_plant(self, "PotUtara1", Vector3(24.3, 0.0, -0.12), 1.0)
	_kit.build_potted_plant(self, "PotUtara2", Vector3(25.0, 0.0, -0.10), 0.85)
	_kit.build_potted_plant(self, "PotUtara3", Vector3(28.8, 0.0, -0.15), 1.1)

	# Rumah 1 lantai sisi selatan + tembok plester berlumut + motor parkir
	_kit.build_house(
		self, "RumahSatuLantaiSelatan",
		Vector3(21.4, 0.0, 5.10), PI,
		6.2, 4.2, 1,
		&"plaster_weathered", &"brick_red", &"seng",
		true, true, &"tarp_blue"
	)
	_kit.build_mossy_plaster_wall(self, "TembokPlesterBerlumut", Vector3(27.6, 0.0, 2.75), 0.0, 6.4, 2.75, 0.42, &"plaster_weathered")
	_kit.build_brick_wall(self, "TembokPenutupSudutSelatan", Vector3(32.0, 0.0, 2.65), 0.0, 3.0, 3.5, 0.45)
	_kit.build_potted_plant(self, "PotSelatan1", Vector3(25.6, 0.0, 1.72), 0.9)
	_kit.build_potted_plant(self, "PotSelatan2", Vector3(29.2, 0.0, 1.72), 1.05)
	_props.build_parked_motorcycle(self, "MotorGangUtama", Vector3(27.0, 0.0, 1.48), deg_to_rad(86.0), &"moto_red")
	_kit.build_laundry_line(self, "JemuranGang2", Vector3(27.8, 2.65, -0.20), Vector3(28.5, 2.60, 2.60))

	# Jalan buntu 1 (cabang pendek ke timur di x = 32.6 .. 36.2, z = 0.65)
	_kit.build_paving_strip(self, "PavingBuntuTimur", Vector3(34.4, 0.0, 0.65), 0.0, 3.8, 1.8)
	_kit.build_mossy_plaster_wall(self, "DindingBuntuUtara", Vector3(34.6, 0.0, -0.35), 0.0, 4.2, 4.2, 0.42, &"plaster_warm_grey")
	_kit.build_mossy_plaster_wall(self, "DindingBuntuPenghubung", Vector3(32.95, 0.0, -0.95), deg_to_rad(90.0), 1.6, 4.2, 0.40, &"plaster_warm_grey")
	_kit.build_iron_fence(self, "PagarBuntuTimur", Vector3(36.05, 0.0, 0.65), deg_to_rad(90.0), 2.1, 1.85, &"iron_dark")
	_kit.build_brick_wall(self, "TembokBuntuTimurBelakang", Vector3(36.45, 0.0, 0.65), deg_to_rad(90.0), 3.4, 4.8, 0.45)
	_kit.build_potted_plant(self, "PotBuntu1", Vector3(35.4, 0.0, 0.12), 0.9)
	_kit.build_potted_plant(self, "PotBuntu2", Vector3(35.3, 0.0, 1.18), 0.75)
	_kit.build_laundry_line(self, "JemuranBuntu", Vector3(33.4, 2.45, -0.15), Vector3(35.6, 2.40, 1.50))

	# Rumah sudut tenggara Gang Utama
	_kit.build_house(
		self, "RumahSudutGenteng",
		Vector3(35.0, 0.0, 3.90), -PI * 0.5,
		4.6, 4.0, 1,
		&"plaster_dusty_blue", &"brick_red", &"genteng",
		true, true, &"tarp_dark_teal"
	)


func _build_gang_musala_dan_utara() -> void:
	## Cabang Utara: Gang Musala (x = 31.6, z = +1.9 .. -19.5) + Musala Kecil + Gang Belakang Pasar Utara (buntu)
	_kit.build_paving_strip(self, "PavingGangMusala", Vector3(31.6, 0.0, -8.8), deg_to_rad(90.0), 21.6, alley_width)
	_kit.build_open_drain(self, "GotGangMusala", Vector3(30.32, 0.0, -7.8), deg_to_rad(90.0), 14.4, 0.44, 0.36, true, true)
	_kit.build_organic_puddle(self, "GenanganBelok", Vector3(31.7, 0.0, -3.1), 0.58, 0.42, 0.6, 2)
	_kit.build_organic_puddle(self, "GenanganMusala", Vector3(31.5, 0.0, -14.2), 0.54, 0.38, -0.3, 0)

	# Sisi Barat Gang Musala
	_kit.build_iron_fence(self, "PagarBesiBiru", Vector3(30.48, 0.0, -1.7), deg_to_rad(90.0), 2.5, 1.65, &"iron_blue")
	_kit.build_mossy_plaster_wall(self, "TembokBelakangPagarBiru", Vector3(29.85, 0.0, -1.8), deg_to_rad(90.0), 2.6, 3.6, 0.38, &"plaster_warm_grey")
	_kit.build_brick_wall(self, "TembokBataBelokBarat", Vector3(29.85, 0.0, -6.1), deg_to_rad(90.0), 6.4, 3.1, 0.40)

	# Rumah 1 lantai sisi barat Gang Musala (z = -9.3 .. -15.3)
	_kit.build_house(
		self, "RumahGangMusalaBarat",
		Vector3(27.5, 0.0, -12.4), deg_to_rad(90.0),
		5.8, 4.2, 1,
		&"plaster_cream_muted", &"brick_red", &"genteng",
		true, true, &"tarp_blue"
	)
	_kit.build_mossy_plaster_wall(self, "TembokSudutMusalaBarat", Vector3(29.85, 0.0, -16.4), deg_to_rad(90.0), 2.4, 3.2, 0.40, &"plaster_weathered")
	_kit.build_potted_plant(self, "PotMusala1", Vector3(30.7, 0.0, -11.0), 0.95)
	_kit.build_potted_plant(self, "PotMusala2", Vector3(30.7, 0.0, -15.8), 1.05)

	# Sisi Timur Gang Musala (dengan celah terbuka untuk Gang Warung di z = -9.2 .. -6.8!)
	_kit.build_house(
		self, "RumahBelokDuaLantai",
		Vector3(35.0, 0.0, -4.15), -PI * 0.5,
		5.1, 4.0, 2,
		&"plaster_cream_muted", &"plaster_warm_grey", &"seng",
		true, false
	)
	_kit.build_house(
		self, "RumahUtaraGangWarung",
		Vector3(35.1, 0.0, -12.15), -PI * 0.5,
		5.4, 4.2, 2,
		&"plaster_sage", &"brick_red", &"genteng",
		true, false
	)
	_kit.build_potted_plant(self, "PotBelok1", Vector3(32.5, 0.0, -2.5), 0.95)
	_kit.build_potted_plant(self, "PotBelok2", Vector3(32.5, 0.0, -5.8), 1.05)
	_props.build_parked_motorcycle(self, "MotorGangMusala", Vector3(32.2, 0.0, -11.2), deg_to_rad(4.0), &"iron_blue")
	_kit.build_laundry_line(self, "JemuranMusala", Vector3(30.1, 2.75, -13.6), Vector3(33.1, 2.70, -12.8))

	# Pelataran & MUSALA KECIL di ujung utara Gang Musala (x = 37.2, z = -18.2 menghadap Barat)
	_add_floor_slab("PelataranMusala", Vector3(4.5, 0.20, 6.2), Vector3(32.6, -0.10, -18.2))
	_props.build_musala_kecil(self, "MusalaKecil", Vector3(37.2, 0.0, -18.2), -PI * 0.5)
	_kit.build_potted_plant(self, "PotPelataranMusala", Vector3(33.2, 0.0, -15.4), 1.0)
	_props.build_galon_cluster(self, "GalonMusala", Vector3(33.4, 0.0, -20.5), 0.5, 2)

	# Gang Belakang Pasar Utara: cabang ke Barat dari pelataran Musala (z = -18.5, x = 31.6 .. 18.2)
	_kit.build_paving_strip(self, "PavingGangBelakangUtara", Vector3(24.6, 0.0, -18.5), 0.0, 13.6, 2.0)
	_kit.build_house(
		self, "RumahBelakangPasarUtara",
		Vector3(21.8, 0.0, -15.4), PI,
		7.2, 3.6, 2,
		&"plaster_dusty_blue", &"brick_red", &"seng",
		true, false
	)
	_kit.build_mossy_plaster_wall(self, "TembokSelatanGangUtara", Vector3(27.8, 0.0, -17.3), 0.0, 5.0, 3.2, 0.40, &"plaster_weathered")
	_kit.build_brick_wall(self, "TembokUtaraGangBelakang", Vector3(25.2, 0.0, -19.75), 0.0, 14.8, 3.3, 0.42)
	_kit.build_door_and_nako(self, Vector3(23.5, 0.0, -19.52), 0.0, true, 4.0)
	_kit.build_laundry_line(self, "JemuranBelakangUtara", Vector3(22.2, 2.68, -19.5), Vector3(23.0, 2.62, -17.2))
	_kit.build_potted_plant(self, "PotBelakangUtara1", Vector3(20.0, 0.0, -19.2), 0.9)
	_props.build_sapu_lidi(self, "SapuBelakangUtara", Vector3(24.6, 0.0, -19.45), 0.0)
	_props.build_galon_cluster(self, "GalonBelakangUtara", Vector3(19.1, 0.0, -17.9), 0.2, 2)

	# Jalan Buntu Utara-Barat (tertutup rapat di x = 18.0)
	_kit.build_iron_fence(self, "PagarBuntuUtaraBarat", Vector3(18.0, 0.0, -18.5), deg_to_rad(90.0), 2.5, 1.85, &"iron_dark")
	_kit.build_brick_wall(self, "TembokBuntuUtaraBarat", Vector3(17.5, 0.0, -18.5), deg_to_rad(90.0), 3.6, 5.2, 0.48)


func _build_gang_warung_dan_lapangan() -> void:
	## Gang Warung (z = -8.0, x = 31.6 .. 39.2) menuju LAPANGAN SEMPIT (x = 39.2 .. 49.4, z = -10.4 .. +2.2)
	_kit.build_paving_strip(self, "PavingGangWarung", Vector3(35.6, 0.0, -8.0), 0.0, 7.6, 2.2)
	_kit.build_laundry_line(self, "JemuranGangWarung", Vector3(35.2, 2.68, -9.3), Vector3(36.0, 2.64, -6.7))
	_kit.build_potted_plant(self, "PotGangWarung1", Vector3(34.2, 0.0, -9.0), 0.9)
	_kit.build_potted_plant(self, "PotGangWarung2", Vector3(36.8, 0.0, -7.0), 0.95)

	# Lantai Lapangan Sempit (x = 39.0 .. 49.4, z = -10.6 .. +2.4)
	_add_floor_slab("LantaiLapanganSempit", Vector3(10.6, 0.20, 13.2), Vector3(44.2, -0.10, -4.1))
	# Garis lapangan pudar (tanpa cast shadow)
	var line_mats: Array[Array] = [
		[Vector3(8.2, 0.015, 0.12), Vector3(44.2, 0.008, -8.2)],
		[Vector3(8.2, 0.015, 0.12), Vector3(44.2, 0.008, 0.0)],
		[Vector3(0.12, 0.015, 8.2), Vector3(40.1, 0.008, -4.1)],
		[Vector3(0.12, 0.015, 8.2), Vector3(48.3, 0.008, -4.1)],
		[Vector3(0.12, 0.015, 8.2), Vector3(44.2, 0.008, -4.1)],
	]
	for idx: int in range(line_mats.size()):
		var lm: MeshInstance3D = _kit.add_visual_box(self, "GarisLapangan_%d" % idx, line_mats[idx][0] as Vector3, line_mats[idx][1] as Vector3, &"curb_concrete")
		lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# 2 Gawang kecil kampung (pipa besi sederhana) di Utara & Selatan lapangan
	_build_mini_goal("GawangTimur", Vector3(48.1, 0.0, -4.1), deg_to_rad(-90.0))
	_build_mini_goal("GawangBarat", Vector3(40.3, 0.0, -5.6), deg_to_rad(90.0))

	# Genangan kecil di pinggir lapangan
	_kit.build_organic_puddle(self, "GenanganLapangan", Vector3(41.8, 0.0, -0.4), 0.72, 0.48, 0.4, 1)

	# WARUNG KELONTONG di sisi utara Lapangan (x = 44.0, z = -12.2 menghadap Selatan)
	_props.build_warung_kelontong(self, "WarungKelontong", Vector3(44.0, 0.0, -12.2), 0.0)
	_props.build_sapu_lidi(self, "SapuWarung", Vector3(46.2, 0.0, -10.35), 0.0)

	# POS RONDA di sudut tenggara Lapangan (x = 47.4, z = 0.4 menghadap Barat)
	_props.build_pos_ronda(self, "PosRonda", Vector3(47.4, 0.0, 0.4), -PI * 0.5)

	# GEROBAK BAKSO mangkal di sisi barat Lapangan (x = 39.8, z = -1.8 menghadap Timur)
	_props.build_gerobak_bakso(self, "GerobakBakso", Vector3(39.8, 0.0, -1.8), deg_to_rad(90.0))
	_props.build_galon_cluster(self, "GalonBakso", Vector3(39.6, 0.0, -3.5), 0.1, 2)

	# Motor parkir di depan warung & pinggir lapangan
	_props.build_parked_motorcycle(self, "MotorWarung", Vector3(41.0, 0.0, -9.2), deg_to_rad(145.0), &"moto_red")
	_props.build_parked_motorcycle(self, "MotorLapangan", Vector3(47.8, 0.0, -6.8), deg_to_rad(-20.0), &"iron_dark")

	# Penutup sisi barat lapangan antara Gerobak Bakso & Gang Warung + rumah pengapit timur/utara
	_kit.build_mossy_plaster_wall(self, "TembokBaratLapangan", Vector3(38.4, 0.0, -2.0), deg_to_rad(90.0), 9.6, 3.8, 0.45, &"plaster_warm_grey")
	_kit.build_mossy_plaster_wall(self, "TembokBaratWarung", Vector3(39.5, 0.0, -10.8), 0.0, 4.6, 3.8, 0.45, &"plaster_weathered")
	_kit.build_house(
		self, "RumahTimurUtaraLapangan",
		Vector3(49.2, 0.0, -12.0), 0.0,
		5.4, 4.2, 2,
		&"plaster_dusty_blue", &"brick_red", &"genteng",
		true, false
	)
	_kit.build_house(
		self, "RumahTimurLapangan",
		Vector3(51.4, 0.0, -4.6), -PI * 0.5,
		9.6, 4.0, 2,
		&"plaster_weathered", &"plaster_warm_grey", &"seng",
		true, false
	)
	_kit.build_potted_plant(self, "PotLapangan1", Vector3(48.8, 0.0, -8.8), 1.05)
	_kit.build_potted_plant(self, "PotLapangan2", Vector3(48.8, 0.0, -2.2), 0.95)
	_kit.build_laundry_line(self, "JemuranLapangan", Vector3(38.7, 2.75, 0.5), Vector3(42.2, 2.70, 2.0))


func _build_gang_selatan_berkelok() -> void:
	## Gang Selatan: turun dari Lapangan (x = 43.6, z = 2.0 .. 10.2) lalu berbelok ke Barat (z = 10.2, x = 43.6 .. 19.4)
	_kit.build_paving_strip(self, "PavingGangSelatanTurun", Vector3(43.6, 0.0, 6.2), deg_to_rad(90.0), 8.6, 2.2)
	_kit.build_paving_strip(self, "PavingGangSelatanBarat", Vector3(31.5, 0.0, 10.2), 0.0, 24.4, 2.1)
	_kit.build_open_drain(self, "GotGangSelatan", Vector3(31.0, 0.0, 11.45), 0.0, 22.0, 0.44, 0.36, true, true)
	_kit.build_organic_puddle(self, "GenanganSelatan", Vector3(36.2, 0.0, 9.7), 0.60, 0.38, -0.2, 2)

	# Rumah di tengah blok selatan (antara Gang Utama & Gang Selatan -> menutup blok selatan dari atap!)
	_kit.build_house(
		self, "RumahBlokSelatanTimur",
		Vector3(39.6, 0.0, 5.8), PI,
		5.4, 5.8, 2,
		&"plaster_cream_muted", &"brick_red", &"genteng",
		true, false
	)
	_kit.build_house(
		self, "RumahBlokSelatanTengah",
		Vector3(30.4, 0.0, 6.0), PI,
		11.6, 5.6, 2,
		&"plaster_sage", &"plaster_warm_grey", &"seng",
		true, false
	)
	_kit.build_mossy_plaster_wall(self, "TembokUtaraGangSelatan", Vector3(21.8, 0.0, 8.95), 0.0, 6.6, 3.1, 0.40, &"plaster_weathered")

	# Sisi Timur Gang Selatan Turun (di selatan Pos Ronda)
	_kit.build_house(
		self, "RumahTenggaraGang",
		Vector3(47.4, 0.0, 6.6), -PI * 0.5,
		8.8, 5.0, 2,
		&"plaster_dusty_blue", &"brick_red", &"seng",
		true, false
	)

	# Deretan Rumah Selatan sepanjang Gang Selatan (z = 13.8, menghadap Utara ke Gang Selatan)
	_kit.build_house(
		self, "RumahSelatan1",
		Vector3(23.5, 0.0, 14.0), PI,
		8.2, 4.4, 2,
		&"plaster_weathered", &"brick_red", &"genteng",
		true, true, &"tarp_blue"
	)
	_kit.build_house(
		self, "RumahSelatan2",
		Vector3(32.0, 0.0, 14.0), PI,
		8.4, 4.4, 2,
		&"plaster_cream_muted", &"plaster_warm_grey", &"seng",
		true, false
	)
	_kit.build_house(
		self, "RumahSelatan3",
		Vector3(40.6, 0.0, 14.0), PI,
		8.6, 4.4, 2,
		&"plaster_sage", &"brick_red", &"genteng",
		true, true, &"tarp_dark_teal"
	)

	# Kehidupan di Gang Selatan: motor, galon, sapu lidi, pot, jemuran bergoyang
	_props.build_parked_motorcycle(self, "MotorGangSelatan", Vector3(33.4, 0.0, 9.55), deg_to_rad(-84.0), &"iron_green")
	_props.build_galon_cluster(self, "GalonSelatan", Vector3(26.8, 0.0, 9.35), 0.3, 2)
	_props.build_sapu_lidi(self, "SapuSelatan", Vector3(38.2, 0.0, 9.10), deg_to_rad(180.0))
	_kit.build_potted_plant(self, "PotGangSelatan1", Vector3(29.0, 0.0, 9.35), 0.95)
	_kit.build_potted_plant(self, "PotGangSelatan2", Vector3(42.6, 0.0, 4.5), 1.0)
	_kit.build_laundry_line(self, "JemuranSelatan1", Vector3(28.0, 2.72, 9.0), Vector3(28.8, 2.66, 11.7))
	_kit.build_laundry_line(self, "JemuranSelatan2", Vector3(42.5, 2.70, 5.6), Vector3(44.8, 2.66, 6.2))

	# Jalan Buntu Selatan (x = 19.2, z = 10.2) -> TIDAK menembus Pasar!
	_kit.build_iron_fence(self, "PagarBuntuSelatan", Vector3(19.2, 0.0, 10.2), deg_to_rad(90.0), 2.5, 1.85, &"iron_blue")
	_kit.build_brick_wall(self, "TembokBuntuSelatan", Vector3(18.7, 0.0, 10.2), deg_to_rad(90.0), 4.2, 5.2, 0.48)


func _build_perimeter_penutup_penuh() -> void:
	## Rumah latar & dinding keliling tinggi menutup 100% sisi luar agar tidak ada celah jatuh atau lantai kosong.
	# Belakang tembok bata utara area awal (x = 17.0 .. 23.6, z = -3.0)
	_kit.build_house(
		self, "RumahLatarUtaraAwal",
		Vector3(20.3, 0.0, -2.95), 0.0,
		6.4, 4.6, 2,
		&"plaster_warm_grey", &"plaster_cream_muted", &"seng",
		false, false
	)
	# Belakang belokan barat (mengisi blok antara Pasar, Gang Utama, dan Gang Musala)
	_kit.build_house(
		self, "RumahLatarBaratLaut",
		Vector3(23.5, 0.0, -8.5), 0.0,
		11.4, 6.8, 2,
		&"plaster_dusty_blue", &"brick_red", &"genteng",
		false, false
	)
	# Belakang tembok utara Gang Belakang Pasar Utara
	_kit.build_house(
		self, "RumahLatarUtaraJauh1",
		Vector3(22.5, 0.0, -22.2), 0.0,
		10.0, 4.4, 2,
		&"plaster_weathered", &"brick_red", &"seng",
		false, false
	)
	_kit.build_house(
		self, "RumahLatarUtaraJauh2",
		Vector3(32.0, 0.0, -22.6), 0.0,
		9.0, 4.4, 2,
		&"plaster_cream_muted", &"plaster_warm_grey", &"genteng",
		false, false
	)
	# Penutup sudut timur laut antara Musala & Warung Kelontong
	_kit.build_house(
		self, "RumahLatarTimurLaut",
		Vector3(41.2, 0.0, -17.6), 0.0,
		8.0, 6.8, 2,
		&"plaster_warm_grey", &"brick_red", &"genteng",
		false, false
	)

	# Dinding perimeter pengaman paling luar (tinggi 6.5m) di keempat sisi kampung
	_kit.add_solid_box(self, "BatasLuarTimurPenuh", Vector3(0.7, 6.5, 38.0), Vector3(50.2, 3.25, -4.5), &"plaster_warm_grey")
	_kit.add_solid_box(self, "BatasLuarUtaraPenuh", Vector3(34.5, 6.5, 0.7), Vector3(34.0, 3.25, -21.2), &"plaster_warm_grey")
	_kit.add_solid_box(self, "BatasLuarSelatanPenuh", Vector3(34.0, 6.5, 0.7), Vector3(34.2, 3.25, 13.0), &"plaster_warm_grey")
	_kit.add_solid_box(self, "BatasLuarBaratSelatan", Vector3(0.7, 6.5, 11.2), Vector3(17.0, 3.25, 7.6), &"plaster_warm_grey")
	_kit.add_solid_box(self, "BatasLuarBaratUtara", Vector3(0.7, 6.5, 20.8), Vector3(17.0, 3.25, -10.8), &"plaster_warm_grey")


func _build_parkour_dan_kabel() -> void:
	## Jalur lompat atap/tembok terhubung (Δy <= 0.85m di setiap langkah) + tiang & kabel listrik.
	# Jalur Parkour 1 (Gang Utama -> Terpal Biru -> Atap Seng -> Tembok Plester -> Kanopi Rumah 2L)
	_kit.add_solid_box(self, "PijakanParkour1", Vector3(0.95, 0.65, 0.85), Vector3(23.75, 0.325, 1.62), &"wood_frame")
	_kit.add_solid_box(self, "PijakanParkour2", Vector3(0.92, 1.45, 0.75), Vector3(24.15, 0.725, 2.58), &"concrete_trim")
	_kit.add_solid_box(self, "PijakanUtara1", Vector3(0.85, 0.68, 0.75), Vector3(23.0, 0.34, 0.15), &"wood_dark")
	_kit.add_solid_box(self, "PijakanUtara2", Vector3(0.85, 1.48, 0.65), Vector3(22.1, 0.74, 0.08), &"concrete_trim")
	_kit.add_solid_box(self, "PijakanACUtara", Vector3(0.90, 0.55, 0.50), Vector3(21.1, 2.02, 0.05), &"plaster_weathered")

	# Jalur Parkour 2 (Lapangan Sempit -> Warung Kelontong -> Kanopi Seng -> Atap Warung -> Pos Ronda)
	_kit.add_solid_box(self, "PijakanWarung1", Vector3(0.95, 0.72, 0.80), Vector3(46.9, 0.36, -9.8), &"wood_frame")
	_kit.add_solid_box(self, "PijakanWarung2", Vector3(0.95, 1.52, 0.80), Vector3(46.9, 0.76, -10.8), &"concrete_trim")
	# Jembatan papan kayu antar atap dari sisi timur lapangan menuju atap Pos Ronda
	_kit.add_solid_box(self, "PijakanPosRonda1", Vector3(0.85, 0.75, 0.85), Vector3(48.5, 0.375, -1.6), &"wood_dark")
	_kit.add_solid_box(self, "PijakanPosRonda2", Vector3(0.85, 1.55, 0.85), Vector3(48.7, 0.775, -0.7), &"concrete_trim")
	_kit.add_solid_box(self, "PijakanPosRonda3", Vector3(0.95, 2.25, 0.85), Vector3(48.7, 1.125, 0.2), &"wood_frame")

	# Jalur Parkour 3 (Gang Musala -> Atap Rumah Gang Musala Barat -> Pelataran Musala)
	_kit.add_solid_box(self, "PijakanMusala1", Vector3(0.85, 0.68, 0.80), Vector3(30.6, 0.34, -9.6), &"wood_frame")
	_kit.add_solid_box(self, "PijakanMusala2", Vector3(0.85, 1.48, 0.75), Vector3(30.3, 0.74, -10.5), &"concrete_trim")

	# Tiang & kabel listrik menjalar di seluruh gang & lapangan
	var pole1: Vector3 = Vector3(19.3, 0.0, 1.85)
	var pole2: Vector3 = Vector3(30.45, 0.0, 2.05)
	var pole3: Vector3 = Vector3(30.55, 0.0, -8.8)
	var pole4: Vector3 = Vector3(30.55, 0.0, -17.4)
	var pole5: Vector3 = Vector3(39.4, 0.0, -9.6)
	var pole6: Vector3 = Vector3(48.6, 0.0, -9.2)
	var pole7: Vector3 = Vector3(44.6, 0.0, 9.2)

	_kit.build_utility_pole(self, "TiangListrik1", pole1, 6.0)
	_kit.build_utility_pole(self, "TiangListrik2", pole2, 6.2)
	_kit.build_utility_pole(self, "TiangListrik3", pole3, 6.0)
	_kit.build_utility_pole(self, "TiangListrik4", pole4, 6.0)
	_kit.build_utility_pole(self, "TiangListrik5", pole5, 6.2)
	_kit.build_utility_pole(self, "TiangListrik6", pole6, 6.0)
	_kit.build_utility_pole(self, "TiangListrik7", pole7, 6.0)

	_kit.build_power_cable(self, "KabelUtama1", pole1 + Vector3(0.0, 5.55, -0.3), pole2 + Vector3(0.0, 5.75, -0.3), 0.42)
	_kit.build_power_cable(self, "KabelUtama2", pole1 + Vector3(0.0, 5.55, 0.3), pole2 + Vector3(0.0, 5.75, 0.3), 0.50)
	_kit.build_power_cable(self, "KabelMusala1", pole2 + Vector3(-0.2, 5.75, 0.0), pole3 + Vector3(-0.2, 5.55, 0.0), 0.45)
	_kit.build_power_cable(self, "KabelMusala2", pole3 + Vector3(-0.2, 5.55, 0.0), pole4 + Vector3(-0.2, 5.55, 0.0), 0.42)
	_kit.build_power_cable(self, "KabelWarung1", pole3 + Vector3(0.0, 5.55, 0.2), pole5 + Vector3(0.0, 5.75, 0.2), 0.44)
	_kit.build_power_cable(self, "KabelLapangan1", pole5 + Vector3(0.0, 5.75, -0.2), pole6 + Vector3(0.0, 5.55, -0.2), 0.52)
	_kit.build_power_cable(self, "KabelLapangan2", pole5 + Vector3(0.0, 5.15, 0.2), pole6 + Vector3(0.0, 4.95, 0.2), 0.58)
	_kit.build_power_cable(self, "KabelSelatan1", pole6 + Vector3(0.0, 5.55, 0.0), pole7 + Vector3(0.0, 5.55, 0.0), 0.65)
	_kit.build_power_cable(self, "KabelSelatan2", pole7 + Vector3(0.0, 5.15, 0.0), Vector3(28.0, 5.0, 11.4), 0.55)


func _spawn_ayam_kampung() -> void:
	## 5 Ayam kampung berkeliaran di lapangan sempit, dekat warung, pelataran musala, dan gang selatan.
	var spawns: Array[Dictionary] = [
		{"name": "AyamLapangan1", "pos": Vector3(43.2, 0.0, -4.5), "radius": 3.4, "col": Color(0.56, 0.34, 0.20, 1.0), "wing": Color(0.28, 0.18, 0.12, 1.0)},
		{"name": "AyamLapangan2", "pos": Vector3(45.4, 0.0, -2.2), "radius": 3.0, "col": Color(0.76, 0.72, 0.64, 1.0), "wing": Color(0.42, 0.36, 0.30, 1.0)},
		{"name": "AyamWarung", "pos": Vector3(42.5, 0.0, -7.8), "radius": 2.4, "col": Color(0.24, 0.22, 0.20, 1.0), "wing": Color(0.48, 0.26, 0.15, 1.0)},
		{"name": "AyamMusala", "pos": Vector3(31.8, 0.0, -17.6), "radius": 1.8, "col": Color(0.62, 0.42, 0.24, 1.0), "wing": Color(0.35, 0.22, 0.14, 1.0)},
		{"name": "AyamSelatan", "pos": Vector3(35.0, 0.0, 10.1), "radius": 2.5, "col": Color(0.50, 0.32, 0.20, 1.0), "wing": Color(0.22, 0.18, 0.15, 1.0)},
	]
	for i: int in range(spawns.size()):
		var cfg: Dictionary = spawns[i]
		var chicken: KampungChicken = KampungChicken.new()
		chicken.name = String(cfg["name"])
		chicken.position = cfg["pos"] as Vector3
		chicken.patrol_radius = float(cfg["radius"])
		chicken.feather_color = cfg["col"] as Color
		chicken.wing_color = cfg["wing"] as Color
		chicken.seed_offset = i + 1
		add_child(chicken)


func _build_mini_goal(goal_name: String, pos: Vector3, yaw: float) -> void:
	var root: Node3D = Node3D.new()
	root.name = goal_name
	root.position = pos
	root.rotation.y = yaw
	add_child(root)
	_kit.add_solid_cyl(root, "TiangGawangL", 0.04, 1.25, Vector3(-0.95, 0.625, 0.0), &"plaster_weathered", 6)
	_kit.add_solid_cyl(root, "TiangGawangR", 0.04, 1.25, Vector3(0.95, 0.625, 0.0), &"plaster_weathered", 6)
	_kit.add_visual_box(root, "MistarGawang", Vector3(1.98, 0.07, 0.07), Vector3(0.0, 1.25, 0.0), &"plaster_weathered")


func _add_floor_slab(slab_name: String, box_size: Vector3, pos: Vector3) -> void:
	var body: StaticBody3D = _kit.add_solid_box(self, slab_name, box_size, pos, &"paving_grey")
	(body.get_child(0) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
