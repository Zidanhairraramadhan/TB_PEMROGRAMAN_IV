import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Preferensi extends ChangeNotifier {
  static const String keyPoskoAktif = 'posko_aktif';
  static const String keyNamaPetugas = 'nama_petugas';
  static const String keyPeranPetugas = 'peran_petugas';
  static const String keyModeGelap = 'mode_gelap';

  static const List<String> daftarPeran = [
    'Koordinator Posko',
    'Relawan Armada',
    'Admin BPBD',
  ];

  /// Apakah peran diizinkan menambah, mengedit, atau menghapus master stok manual.
  static bool dapatKelolaMasterStok(String peran) =>
      peran == 'Koordinator Posko' || peran == 'Admin BPBD';

  /// Apakah peran diizinkan mengajukan permintaan kebutuhan darurat baru.
  static bool dapatAjukanPermintaan(String peran) =>
      peran == 'Koordinator Posko' || peran == 'Admin BPBD';

  /// Apakah peran diizinkan menghapus permintaan atau riwayat POD.
  static bool dapatHapusData(String peran) =>
      peran == 'Koordinator Posko' || peran == 'Admin BPBD';

  /// Daftar status permintaan yang dapat dipilih oleh peran terkait.
  static List<String> statusPermintaanDiizinkan(String peran) {
    switch (peran) {
      case 'Admin BPBD':
        return const ['Menunggu', 'Dikirim', 'Selesai'];
      case 'Relawan Armada':
        return const ['Dikirim', 'Selesai'];
      case 'Koordinator Posko':
      default:
        return const ['Menunggu', 'Selesai'];
    }
  }

  /// Ringkasan fokus tugas sesuai aktor pada Use Case Diagram.
  static String deskripsiTugasPeran(String peran) {
    switch (peran) {
      case 'Relawan Armada':
        return 'Fokus Armada: Pindai QR bongkar muat, pengantaran, & verifikasi Serah Terima (POD).';
      case 'Admin BPBD':
        return 'Fokus Satgas BPBD: Pantau seluruh posko di peta, tindak lanjuti permintaan, & sinkronisasi.';
      case 'Koordinator Posko':
      default:
        return 'Fokus Posko: Kelola inventaris stok posko, pindai QR, & ajukan permintaan darurat.';
    }
  }

  /// Menentukan apakah suatu menu merupakan modul prioritas bagi peran aktif.
  static bool isMenuUtamaPeran(String peran, String judulMenu) {
    switch (peran) {
      case 'Relawan Armada':
        return judulMenu == 'Pindai QR' ||
            judulMenu == 'Serah Terima (POD)' ||
            judulMenu == 'Peta Posko';
      case 'Admin BPBD':
        return judulMenu == 'Stok Posko' ||
            judulMenu == 'Permintaan Darurat' ||
            judulMenu == 'Peta Posko';
      case 'Koordinator Posko':
      default:
        return judulMenu == 'Stok Posko' ||
            judulMenu == 'Pindai QR' ||
            judulMenu == 'Permintaan Darurat';
    }
  }

  String _poskoAktif = 'PSK-CJR-01';
  String _namaPetugas = 'Zidan Hairra Ramadhan';
  String _peranPetugas = 'Koordinator Posko';
  bool _modeGelap = false;

  String get poskoAktif => _poskoAktif;
  String get namaPetugas => _namaPetugas;
  String get peranPetugas => _peranPetugas;
  bool get modeGelap => _modeGelap;

  Future<void> muat() async {
    final prefs = await SharedPreferences.getInstance();
    _poskoAktif = prefs.getString(keyPoskoAktif) ?? 'PSK-CJR-01';
    _namaPetugas = prefs.getString(keyNamaPetugas) ?? 'Zidan Hairra Ramadhan';
    _peranPetugas = prefs.getString(keyPeranPetugas) ?? 'Koordinator Posko';
    _modeGelap = prefs.getBool(keyModeGelap) ?? false;
    notifyListeners();
  }

  Future<void> simpanIdentitas({
    required String poskoAktif,
    required String namaPetugas,
    required String peranPetugas,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    _poskoAktif = poskoAktif;
    _namaPetugas = namaPetugas;
    _peranPetugas = peranPetugas;
    await prefs.setString(keyPoskoAktif, poskoAktif);
    await prefs.setString(keyNamaPetugas, namaPetugas);
    await prefs.setString(keyPeranPetugas, peranPetugas);
    notifyListeners();
  }

  Future<void> setModeGelap(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    _modeGelap = value;
    await prefs.setBool(keyModeGelap, value);
    notifyListeners();
  }
}
