# Dokumen Analisis dan Perancangan Sistem — RELIEF-LOG

**Mata Kuliah:** Pemrograman IV (D4 Teknik Informatika — ULBI)  
**Modul:** Modul 12 — Proyek Kelompok Tahap I: Analisis dan Perancangan  
**Topik Proyek:** RELIEF-LOG: Sistem Manajemen Penyaluran Bantuan Logistik Bencana Multi-Posko Berbasis Mobile  
**Penyusun:** Zidan Hairra Ramadhan (NPM: 714240061) — Kelas 3C  

---

## 1. Pernyataan Masalah

Koordinator posko pengungsian, relawan armada pengiriman, dan Satgas Logistik BPBD di wilayah terdampak bencana sering mengalami ketidaksesuaian catatan stok bantuan (sembako, selimut, air bersih, tenda, dan obat-obatan) serta tumpang tindih distribusi antarposko karena pencatatan masih dilakukan secara manual di atas kertas dan jaringan internet di lokasi bencana kerap terputus. Apabila masalah ini tidak diselesaikan, posko terpencil berisiko kehabisan logistik kritis tanpa terdeteksi sementara posko lain mengalami penumpukan barang, serta bukti serah terima bantuan sulit diverifikasi secara akurat.

---

## 2. Daftar Aktor dan Perannya

| No | Aktor | Peran Utama |
| :--- | :--- | :--- |
| 1 | **Koordinator Posko Lapangan** | Mengelola stok logistik di posko aktif, memindai QR barang masuk/keluar, serta mengajukan permintaan kebutuhan darurat. |
| 2 | **Relawan / Pengemudi Armada** | Mengantar logistik dari Gudang Induk ke posko tujuan dan merekam bukti serah terima (*Digital Proof of Delivery* dengan foto & GPS). |
| 3 | **Satgas Logistik / Admin BPBD** | Memantau ketersediaan stok seluruh posko pada peta sebaran, menindaklanjuti permintaan darurat, dan memantau status sinkronisasi. |

---

## 3. Spesifikasi Kebutuhan Perangkat Lunak (SRS IEEE 29148:2011)

### 3.1. Kebutuhan Fungsional (`KF`)

> Sesuai ketentuan Tabel 13 Modul 12, kebutuhan berkategori **Wajib** dibatasi paling banyak **5 butir**.

| Kode | Pernyataan Kebutuhan Fungsional | Prioritas |
| :--- | :--- | :--- |
| **KF-01** | Koordinator Posko dapat melihat, mencari, memfilter per kategori, menambah, mengubah, menghapus, serta menyesuaikan jumlah stok (`+`/`-`) per posko dari database lokal Sembast. | **Wajib** |
| **KF-02** | Petugas dapat mencatat barang masuk (`+1`) atau barang keluar (`-1`) secara otomatis dengan memindai QR Code barang maupun memasukkan kode secara manual. | **Wajib** |
| **KF-03** | Koordinator Posko dapat mengajukan dan memperbarui status permintaan kebutuhan darurat dengan format kode `REQ-YYYY-NNNN` dan tingkat prioritas (`Kritis`, `Tinggi`, `Normal`). | **Wajib** |
| **KF-04** | Relawan Armada dapat merekam bukti serah terima bantuan (*Digital Proof of Delivery*) berupa nomor manifest, penerima, rincian barang, foto kamera/galeri, dan koordinat GPS ke penyimpanan lokal. | **Wajib** |
| **KF-05** | Sistem menyimpan seluruh transaksi ke Sembast dengan penanda `tersinkron = false` dan menyinkronkannya ke layanan web REST API (`GET`/`POST`/`PUT`) saat jaringan tersedia. | **Wajib** |
| **KF-06** | Satgas Logistik dapat melihat peta sebaran posko berbasis OpenStreetMap dengan pin status stok (Gudang Induk, Posko Aman, Posko Kritis, Titik POD) dan jarak dari Gudang Induk. | **Sebaiknya** |
| **KF-07** | Pengguna dapat mengatur identitas petugas, peran, posko aktif, dan preferensi mode gelap yang tersimpan secara persisten melalui `SharedPreferences`. | **Opsional** |

### 3.2. Kebutuhan Non-Fungsional (`KNF`)

