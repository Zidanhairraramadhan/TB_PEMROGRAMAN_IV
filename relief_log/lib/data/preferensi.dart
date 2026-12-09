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
