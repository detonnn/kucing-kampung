# PRD: Kucing Kampung (judul sementara)

## 1. Ringkasan
Game petualangan 3D low-poly di browser. Pemain jadi kucing kampung Indonesia yang mencari majikan. Di depan manusia: lucu dan gemas. Di belakang: berebut wilayah, berkelahi, dan susah payah cari makan.

- Engine: Godot 4.x stable terbaru, GDScript
- Platform: browser desktop (keyboard + mouse)
- Bahasa game: Indonesia santai

## 2. Goals
| Goal | Terukur kalau |
|---|---|
| Dua sisi hidup kucing terasa | Berkelahi/nyolong punya akibat ke penilaian manusia |
| Bisa ditamatkan | Vertical slice selesai dalam 20-30 menit |
| Terasa Indonesia | Tiap map punya minimal 5 properti/suara khas |
| Ringan | Target 30+ FPS di laptop grafis terintegrasi; download awal di bawah 50 MB |

**Non-goals (v1):** multiplayer, mobile, gamepad, open world, voice acting, darah/gore.

## 3. Core loop
Bangun -> cari makan -> hadapi kucing lain -> bersihkan diri -> dekati calon majikan -> tidur (ganti hari).

## 4. Mekanik
**Status**
- Lapar: turun seiring waktu. Kalau habis, HP ikut turun.
- HP dan Stamina: untuk berkelahi, lari, lompat.
- Penampilan: turun kalau berkelahi atau ngorek sampah; naik kalau jilat badan.
- Kepercayaan (0-100): per calon majikan.

**Mode gemas:** mengeong, gosok kaki, guling, tatapan melas. Tiap majikan punya kesukaan yang harus ditemukan pemain. Aksi yang diulang terus makin kecil efeknya.

**Sisi liar:** cakar, hindar, desis (gertak), kabur. Cari makan: minta, nyolong ikan, ngorek sampah, tangkap tikus.

**Aturan utama:** kalau calon majikan melihat (cone of vision) kucing berkelahi atau nyolong, Kepercayaan turun. Penampilan rendah mengurangi hasil aksi gemas.

**Gagal:** HP 0 berarti pingsan, bangun di tempat aman, waktu maju 1 hari, Lapar tinggal sedikit. Tidak ada permadeath.

**Menang:** Kepercayaan 100 + quest pribadi majikan selesai = diadopsi.

## 5. Map
| Map | Isi | Calon majikan | Tantangan |
|---|---|---|---|
| Pasar (v1) | Lapak ikan, gerobak, karung, gang becek | Ibu penjual ikan | Preman pasar: kucing oren |
| Desa | Sawah, pos ronda, warung | Mbah | Anjing, hujan |
| Pesisir | Perahu, jaring, pelelangan ikan | Anak nelayan | Ombak, geng kucing dermaga |
| Kota | Ruko, motor, warteg, gang sempit | Mahasiswa kos | Lalu lintas |

Tiap majikan menghasilkan ending berbeda.

## 6. Scope v1 (vertical slice)
Hanya map Pasar: 1 kucing pemain, 1 calon majikan, 1 rival bos, 2 kucing biasa, 3 sumber makanan, siklus hari, HUD, save/load, menu, ending.

### Tambahan M1.5: Lingkungan Kampung di Sekitar Pasar
Sebelum M2, area Pasar diperluas dengan lingkungan pemukiman kampung padat di sekitarnya (bukan map Kota maupun Desa; map Desa, Pesisir, dan Kota belum dikerjakan):
- Kit modular low-poly dengan pemakaian ulang mesh & material: tembok bata ekspos, tembok plester kusam berlumut, rumah 1–2 lantai, atap genteng & seng, terpal, pintu/jendela nako, got terbuka, paving block, pot tanaman, jemuran, tiang & kabel listrik, pagar besi.
- Tata letak pemukiman padat: gang sempit (muat 1–2 orang), berkelok, ada jalan buntu, jalur atap/tembok untuk dilompati, dan 1 jalan tembus ke Pasar.
- Kamera orang ketiga adaptif untuk gang sempit (tidak menembus dinding atau menempel ke kucing), palet warna lebih natural dengan kontras bayangan kuat (mengurangi dominasi kuning), penghitung FPS toggle `F3`, dan boot splash kustom "Kucing Kampung".
- Pengerjaan bertahap: 1 potongan gang disetujui lewat playtest web lebih dulu sebelum memperluas ke seluruh area kampung.

### Tambahan M1.6: Optimasi Batching & Perluasan Kampung Sekitar Pasar
Setelah potongan gang M1.5 disetujui:
- **Optimasi render:** Penggabungan elemen statis berulang lewat `MultiMeshInstance3D` dan merge `ArrayMesh` per material (`StaticMeshBatcher`), ditambah tuning bayangan (`PSSM 2-Splits`) agar draw calls di titik terberat tetap di bawah 800 dan performa 30+ FPS.
- **Pencahayaan:** Ambient light dinaikkan agar area bayangan gang tidak gelap tanpa membuat tembok plester silau.
- **Perluasan area kampung di sekitar Pasar:** Gang bercabang (Gang Utama, Gang Musala, Gang Belakang Pasar Utara, Gang Warung, Gang Selatan berkelok), warung kelontong, pos ronda, musala kecil, lapangan sempit, jalur parkour atap terhubung, dan perimeter tertutup rapat (tanpa celah jatuh; tetap 1 jalan tembus ke Pasar).
- **Kehidupan latar (belum ada NPC manusia / sistem gameplay baru):** Motor parkir, gerobak bakso, galon air, sapu lidi, ayam kampung berkeliaran, dan jemuran bergoyang tertiup angin.

### Tambahan M1.7: Model & Animasi Kucing Kampung (Blender -> GLB)
- Mengganti visual placeholder kucing dengan model low-poly stylized belang tiga (`assets/source/kucing_kampung.blend` → `assets/models/kucing_kampung.glb`, `3.468 tris`, `8` material warna per-face bertepi organik tegas, tanpa bulu/tekstur eksternal).
- Rig quadruped 29 tulang dengan 5 animasi (`idle`, `walk`, `run`, `jump`, `land`), kaki selaras kecepatan gerak (anti meluncur), ekor ikut bergerak dinamis, dikendalikan lewat `CatAnimationController` berbasis signal.
- Kamera gang sempit diperbarui (`dynamic FOV` + `vertical lift` + `look_at` pusat kucing + transparansi penghalang) agar tubuh kucing selalu utuh di layar.

Map lain (Desa, Pesisir, Kota) dikerjakan setelah v1 lolos playtest.

## 7. Kontrol
WASD gerak, mouse kamera, Space lompat, Shift lari, klik kiri cakar, klik kanan hindar, Q desis, E interaksi, 1-4 aksi gemas, F jilat badan, Esc pause.

## 8. Art dan audio
- Low-poly, warna hangat, tekstur minim.
- Placeholder dari primitive Godot dulu; aset final hanya CC0 atau buatan sendiri, dicatat di CREDITS.md.
- Suara: tawar-menawar pasar, motor, meong.

## 9. Teknis
- Renderer Compatibility (wajib untuk web), export single-threaded.
- Data kucing, majikan, makanan sebagai Resource (.tres) supaya map baru tidak perlu ubah kode inti.
- Save ke user://. Audio mulai setelah klik pertama.
