# Aturan proyek: Kucing Kampung

- Sumber kebenaran: PRD.md. Kalau bentrok atau ambigu, tanya dulu.
- Godot 4.x, GDScript bertipe (static typing). DILARANG C# (tidak bisa export web) dan sintaks Godot 3.
- Renderer Compatibility. Jangan pakai fitur khusus Forward+.
- Struktur: scenes/, scripts/, resources/, assets/, build/.
- snake_case untuk file, PascalCase untuk class. Satu script satu tanggung jawab. Komunikasi antar sistem lewat signal.
- Angka balancing di Resource atau @export, bukan hardcode.
- Jangan tambah fitur di luar PRD. Jangan tambah plugin atau aset eksternal tanpa izin.
- Tanya dulu sebelum: hapus file, ganti versi engine, ubah struktur folder, commit/push.
- Jangan klaim "jalan" tanpa bukti. Jalankan Godot headless, tempel error/output. Yang butuh dilihat mata, minta user playtest.
- Balas dalam bahasa Indonesia, singkat.
