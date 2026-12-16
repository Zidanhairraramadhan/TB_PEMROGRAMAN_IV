# Panduan Penggunaan Aplikasi RELIEF-LOG

**RELIEF-LOG** (*Sistem Manajemen Penyaluran Bantuan Logistik Bencana Multi-Posko Berbasis Mobile*) adalah aplikasi Flutter berarsitektur *offline-first* untuk membantu Koordinator Posko, Relawan Armada, dan Satgas Logistik BPBD dalam mengelola distribusi bantuan bencana secara cepat meskipun tanpa koneksi internet.

---

## 1. Persiapan & Menjalankan Aplikasi

### Prasyarat
- Flutter SDK (minimal 3.x) terpasang pada perangkat.
- Perangkat Android (dengan USB Debugging aktif), Emulator Android, atau Google Chrome (untuk mode Web).

### Langkah Menjalankan
1. Buka terminal / PowerShell, lalu masuk ke folder proyek Flutter:
   ```powershell
   cd relief_log
   ```
2. Unduh seluruh dependensi:
   ```powershell
   flutter pub get
   ```
3. Jalankan aplikasi di perangkat/emulator/browser yang tersedia:
   ```powershell
   flutter run
   ```
   *(Opsional)* Untuk menjalankan pengujian unit & widget test:
   ```powershell
   flutter test
   ```

---

## 2. Pengaturan Awal (Identitas Petugas & Posko Aktif)

Saat pertama kali membuka aplikasi, Anda akan berada di halaman **Beranda (`RELIEF-LOG`)**:
1. Ketuk **kartu identitas posko** di bagian atas atau ketuk ikon **Pengaturan Akun** di kanan atas untuk membuka halaman **Identitas & Posko Aktif**.
2. Isi **Nama Petugas / Relawan**.
3. Pilih **Peran Petugas** (`Koordinator Posko`, `Relawan Armada`, atau `Admin BPBD`).
4. Pilih **Posko Aktif** yang sedang Anda kelola (misal: `PSK-CJR-01 — Posko Utama Cianjur Kota`).
5. *(Opsional)* Aktifkan **Mode Gelap** untuk kenyamanan penggunaan di posko pada malam hari.
6. Tekan **Simpan Pengaturan**.

---

## 3. Fitur Utama & Cara Penggunaan

### A. Beranda & Sinkronisasi Offline-First
- **Kartu Ringkasan**: Menampilkan jumlah **Total Stok Posko**, **Item Stok Kritis** (berwarna merah jika ada stok di bawah ambang minimum), dan **Permintaan Aktif**.
- **Banner Sinkronisasi**: Menampilkan jumlah transaksi lokal yang belum terkirim ke server (`Lokal (Belum Sinkron)`).
  - Semua transaksi tetap tersimpan aman di database lokal **Sembast** meskipun tanpa internet.
  - Saat koneksi internet tersedia, tekan tombol **Sinkronkan** untuk mengirim antrean data ke server REST API.

### B. Stok Posko (`Stok Posko`)
1. Ketuk menu **Stok Posko** pada Beranda.
2. Gunakan kolom **Pencarian** untuk mencari barang berdasarkan nama atau kode barang.
3. Gunakan **Chip Kategori** (`Semua`, `Pangan`, `Medis`, `Sandang`, `Hunian/Tenda`, `Air Bersih`) untuk memfilter daftar.
4. Ketuk ikon **Filter Posko** di kanan atas untuk beralih antara stok posko aktif saja atau seluruh posko.
5. Gunakan tombol **`+`** dan **`-`** pada kartu barang untuk memperbarui jumlah stok masuk/keluar secara cepat.
6. Ketuk **Tambah Stok** (tombol kanan bawah) untuk menambah logistik baru, atau ketuk salah satu kartu barang untuk mengubah atau menghapus datanya (ikon tempat sampah di kanan atas).

### C. Pemindai QR Bongkar Muat (`Pindai QR`)
1. Ketuk menu **Pindai QR** dari Beranda atau ikon QR di halaman Stok Posko.
2. Pilih mode operasi di bagian atas:
   - **Barang Masuk (`+1`)**: Menambah stok otomatis saat barang tiba.
   - **Barang Keluar (`-1`)**: Mengurangi stok otomatis saat barang disalurkan.
3. Arahkan kamera ke QR Code barang (contoh kode bawaan: `LOG-BERAS-01`, `LOG-AIR-01`, `LOG-MEDIS-01`).
4. Jika kamera tidak tersedia, masukkan kode barang pada kolom **Input Manual Kode QR** lalu tekan **Proses**.

### D. Permintaan Darurat (`Permintaan Darurat`)
1. Ketuk menu **Permintaan Darurat** di Beranda.
2. Gunakan tab **`Semua`**, **`Kritis`**, **`Menunggu`**, dan **`Selesai`** untuk memantau status kebutuhan posko.
3. Ketuk tombol **Ajukan Kebutuhan** untuk membuat permintaan baru:
   - Masukkan **Kode Permintaan** dengan format `REQ-YYYY-NNNN` (terisi otomatis, dapat disesuaikan).
   - Isi **Jenis Kebutuhan Mendesak**, **Jumlah Diminta**, **Tingkat Prioritas** (`Kritis`, `Tinggi`, `Normal`), dan **Catatan Kondisi Lapangan**.
   - Tekan **Kirim Permintaan**.
4. Pada kartu permintaan yang belum selesai, gunakan tombol **Update Status** untuk mengubah status ke `Menunggu`, `Dikirim`, atau `Selesai`, atau ketuk ikon **Hapus** untuk membatalkan permintaan.

### E. Verifikasi Serah Terima / Digital POD (`Serah Terima (POD)`)
1. Ketuk menu **Serah Terima (POD)** di Beranda.
2. Isi **Nomor Manifest Pengiriman**, **Nama Koordinator Penerima**, dan **Rincian Barang & Jumlah Riil**.
3. Koordinat **GPS** direkam otomatis (tekan ikon *refresh* untuk memperbarui titik GPS; jika GPS nonaktif, sistem memakai titik koordinat posko sebagai cadangan).
4. Ambil foto bukti serah terima melalui **Ambil Foto** (Kamera) atau **Dari Galeri**.
5. Tekan **Simpan Bukti Serah Terima**. Riwayat serah terima akan muncul di bagian bawah halaman (ketuk item yang memiliki foto untuk melihat pratinjau ukuran penuh).

### F. Peta Sebaran Posko (`Peta Posko`)
1. Ketuk menu **Peta Posko** di Beranda untuk melihat peta interaktif berbasis **OpenStreetMap**.
2. Arti warna pin pada peta:
   - **Biru Tua (Gudang)**: Gudang Induk BPBD.
   - **Hijau**: Posko dalam kondisi stok aman.
   - **Merah**: Posko membutuhkan bantuan kritis (ada stok di bawah ambang minimum).
   - **Oranye (Truk)**: Titik lokasi riwayat Serah Terima (POD).
3. Ketuk pin posko pada peta untuk melihat detail nama posko, kecamatan, jumlah pengungsi, jarak dari Gudang Induk (km), dan status stoknya.
