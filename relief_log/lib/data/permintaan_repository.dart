import 'package:sembast/sembast.dart';
import '../model/permintaan_darurat.dart';
import 'database_lokal.dart';

class PermintaanRepository {
  final DatabaseLokal _dbLokal;

  PermintaanRepository({DatabaseLokal? dbLokal})
      : _dbLokal = dbLokal ?? DatabaseLokal();

  Future<List<PermintaanDarurat>> ambilSemua({
    String? kodePosko,
    String? filterTab,
  }) async {
    final db = await _dbLokal.database;
    final filters = <Filter>[];

    if (kodePosko != null && kodePosko.isNotEmpty) {
      filters.add(Filter.equals('kodePosko', kodePosko));
    }

    if (filterTab == 'Kritis') {
      filters.add(Filter.equals('prioritas', 'Kritis'));
    } else if (filterTab == 'Menunggu') {
      filters.add(Filter.equals('status', 'Menunggu'));
    } else if (filterTab == 'Selesai') {
      filters.add(Filter.equals('status', 'Selesai'));
    }

    final finder = Finder(
      filter: filters.isEmpty ? null : Filter.and(filters),
      sortOrders: [SortOrder('tanggalBuat', false)],
    );

    final snapshots = await _dbLokal.permintaanStore.find(db, finder: finder);
    return snapshots
        .map((s) => PermintaanDarurat.fromMap(s.value, id: s.key))
        .toList();
  }

  Future<int> simpan(PermintaanDarurat permintaan) async {
    final db = await _dbLokal.database;
    final data = permintaan.copyWith(tersinkron: false).toMap();
    if (permintaan.id == null) {
      return _dbLokal.permintaanStore.add(db, data);
    } else {
      await _dbLokal.permintaanStore.record(permintaan.id!).update(db, data);
      return permintaan.id!;
    }
  }

  Future<void> ubahStatus(int id, String statusBaru) async {
    final db = await _dbLokal.database;
    await _dbLokal.permintaanStore.record(id).update(db, {
      'status': statusBaru,
      'tersinkron': false,
    });
  }

  Future<void> hapus(int id) async {
    final db = await _dbLokal.database;
    await _dbLokal.permintaanStore.record(id).delete(db);
  }

  Future<List<PermintaanDarurat>> ambilBelumTersinkron() async {
    final db = await _dbLokal.database;
    final snapshots = await _dbLokal.permintaanStore.find(
      db,
      finder: Finder(filter: Filter.equals('tersinkron', false)),
    );
    return snapshots
        .map((s) => PermintaanDarurat.fromMap(s.value, id: s.key))
        .toList();
  }

  Future<void> tandaiTersinkron(int id) async {
    final db = await _dbLokal.database;
    await _dbLokal.permintaanStore.record(id).update(db, {'tersinkron': true});
  }
}
