import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:relief_log/data/database_lokal.dart';
import 'package:relief_log/data/permintaan_repository.dart';
import 'package:relief_log/data/preferensi.dart';
import 'package:relief_log/data/serah_terima_repository.dart';
import 'package:relief_log/data/sinkronisasi_api.dart';
import 'package:relief_log/data/stok_repository.dart';
import 'package:relief_log/model/permintaan_darurat.dart';
import 'package:relief_log/model/posko.dart';
import 'package:relief_log/model/serah_terima.dart';
import 'package:relief_log/model/stok_posko.dart';

void main() {
  group('Model Data RELIEF-LOG', () {
    test('Posko toMap dan fromMap konsisten', () {
      const posko = Posko(
        kodePosko: 'PSK-CJR-01',
        namaPosko: 'Posko Utama Cianjur Kota',
        kecamatan: 'Cianjur',
        jumlahPengungsi: 340,
        latitude: -6.8224,
        longitude: 107.1396,
      );

      final restored = Posko.fromMap(posko.toMap());
      expect(restored.kodePosko, 'PSK-CJR-01');
      expect(restored.jumlahPengungsi, 340);
      expect(restored.latitude, -6.8224);
    });

    test('StokPosko deteksi isKritis dan serialisasi toMap/fromMap/toJson', () {
      final stokKritis = StokPosko(
        id: 1,
        kodeBarang: 'LOG-AIR-01',
        namaBarang: 'Air Mineral',
        kategori: 'Air Bersih',
        satuan: 'dus',
        kodePosko: 'PSK-CJR-01',
        jumlah: 8,
        ambangMinimum: 12,
        tersinkron: false,
      );

      expect(stokKritis.isKritis, isTrue);
      final json = stokKritis.toJson();
      expect(json['id'], 1);
      expect(json['tersinkron'], isFalse);

      final restored = StokPosko.fromMap(stokKritis.toMap(), id: 1);
      expect(restored.kodeBarang, 'LOG-AIR-01');
      expect(restored.jumlah, 8);
      expect(restored.isKritis, isTrue);
    });

    test('PermintaanDarurat validasi format kode REQ-YYYY-NNNN', () {
      expect(PermintaanDarurat.isKodeValid('REQ-2026-0001'), isTrue);
      expect(PermintaanDarurat.isKodeValid('REQ-26-01'), isFalse);
      expect(PermintaanDarurat.isKodeValid('INVALID'), isFalse);

      final req = PermintaanDarurat(
        kodeRequest: 'REQ-2026-0001',
        kodePosko: 'PSK-CJR-01',
        namaKebutuhan: 'Susu Bayi & Popok',
        jumlahDiminta: 30,
        prioritas: 'Kritis',
      );
      final restored = PermintaanDarurat.fromMap(req.toMap());
      expect(restored.namaKebutuhan, 'Susu Bayi & Popok');
      expect(restored.prioritas, 'Kritis');
    });

    test('SerahTerima validasi manifest MNF-YYYY-NNNN, toMap, dan fromMap', () {
      expect(SerahTerima.isManifestValid('MNF-2026-0011'), isTrue);
      expect(SerahTerima.isManifestValid('mnf-2026-9999'), isTrue);
      expect(SerahTerima.isManifestValid('MNF-26-11'), isFalse);
      expect(SerahTerima.isManifestValid('INVALID'), isFalse);

      final pod = SerahTerima(
        nomorManifest: 'MNF-2026-0011',
        kodePosko: 'PSK-CJR-01',
        penerima: 'Koordinator Lapangan',
        rincianBarang: '10 karung Beras',
        latitude: -6.8224,
        longitude: 107.1396,
        fotoBuktiBase64: 'YWJj',
        kodeRequest: 'REQ-2026-0001',
      );

      final restored = SerahTerima.fromMap(pod.toMap());
      expect(restored.nomorManifest, 'MNF-2026-0011');
      expect(restored.fotoBuktiBase64, 'YWJj');
      expect(restored.kodeRequest, 'REQ-2026-0001');
    });

    test('Preferensi matriks hak akses sesuai peran aktor', () {
      expect(Preferensi.dapatKelolaMasterStok('Koordinator Posko'), isTrue);
      expect(Preferensi.dapatKelolaMasterStok('Relawan Armada'), isFalse);
      expect(Preferensi.dapatKelolaMasterStok('Admin BPBD'), isTrue);

      expect(Preferensi.dapatAjukanPermintaan('Relawan Armada'), isFalse);
      expect(Preferensi.dapatHapusData('Relawan Armada'), isFalse);
      expect(
        Preferensi.statusPermintaanDiizinkan('Relawan Armada'),
        ['Dikirim', 'Selesai'],
      );
      expect(
        Preferensi.statusPermintaanDiizinkan('Admin BPBD'),
        ['Menunggu', 'Dikirim', 'Selesai'],
      );
    });
  });

  group('Repositori Offline-First & SinkronisasiApi', () {
    test('StokRepository CRUD, pencarian RegExp, hapus, dan +/- jumlah', () async {
      final dbLokal = DatabaseLokal();
      await dbLokal.gunakanDatabaseTest(seed: false);
      final repo = StokRepository(dbLokal: dbLokal);

      final id = await repo.simpan(
        StokPosko(
          kodeBarang: 'LOG-BERAS-99',
          namaBarang: 'Beras Organik 5 kg',
          kategori: 'Pangan',
          satuan: 'karung',
          kodePosko: 'PSK-CJR-01',
          jumlah: 1,
          ambangMinimum: 5,
        ),
      );

      final hasilCari = await repo.ambilSemua(kataKunci: 'organik');
      expect(hasilCari.length, 1);
      expect(hasilCari.first.tersinkron, isFalse);

      final setelahKurang = await repo.ubahJumlah(id, -5);
      expect(setelahKurang?.jumlah, 0);

      final setelahTambah = await repo.ubahJumlah(id, 10);
      expect(setelahTambah?.jumlah, 10);

      await repo.hapus(id);
      expect(await repo.ambilSemua(), isEmpty);
    });

    test('PermintaanRepository & SerahTerimaRepository CRUD', () async {
      final dbLokal = DatabaseLokal();
      await dbLokal.gunakanDatabaseTest(seed: false);
      final reqRepo = PermintaanRepository(dbLokal: dbLokal);
      final podRepo = SerahTerimaRepository(dbLokal: dbLokal);

      final reqId = await reqRepo.simpan(
        PermintaanDarurat(
          kodeRequest: 'REQ-2026-0999',
          kodePosko: 'PSK-CJR-01',
          namaKebutuhan: 'Tenda Darurat',
          jumlahDiminta: 5,
          prioritas: 'Kritis',
        ),
      );
      await reqRepo.ubahStatus(reqId, 'Dikirim');
      final listReq = await reqRepo.ambilSemua();
      expect(listReq.first.status, 'Dikirim');

      await reqRepo.hapus(reqId);
      expect(await reqRepo.ambilSemua(), isEmpty);

      final podId = await podRepo.simpan(
        SerahTerima(
          nomorManifest: 'MNF-2026-0777',
          kodePosko: 'PSK-CJR-01',
          penerima: 'Budi',
          rincianBarang: '5 Tenda',
          latitude: -6.82,
          longitude: 107.13,
        ),
      );
      await podRepo.simpan(
        SerahTerima(
          nomorManifest: 'MNF-2026-0778',
          kodePosko: 'PSK-WRS-03',
          penerima: 'Siti',
          rincianBarang: '10 Selimut',
          latitude: -6.85,
          longitude: 107.10,
        ),
      );
      final listPodCjr = await podRepo.ambilSemua(kodePosko: 'PSK-CJR-01');
      expect(listPodCjr.length, 1);
      expect(listPodCjr.first.tersinkron, isFalse);

      await podRepo.hapus(podId);
      expect(await podRepo.ambilSemua(kodePosko: 'PSK-CJR-01'), isEmpty);
    });

    test('SinkronisasiApi membedakan POST (baru) vs PUT (update) dan fallback',
        () async {
      final dbLokal = DatabaseLokal();
      await dbLokal.gunakanDatabaseTest(seed: false);
      final stokRepo = StokRepository(dbLokal: dbLokal);
      final reqRepo = PermintaanRepository(dbLokal: dbLokal);
      final podRepo = SerahTerimaRepository(dbLokal: dbLokal);

      final idStok = await stokRepo.simpan(
        StokPosko(
          kodeBarang: 'LOG-BARU-01',
          namaBarang: 'Matras Lipat',
          kategori: 'Hunian/Tenda',
          satuan: 'buah',
          kodePosko: 'PSK-CJR-01',
          jumlah: 12,
          ambangMinimum: 4,
        ),
      );

      final metodeTercatat = <String>[];
      final client = MockClient((request) async {
        metodeTercatat.add(request.method);
        return http.Response(jsonEncode({'id': 1}), 200);
      });

      final api = SinkronisasiApi(
        client: client,
        stokRepo: stokRepo,
        permintaanRepo: reqRepo,
        serahTerimaRepo: podRepo,
      );

      // Sinkronisasi pertama untuk rekaman baru menggunakan POST
      await api.sinkronkanSemua();
      expect(metodeTercatat, ['POST']);

      // Setelah stok diubah, rekaman sudah pernah sinkron -> gunakan PUT
      metodeTercatat.clear();
      await stokRepo.ubahJumlah(idStok, 3);
      await api.sinkronkanSemua();
      expect(metodeTercatat, ['PUT']);

      // Jika PUT ke server mock gagal 500 (misal ID > 100), otomatis fallback ke POST
      metodeTercatat.clear();
      await stokRepo.ubahJumlah(idStok, -1);
      final fallbackClient = MockClient((request) async {
        metodeTercatat.add(request.method);
        if (request.method == 'PUT') {
          return http.Response('Server Error', 500);
        }
        return http.Response(jsonEncode({'id': 101}), 201);
      });
      final apiFallback = SinkronisasiApi(
        client: fallbackClient,
        stokRepo: stokRepo,
        permintaanRepo: reqRepo,
        serahTerimaRepo: podRepo,
      );
      final hasilFallback = await apiFallback.sinkronkanSemua();
      expect(hasilFallback.berhasil, isTrue);
      expect(metodeTercatat, ['PUT', 'POST']);
    });

    test('SinkronisasiApi berhasil saat daring dan modeLuring saat gagal', () async {
      final dbLokal = DatabaseLokal();
      await dbLokal.gunakanDatabaseTest(seed: false);
      final stokRepo = StokRepository(dbLokal: dbLokal);
      final reqRepo = PermintaanRepository(dbLokal: dbLokal);
      final podRepo = SerahTerimaRepository(dbLokal: dbLokal);

      await stokRepo.simpan(
        StokPosko(
          kodeBarang: 'LOG-01',
          namaBarang: 'Beras',
          kategori: 'Pangan',
          satuan: 'karung',
          kodePosko: 'PSK-CJR-01',
          jumlah: 10,
          ambangMinimum: 2,
        ),
      );

      final offlineClient = MockClient(
        (_) async => throw Exception('No network'),
      );
      final apiOffline = SinkronisasiApi(
        client: offlineClient,
        stokRepo: stokRepo,
        permintaanRepo: reqRepo,
        serahTerimaRepo: podRepo,
      );

      final hasilOffline = await apiOffline.sinkronkanSemua();
      expect(hasilOffline.berhasil, isFalse);
      expect(hasilOffline.modeLuring, isTrue);
      expect(hasilOffline.sisaBelumSinkron, 1);

      final onlineClient = MockClient(
        (_) async => http.Response(jsonEncode({'id': 1}), 200),
      );
      final apiOnline = SinkronisasiApi(
        client: onlineClient,
        stokRepo: stokRepo,
        permintaanRepo: reqRepo,
        serahTerimaRepo: podRepo,
      );

      final hasilOnline = await apiOnline.sinkronkanSemua();
      expect(hasilOnline.berhasil, isTrue);
      expect(hasilOnline.modeLuring, isFalse);
      expect(hasilOnline.sisaBelumSinkron, 0);
    });
  });
}
