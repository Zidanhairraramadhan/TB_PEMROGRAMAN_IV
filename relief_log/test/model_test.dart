import 'package:flutter_test/flutter_test.dart';
import 'package:relief_log/data/database_lokal.dart';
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

    test('SerahTerima toMap dan fromMap menyimpan koordinat & fotoBase64', () {
      final pod = SerahTerima(
        nomorManifest: 'MNF-2026-0011',
        kodePosko: 'PSK-CJR-01',
        penerima: 'Koordinator Lapangan',
        rincianBarang: '10 karung Beras',
        latitude: -6.8224,
        longitude: 107.1396,
        fotoBuktiBase64: 'YWJj',
      );

      final restored = SerahTerima.fromMap(pod.toMap());
      expect(restored.nomorManifest, 'MNF-2026-0011');
      expect(restored.fotoBuktiBase64, 'YWJj');
    });
  });

  group('StokRepository Offline-First (Sembast)', () {
    test('CRUD stok, pencarian RegExp, dan +/- jumlah tidak negatif', () async {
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
    });
  });
}