| Kode | Aspek | Pernyataan Kebutuhan Non-Fungsional |
| :--- | :--- | :--- |
| **KNF-01** | **Kinerja** | Daftar stok posko dan riwayat permintaan darurat tampil paling lambat 3 detik untuk hingga 500 rekaman data lokal. |
| **KNF-02** | **Keandalan (Jaringan Lemah)** | Aplikasi tetap dapat mencatat seluruh transaksi stok, permintaan darurat, dan POD secara penuh ketika perangkat tidak terhubung ke internet (*offline-first*) disertai banner penanda mode luring. |
| **KNF-03** | **Keamanan & Integritas Data** | Jumlah stok barang divalidasi tidak boleh bernilai negatif (`>= 0`), kode permintaan wajib mengikuti pola `REQ-YYYY-NNNN`, dan setiap operasi penghapusan data meminta konfirmasi pengguna. |

---

## 4. Diagram Use Case

```mermaid
flowchart LR
    K(["Koordinator Posko"])
    R(["Relawan Armada"])
    S(["Satgas BPBD"])

    subgraph RELIEF-LOG ["Sistem RELIEF-LOG"]
        UC1(["KF-01: Kelola Stok Posko"])
        UC2(["KF-02: Pindai QR Bongkar Muat"])
        UC3(["KF-03: Ajukan Permintaan Darurat"])
        UC4(["KF-04: Verifikasi Serah Terima POD"])
        UC5(["KF-05: Sinkronisasi Offline-to-Online"])
        UC6(["KF-06: Pantau Peta Sebaran Posko"])
    end

    K --> UC1
    K --> UC2
    K --> UC3
    K --> UC5
    R --> UC2
    R --> UC4
    R --> UC5
    S --> UC1
    S --> UC3
    S --> UC6
    S --> UC5
```

---

## 5. Diagram Aktivitas (Dua Proses Bisnis Utama)

### 5.1. Proses Penerimaan / Penyesuaian Stok via QR Code

```mermaid
flowchart TD
    A([Mulai]) --> B[Buka Halaman Pindai QR]
    B --> C[Pilih Mode: Barang Masuk +1 / Keluar -1]
    C --> D{Kamera Tersedia?}
    D -- Ya --> E[Arahkan Kamera ke QR Barang]
    D -- Tidak --> F[Ketik Kode Barang Manual]
    E --> G[Cari Kode Barang di Sembast]
    F --> G
    G --> H{Barang Ditemukan?}
    H -- Tidak --> I[Tampilkan Pesan Tidak Ditemukan]
    H -- Ya --> J[Perbarui Jumlah Stok & Set tersinkron = false]
    J --> K[Tampilkan Status Stok Terbaru]
    I --> L([Selesai])
    K --> L
```

### 5.2. Proses Pengiriman & Verifikasi Serah Terima (POD)

```mermaid
flowchart TD
    A([Mulai]) --> B[Buka Halaman Serah Terima POD]
    B --> C[Sistem Rekam Koordinat GPS / Fallback Posko]
    C --> D[Isi Manifest, Penerima, & Rincian Barang]
    D --> E[Ambil Foto Bukti via Kamera / Galeri]
    E --> F[Validasi Input Formulir]
    F --> G{Valid?}
    G -- Tidak --> D
    G -- Ya --> H[Simpan ke Store serah_terima Sembast]
    H --> I{Jaringan Tersedia Saat Sinkron?}
    I -- Ya --> J[Kirim ke REST API & Set tersinkron = true]
    I -- Tidak --> K[Tetap Tersimpan Lokal & Tampil Banner Mode Luring]
    J --> L([Selesai])
    K --> L
```

---

## 6. Diagram Kelas (`lib/model/`)

```mermaid
classDiagram
    class Posko {
        +String kodePosko
        +String namaPosko
        +String kecamatan
        +int jumlahPengungsi
        +double latitude
        +double longitude
        +bool isGudangInduk
        +toMap() Map
        +fromMap(Map) Posko
    }

    class StokPosko {
        +int? id
        +String kodeBarang
        +String namaBarang
        +String kategori
        +String satuan
        +String kodePosko
        +int jumlah
        +int ambangMinimum
        +DateTime diperbaruiPada
        +bool tersinkron
        +bool isKritis
        +toMap() Map
        +toJson() Map
        +fromMap(Map) StokPosko
    }

    class PermintaanDarurat {
        +int? id
        +String kodeRequest
        +String kodePosko
        +String namaKebutuhan
        +int jumlahDiminta
        +String prioritas
        +String status
        +String catatan
        +DateTime tanggalBuat
        +bool tersinkron
        +isKodeValid(String) bool
        +toMap() Map
        +toJson() Map
    }

    class SerahTerima {
        +int? id
        +String nomorManifest
        +String kodePosko
        +String penerima
        +String rincianBarang
        +double latitude
        +double longitude
        +String? fotoBuktiBase64
        +DateTime waktuTerima
        +bool tersinkron
        +toMap() Map
        +toJson() Map
    }

    Posko "1" --o "0..*" StokPosko : menyimpan
    Posko "1" --o "0..*" PermintaanDarurat : mengajukan
    Posko "1" --o "0..*" SerahTerima : menerima
```

