import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:sembast_web/sembast_web.dart';

class DatabaseLokal {
  static final DatabaseLokal _instance = DatabaseLokal._internal();
  factory DatabaseLokal() => _instance;
  DatabaseLokal._internal();

  static const String _dbName = 'relief_log.db';

  Database? _database;
  bool _isSeeded = false;

  final StoreRef<int, Map<String, Object?>> stokStore =
      intMapStoreFactory.store('stok_posko');
  final StoreRef<int, Map<String, Object?>> permintaanStore =
      intMapStoreFactory.store('permintaan');
  final StoreRef<int, Map<String, Object?>> serahTerimaStore =
      intMapStoreFactory.store('serah_terima');

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _bukaDatabase();
    if (!_isSeeded) {
      await _isiDataAwalJikaKosong(_database!);
      _isSeeded = true;
    }
    return _database!;
  }

  /// Digunakan oleh unit/widget test untuk menyuntikkan database in-memory.
  Future<void> gunakanDatabaseTest({bool seed = true}) async {
    await _database?.close();
    _database = await databaseFactoryMemory.openDatabase(
      'test_${DateTime.now().microsecondsSinceEpoch}.db',
    );
    _isSeeded = !seed;
    if (seed) {
      await _isiDataAwalJikaKosong(_database!);
      _isSeeded = true;
    }
  }

  Future<Database> _bukaDatabase() async {
    if (kIsWeb) {
      return databaseFactoryWeb.openDatabase(_dbName);
    }
    final dir = await getApplicationDocumentsDirectory();
    await dir.create(recursive: true);
    final dbPath = '${dir.path}/$_dbName';
    return databaseFactoryIo.openDatabase(dbPath);
  }

  Future<void> _isiDataAwalJikaKosong(Database db) async {
    final stokCount = await stokStore.count(db);
    if (stokCount == 0) {
      final now = DateTime.now();
      final sampleStok = [
        {
          'kodeBarang': 'LOG-BERAS-01',
          'namaBarang': 'Beras Premium 5 kg',
          'kategori': 'Pangan',
          'satuan': 'karung',
          'kodePosko': 'PSK-CJR-01',
          'jumlah': 45,
          'ambangMinimum': 15,
          'diperbaruiPada': now.toIso8601String(),
          'tersinkron': true,
        },
        {
          'kodeBarang': 'LOG-AIR-01',
          'namaBarang': 'Air Mineral Galon & Dus',
          'kategori': 'Air Bersih',
          'satuan': 'dus',
          'kodePosko': 'PSK-CJR-01',
          'jumlah': 8,
          'ambangMinimum': 12,
          'diperbaruiPada': now.toIso8601String(),
          'tersinkron': false,
        },
        {
          'kodeBarang': 'LOG-MEDIS-01',
          'namaBarang': 'Kotak P3K & Obat Dasar',
          'kategori': 'Medis',
          'satuan': 'paket',
          'kodePosko': 'PSK-CJR-01',
          'jumlah': 5,
          'ambangMinimum': 10,
          'diperbaruiPada': now.toIso8601String(),
          'tersinkron': true,
        },
        {
          'kodeBarang': 'LOG-SELIMUT-01',
          'namaBarang': 'Selimut Tebal Darurat',
          'kategori': 'Sandang',
          'satuan': 'buah',
          'kodePosko': 'PSK-CUG-02',
          'jumlah': 12,
          'ambangMinimum': 20,
          'diperbaruiPada': now.toIso8601String(),
          'tersinkron': false,
        },
        {
          'kodeBarang': 'LOG-TENDA-01',
          'namaBarang': 'Tenda Pengungsian Keluarga',
          'kategori': 'Hunian/Tenda',
          'satuan': 'unit',
          'kodePosko': 'PSK-WRS-03',
          'jumlah': 14,
          'ambangMinimum': 5,
          'diperbaruiPada': now.toIso8601String(),
          'tersinkron': true,
        },
      ];
      for (final item in sampleStok) {
        await stokStore.add(db, item);
      }
    }

    final reqCount = await permintaanStore.count(db);
    if (reqCount == 0) {
      final now = DateTime.now();
      final sampleReq = [
        {
          'kodeRequest': 'REQ-2026-0001',
          'kodePosko': 'PSK-CJR-01',
          'namaKebutuhan': 'Susu Bayi & Popok',
          'jumlahDiminta': 30,
          'prioritas': 'Kritis',
          'status': 'Menunggu',
          'catatan': 'Terdapat 18 balita di tenda B yang membutuhkan segera.',
          'tanggalBuat': now.subtract(const Duration(hours: 3)).toIso8601String(),
          'tersinkron': false,
        },
        {
          'kodeRequest': 'REQ-2026-0002',
          'kodePosko': 'PSK-CUG-02',
          'namaKebutuhan': 'Selimut Tebal & Matras',
          'jumlahDiminta': 50,
          'prioritas': 'Tinggi',
          'status': 'Dikirim',
          'catatan': 'Armada BPBD sedang dalam perjalanan.',
          'tanggalBuat': now.subtract(const Duration(hours: 8)).toIso8601String(),
          'tersinkron': true,
        },
        {
          'kodeRequest': 'REQ-2026-0003',
          'kodePosko': 'PSK-WRS-03',
          'namaKebutuhan': 'Air Bersih Tangki 5000L',
          'jumlahDiminta': 2,
          'prioritas': 'Normal',
          'status': 'Selesai',
          'catatan': 'Sudah diterima oleh koordinator posko.',
          'tanggalBuat': now.subtract(const Duration(days: 1)).toIso8601String(),
          'tersinkron': true,
        },
      ];
      for (final item in sampleReq) {
        await permintaanStore.add(db, item);
      }
    }

    final podCount = await serahTerimaStore.count(db);
    if (podCount == 0) {
      final now = DateTime.now();
      await serahTerimaStore.add(db, {
        'nomorManifest': 'MNF-2026-0101',
        'kodePosko': 'PSK-WRS-03',
        'penerima': 'Budi Santoso (Koordinator)',
        'rincianBarang': '20 karung Beras 5 kg, 15 dus Air Mineral',
        'latitude': -6.8510,
        'longitude': 107.1015,
        'fotoBuktiBase64': null,
        'waktuTerima': now.subtract(const Duration(hours: 5)).toIso8601String(),
        'tersinkron': true,
      });
    }
  }
}
