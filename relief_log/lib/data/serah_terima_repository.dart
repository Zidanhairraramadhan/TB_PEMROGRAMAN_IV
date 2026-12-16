import 'package:sembast/sembast.dart';
import '../model/serah_terima.dart';
import 'database_lokal.dart';

class SerahTerimaRepository {
  final DatabaseLokal _dbLokal;

  SerahTerimaRepository({DatabaseLokal? dbLokal})
      : _dbLokal = dbLokal ?? DatabaseLokal();

  Future<List<SerahTerima>> ambilSemua({String? kodePosko}) async {
    final db = await _dbLokal.database;
    final finder = Finder(
      filter: (kodePosko != null && kodePosko.isNotEmpty)
          ? Filter.equals('kodePosko', kodePosko)
          : null,
      sortOrders: [SortOrder('waktuTerima', false)],
    );

    final snapshots = await _dbLokal.serahTerimaStore.find(db, finder: finder);
    return snapshots
        .map((s) => SerahTerima.fromMap(s.value, id: s.key))
        .toList();
  }

  Future<int> simpan(SerahTerima pod) async {
    final db = await _dbLokal.database;
    final data = pod.copyWith(tersinkron: false).toMap();
    if (pod.id == null) {
      return _dbLokal.serahTerimaStore.add(db, data);
    } else {
      await _dbLokal.serahTerimaStore.record(pod.id!).update(db, data);
      return pod.id!;
    }
  }

  Future<void> hapus(int id) async {
    final db = await _dbLokal.database;
    await _dbLokal.serahTerimaStore.record(id).delete(db);
  }

  Future<List<SerahTerima>> ambilBelumTersinkron() async {
    final db = await _dbLokal.database;
    final snapshots = await _dbLokal.serahTerimaStore.find(
      db,
      finder: Finder(filter: Filter.equals('tersinkron', false)),
    );
    return snapshots
        .map((s) => SerahTerima.fromMap(s.value, id: s.key))
        .toList();
  }

  Future<void> tandaiTersinkron(int id) async {
    final db = await _dbLokal.database;
    await _dbLokal.serahTerimaStore.record(id).update(db, {'tersinkron': true});
  }
}
