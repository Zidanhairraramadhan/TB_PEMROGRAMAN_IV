import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'permintaan_repository.dart';
import 'serah_terima_repository.dart';
import 'stok_repository.dart';

class HasilSinkronisasi {
  final bool berhasil;
  final bool modeLuring;
  final int jumlahTerkirim;
  final int sisaBelumSinkron;
  final String pesan;

  const HasilSinkronisasi({
    required this.berhasil,
    this.modeLuring = false,
    required this.jumlahTerkirim,
    required this.sisaBelumSinkron,
    required this.pesan,
  });
}

class SinkronisasiApi {
  static const String defaultBaseUrl = 'https://jsonplaceholder.typicode.com';
  static const Duration defaultTimeout = Duration(seconds: 6);

  final String baseUrl;
  final http.Client _client;
  final StokRepository _stokRepo;
  final PermintaanRepository _permintaanRepo;
  final SerahTerimaRepository _serahTerimaRepo;

  SinkronisasiApi({
    this.baseUrl = defaultBaseUrl,
    http.Client? client,
    StokRepository? stokRepo,
    PermintaanRepository? permintaanRepo,
    SerahTerimaRepository? serahTerimaRepo,
  })  : _client = client ?? http.Client(),
        _stokRepo = stokRepo ?? StokRepository(),
        _permintaanRepo = permintaanRepo ?? PermintaanRepository(),
        _serahTerimaRepo = serahTerimaRepo ?? SerahTerimaRepository();

  Future<int> hitungBelumTersinkron() async {
    final stok = await _stokRepo.ambilBelumTersinkron();
    final req = await _permintaanRepo.ambilBelumTersinkron();
    final pod = await _serahTerimaRepo.ambilBelumTersinkron();
    return stok.length + req.length + pod.length;
  }

  /// Memeriksa status keterhubungan ke server REST API (GET).
  Future<bool> cekKoneksiServer() async {
    try {
      final uri = Uri.parse('$baseUrl/posts/1');
      final response = await _client.get(uri).timeout(defaultTimeout);
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<HasilSinkronisasi> sinkronkanSemua() async {
    final stokPending = await _stokRepo.ambilBelumTersinkron();
    final reqPending = await _permintaanRepo.ambilBelumTersinkron();
    final podPending = await _serahTerimaRepo.ambilBelumTersinkron();

    final totalPending =
        stokPending.length + reqPending.length + podPending.length;
    if (totalPending == 0) {
      final online = await cekKoneksiServer();
      return HasilSinkronisasi(
        berhasil: online,
        modeLuring: !online,
        jumlahTerkirim: 0,
        sisaBelumSinkron: 0,
        pesan: online
            ? 'Semua data lokal sudah tersinkron dengan server.'
            : 'Mode Luring aktif: server tidak terjangkau, memakai data lokal.',
      );
    }

    int terkirim = 0;

    try {
      for (final item in stokPending) {
        final ok = (item.pernahSinkron && item.id != null)
            ? await _kirimPutAtauFallbackPost(item.id!, item.toJson())
            : await _kirimPost('/posts', item.toJson());
        if (ok && item.id != null) {
          await _stokRepo.tandaiTersinkron(item.id!);
          terkirim++;
        }
      }

      for (final item in reqPending) {
        final ok = await _kirimPost('/posts', item.toJson());
        if (ok && item.id != null) {
          await _permintaanRepo.tandaiTersinkron(item.id!);
          terkirim++;
        }
      }

      for (final item in podPending) {
        final ok = await _kirimPost('/posts', item.toJson());
        if (ok && item.id != null) {
          await _serahTerimaRepo.tandaiTersinkron(item.id!);
          terkirim++;
        }
      }

      final sisa = await hitungBelumTersinkron();
      return HasilSinkronisasi(
        berhasil: sisa == 0,
        modeLuring: false,
        jumlahTerkirim: terkirim,
        sisaBelumSinkron: sisa,
        pesan: sisa == 0
            ? 'Sinkronisasi berhasil: $terkirim data terkirim ke server.'
            : 'Sebagian data terkirim ($terkirim). Sisa $sisa menunggu jaringan.',
      );
    } on TimeoutException {
      final sisa = await hitungBelumTersinkron();
      return HasilSinkronisasi(
        berhasil: false,
        modeLuring: true,
        jumlahTerkirim: terkirim,
        sisaBelumSinkron: sisa,
        pesan: 'Koneksi habis waktu (Mode Luring). Data tetap aman di Sembast.',
      );
    } catch (_) {
      final sisa = await hitungBelumTersinkron();
      return HasilSinkronisasi(
        berhasil: false,
        modeLuring: true,
        jumlahTerkirim: terkirim,
        sisaBelumSinkron: sisa,
        pesan:
            'Mode Luring aktif: gagal terhubung ke server. Data tersimpan lokal.',
      );
    }
  }

  Future<bool> _kirimPost(String endpoint, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final response = await _client
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(defaultTimeout);
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  /// Mengirim pembaruan (`PUT`) untuk stok yang sudah pernah tersinkron.
  /// Jika server mock mengembalikan 404/500 untuk ID lokal > 100, otomatis
  /// beralih ke `POST /posts` agar antrean lokal tidak macet.
  Future<bool> _kirimPutAtauFallbackPost(
    int id,
    Map<String, dynamic> body,
  ) async {
    final uri = Uri.parse('$baseUrl/posts/$id');
    final response = await _client
        .put(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(defaultTimeout);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return true;
    }
    if (response.statusCode == 404 || response.statusCode == 500) {
      return _kirimPost('/posts', body);
    }
    return false;
  }
}