---

## 7. Struktur Penyimpanan Lokal

### 7.1. Sembast Database (`relief_log.db`)
- **Store `stok_posko`**: `id` (`int?`), `kodeBarang` (`String`), `namaBarang` (`String`), `kategori` (`String`), `satuan` (`String`), `kodePosko` (`String`), `jumlah` (`int`), `ambangMinimum` (`int`), `diperbaruiPada` (`String` ISO-8601), `tersinkron` (`bool`).
- **Store `permintaan`**: `id` (`int?`), `kodeRequest` (`String`), `kodePosko` (`String`), `namaKebutuhan` (`String`), `jumlahDiminta` (`int`), `prioritas` (`String`), `status` (`String`), `catatan` (`String`), `tanggalBuat` (`String` ISO-8601), `tersinkron` (`bool`).
- **Store `serah_terima`**: `id` (`int?`), `nomorManifest` (`String`), `kodePosko` (`String`), `penerima` (`String`), `rincianBarang` (`String`), `latitude` (`double`), `longitude` (`double`), `fotoBuktiBase64` (`String?`), `waktuTerima` (`String` ISO-8601), `tersinkron` (`bool`).

### 7.2. SharedPreferences (`lib/data/preferensi.dart`)
- `posko_aktif` (`String`)
- `nama_petugas` (`String`)
- `peran_petugas` (`String`)
- `mode_gelap` (`bool`)

---

## 8. Daftar Endpoint Layanan Web (`lib/data/sinkronisasi_api.dart`)

Base URL default: `https://jsonplaceholder.typicode.com` (timeout: 6 detik).

| Endpoint | Metode | Kegunaan | Contoh Payload / Respons |
| :--- | :--- | :--- | :--- |
| `/posts/1` | `GET` | Cek keterhubungan server REST API | `{"id": 1, "title": "..."}` (HTTP 200) |
| `/posts` | `POST` | Mengirim rekaman baru (`StokPosko`, `PermintaanDarurat`, `SerahTerima`) | Body JSON model; respons HTTP 201 `{"id": 101}` |
| `/posts/{id}` | `PUT` | Memperbarui data `StokPosko` yang sudah memiliki `id` | Body JSON `StokPosko.toJson()`; respons HTTP 200 |

---

## 9. Diagram Arsitektur Berlapis (Ketergantungan Satu Arah)

```mermaid
flowchart TD
    T["lib/tampilan/ (Pages)"] --> W["lib/widget/ (Reusable UI)"]
    T --> D["lib/data/ (Repositories & Sync API)"]
    T --> L["lib/layanan/ (GPS & Device Services)"]
    W --> M["lib/model/ (Entities & Validation)"]
    D --> M
```

> **Kepatuhan Modul 12:** Arah ketergantungan hanya mengalir satu arah dari lapisan tampilan (`tampilan`/`widget`) menuju lapisan `data`/`layanan` dan `model`, tidak pernah sebaliknya.

---

## 10. Peta Navigasi & Kondisi Layar

```mermaid
flowchart LR
    B["BerandaPage"] --> PP["PilihPoskoPage"]
    B --> SP["StokPoskoPage"]
    SP --> FS["FormStokPage"]
    SP --> QR["PindaiBarangPage"]
    B --> QR
    B --> PM["PermintaanPage"]
    PM --> FP["FormPermintaanPage"]
    B --> ST["SerahTerimaPage"]
    B --> PT["PetaPoskoPage"]
```

### Matriks Kondisi Layar (Normal, Memuat, Kosong, Gagal)
Seluruh layar utama (`BerandaPage`, `StokPoskoPage`, `PermintaanPage`, `SerahTerimaPage`, dan `PetaPoskoPage`) telah menangani:
1. **Kondisi Memuat (`_loading == true`)**: Menampilkan `CircularProgressIndicator`.
2. **Kondisi Kosong (`isEmpty`)**: Menampilkan `StatusTampilan.kosong(...)` dengan ikon dan penjelasan informatif.
3. **Kondisi Gagal (`_errorPesan != null`)**: Menampilkan `StatusTampilan.gagal(...)` lengkap dengan tombol **Coba Lagi**.
4. **Kondisi Normal**: Menampilkan daftar kartu, ringkasan, formulir, atau peta interaktif.
