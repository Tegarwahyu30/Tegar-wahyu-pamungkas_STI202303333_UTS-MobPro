# Personal Journal (UTS Mobile Programming)

Aplikasi Flutter untuk mencatat kegiatan harian, menyimpan tanggal, waktu, dan gambar galeri.

### Fitur:
- Input judul, isi, tanggal & waktu
- Simpan catatan permanen dengan File I/O (`path_provider`)
- Pilih foto dari galeri (`image_picker`)
- Navigasi 3 tab: Home, Tambah, Galeri
- SnackBar dan Dialog interaktif
- Tampilan responsif dan estetis

### Struktur Kode:
- `models/` — model data catatan
- `pages/` — halaman UI utama
- `utils/` — penyimpanan data lokal
- `widgets/` — komponen UI kecil

### Cara Menjalankan:
```bash
flutter pub get
flutter run
