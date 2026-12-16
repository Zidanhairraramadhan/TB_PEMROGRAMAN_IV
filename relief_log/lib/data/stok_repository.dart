import 'package:sembast/sembast.dart';
import '../model/stok_posko.dart';
import 'database_lokal.dart';

class StokRepository {
  final DatabaseLokal _dbLokal;

  StokRepository({DatabaseLokal? dbLokal})
      : _dbLokal = dbLokal ?? DatabaseLokal();

  Future<List<StokPosko>> ambilSemua({
    String? kodePosko,
    String? kategori,
    String? kataKunci,
  }) async {
    final db = await _dbLokal.database;
    final filters = <Filter>[];

    if (kodePosko != null && kodePosko.isNotEmpty) {
      filters.add(Filter.equals('kodePosko', kodePosko));
    }
    if (kategori != null && kategori.isNotEmpty && kategori != 'Semua') {
      filters.add(Filter.equals('kategori', kategori));
    }
    if (kataKunci != null && kataKunci.trim().isNotEmpty) {
      final regex = RegExp(RegExp.escape(kataKunci.trim()), caseSensitive: false);
      filters.add(
        Filter.or([
          Filter.matchesRegExp('namaBarang', regex),
          Filter.matchesRegExp('kodeBarang', regex),
        ]),
      );
    }

    final finder = Finder(
      filter: filters.isEmpty ? null : Filter.and(filters),
      sortOrders: [SortOrder('namaBarang')],
    );

    final snapshots = await _dbLokal.stokStore.find(db, finder: finder);
    return snapshots
        .map((s) => StokPosko.fromMap(s.value, id: s.key))
        .toList();
  }

  Future<StokPosko?> cariByKodeBarang(
    String kodeBarang, {
    String? kodePosko,
  }) async {
    final bersih = kodeBarang.trim();
    if (bersih.isEmpty) return null;
    final db = await _dbLokal.database;
    final regex = RegExp('^${RegExp.escape(bersih)}\$', caseSensitive: false);
    final filters = <Filter>[
      Filter.matchesRegExp('kodeBarang', regex),
    ];
    if (kodePosko != null && kodePosko.isNotEmpty) {
      filters.add(Filter.equals('kodePosko', kodePosko));
    }
    final record = await _dbLokal.stokStore.findFirst(
      db,
      finder: Finder(filter: Filter.and(filters)),
    );
    if (record == null) return null;
    return StokPosko.fromMap(record.value, id: record.key);
  }

  Future<int> simpan(StokPosko stok) async {
    final db = await _dbLokal.database;
    bool sudahPernahSinkron = stok.pernahSinkron;
    if (stok.id != null && !sudahPernahSinkron) {
      final snap = await _dbLokal.stokStore.record(stok.id!).getSnapshot(db);
      if (snap != null) {
        sudahPernahSinkron = (snap.value['pernahSinkron'] as bool? ?? false) ||
            (snap.value['tersinkron'] as bool? ?? false);
      }
    }

    final data = stok
        .copyWith(
          diperbaruiPada: DateTime.now(),
          tersinkron: false,
          pernahSinkron: sudahPernahSinkron,
        )
        .toMap();

    if (stok.id == null) {
      return _dbLokal.stokStore.add(db, data);
    } else {
      await _dbLokal.stokStore.record(stok.id!).update(db, data);
      return stok.id!;
    }
  }

  Future<StokPosko?> ubahJumlah(int id, int delta) async {
    final db = await _dbLokal.database;
    final snap = await _dbLokal.stokStore.record(id).getSnapshot(db);
    if (snap == null) return null;

    final current = StokPosko.fromMap(snap.value, id: snap.key);
    final nextJumlah = (current.jumlah + delta) < 0 ? 0 : (current.jumlah + delta);
    final updated = current.copyWith(
      jumlah: nextJumlah,
      diperbaruiPada: DateTime.now(),
      tersinkron: false,
    );
    await _dbLokal.stokStore.record(id).update(db, updated.toMap());
    return updated;
  }

  Future<void> hapus(int id) async {
    final db = await _dbLokal.database;
    await _dbLokal.stokStore.record(id).delete(db);
  }

  Future<List<StokPosko>> ambilBelumTersinkron() async {
    final db = await _dbLokal.database;
    final snapshots = await _dbLokal.stokStore.find(
      db,
      finder: Finder(filter: Filter.equals('tersinkron', false)),
    );
    return snapshots
        .map((s) => StokPosko.fromMap(s.value, id: s.key))
        .toList();
  }

  Future<void> tandaiTersinkron(int id) async {
    final db = await _dbLokal.database;
    await _dbLokal.stokStore.record(id).update(db, {
      'tersinkron': true,
      'pernahSinkron': true,
    });
  }
}
