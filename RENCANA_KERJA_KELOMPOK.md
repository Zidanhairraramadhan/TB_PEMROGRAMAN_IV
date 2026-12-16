# Rencana Kerja Kelompok & Papan Tugas (Modul 12)

## 1. Papan Tugas (*Task Board*)

| Kolom | ID Tugas | Deskripsi Fitur (Menyeluruh dari Rancangan hingga Uji) | Penanggung Jawab | Tenggat |
| :--- | :--- | :--- | :--- | :--- |
| **Selesai** | `T-01` | Inisialisasi proyek Flutter, struktur direktori berlapis (`model`, `data`, `layanan`, `tampilan`, `widget`), & `pubspec.yaml` | Zidan Hairra Ramadhan | Hari 1 |
| **Selesai** | `T-02` | Implementasi `DatabaseLokal` (Sembast), `Preferensi` (`SharedPreferences`), model & repositori `StokPosko`, serta `StokPoskoPage` + `FormStokPage` (termasuk fitur hapus & error state) | Zidan Hairra Ramadhan | Hari 2 |
| **Selesai** | `T-03` | Implementasi `PermintaanDarurat`, `PermintaanRepository`, `BerandaPage`, `PermintaanPage`, `FormPermintaanPage`, & `SinkronisasiApi` (`GET`/`POST`/`PUT` + mode luring) | Anggota 2 | Hari 3 |
| **Selesai** | `T-04` | Implementasi fitur perangkat: `PindaiBarangPage` (QR + debounce), `SerahTerimaPage` (foto + GPS), `LayananLokasi`, & `PetaPoskoPage` (OSM + jarak km) | Anggota 3 | Hari 4 |
| **Selesai** | `T-05` | Penyusunan unit test (`model_test.dart`) & widget test (`widget_test.dart`) hingga `flutter test` lulus 100% | Seluruh Anggota | Hari 5 |
| **Ditinjau** | `T-06` | Asistensi dokumen analisis, perancangan, & storyboard 9:16 bersama dosen pengampu | Zidan Hairra Ramadhan | Pertemuan 13 |
| **Rencana** | `T-07` | Produksi video reel Instagram (durasi <= 3 menit) berdasarkan `STORYBOARD_RELIEF_LOG.md` | Anggota 3 | Modul 14 |

---

## 2. Kesepakatan Kerja Repositori (Format 12.2 Modul 12)

- **Struktur Cabang (*Branch*):**
  - `main`: hanya berisi kode yang sudah diuji dan lolos `flutter test`.
  - `dev`: integrasi pekerjaan seluruh anggota.
  - `fitur/<nama>`: satu cabang untuk satu fitur.
- **Format Pesan Commit:**
  - `feat: ...` untuk penambahan fitur baru.
  - `fix: ...` untuk perbaikan bug.
  - `docs: ...` untuk pembaruan dokumentasi analisis/perancangan/panduan.
- **Ketentuan Peninjauan:**
  - Setiap Pull Request ditinjau minimal satu anggota lain.
  - Kode yang belum lolos `flutter analyze` dan `flutter test` tidak digabungkan ke `dev`/`main`.
