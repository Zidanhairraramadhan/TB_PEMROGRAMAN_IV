import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relief_log/data/database_lokal.dart';
import 'package:relief_log/data/permintaan_repository.dart';
import 'package:relief_log/data/preferensi.dart';
import 'package:relief_log/data/serah_terima_repository.dart';
import 'package:relief_log/data/stok_repository.dart';
import 'package:relief_log/layanan/layanan_lokasi.dart';
import 'package:relief_log/main.dart';
import 'package:relief_log/tampilan/form_permintaan_page.dart';
import 'package:relief_log/tampilan/permintaan_page.dart';
import 'package:relief_log/tampilan/pindai_barang_page.dart';
import 'package:relief_log/tampilan/serah_terima_page.dart';
import 'package:relief_log/tampilan/stok_posko_page.dart';
import 'package:relief_log/widget/banner_sinkronisasi.dart';
import 'package:relief_log/widget/status_tampilan.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLayananLokasi extends LayananLokasi {
  @override
  Future<HasilLokasi> ambilLokasiSaatIni({
    double fallbackLat = -6.8224,
    double fallbackLng = 107.1396,
  }) async {
    return HasilLokasi(
      latitude: fallbackLat,
      longitude: fallbackLng,
      dariGpsAsli: true,
      keterangan: 'GPS Uji',
    );
  }
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseLokal().gunakanDatabaseTest(seed: true);
  });

  testWidgets('Beranda menampilkan ringkasan posko dan navigasi ke Stok Posko',
      (WidgetTester tester) async {
    final preferensi = Preferensi();
    await preferensi.muat();

    await tester.pumpWidget(ReliefLogApp(preferensi: preferensi));
    await tester.pumpAndSettle();

    expect(find.text('RELIEF-LOG'), findsOneWidget);
    expect(find.text('Stok Posko'), findsOneWidget);
    expect(find.text('Permintaan Darurat'), findsOneWidget);

    await tester.ensureVisible(find.text('Stok Posko'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stok Posko'));
    await tester.pumpAndSettle();

    expect(find.text('Stok PSK-CJR-01'), findsOneWidget);
    expect(find.text('Beras Premium 5 kg'), findsOneWidget);
  });

  testWidgets('FormPermintaanPage memvalidasi input kosong & format kode',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FormPermintaanPage(kodePosko: 'PSK-CJR-01'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kirim Permintaan'));
    await tester.pumpAndSettle();

    expect(find.text('Jenis kebutuhan wajib diisi'), findsOneWidget);
  });

  testWidgets('StatusTampilan gagal dan BannerSinkronisasi mode luring tampil benar',
      (WidgetTester tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              BannerSinkronisasi(
                jumlahBelumSinkron: 2,
                sedangSinkron: false,
                modeLuring: true,
                onSinkronkan: () {},
              ),
              Expanded(
                child: StatusTampilan.gagal(
                  pesan: 'Koneksi database terputus',
                  onCobaLagi: () => retried = true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mode Luring • 2 data belum sinkron'), findsOneWidget);
    expect(find.text('Gagal Memuat Data'), findsOneWidget);

    await tester.tap(find.text('Coba Lagi'));
    expect(retried, isTrue);
  });

  testWidgets(
      'FormStokPage menolak kode barang duplikat di posko yang sama dan dapat hapus stok',
      (WidgetTester tester) async {
    final repo = StokRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: StokPoskoPage(kodePosko: 'PSK-CJR-01', repository: repo),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tambah Stok'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'log-beras-01');
    await tester.enterText(find.byType(TextFormField).at(1), 'Beras Uji Baru');
    await tester.tap(find.text('Simpan Stok'));
    await tester.pumpAndSettle();

    expect(
      find.text('Kode "LOG-BERAS-01" sudah terdaftar di posko PSK-CJR-01'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'LOG-BARU-77');
    await tester.tap(find.text('Simpan Stok'));
    await tester.pumpAndSettle();

    expect(find.text('Beras Uji Baru'), findsOneWidget);

    await tester.tap(find.text('Beras Uji Baru'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Hapus Stok'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Item Stok?'), findsOneWidget);

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Beras Uji Baru'), findsNothing);
    expect(
      await repo.cariByKodeBarang('LOG-BARU-77', kodePosko: 'PSK-CJR-01'),
      isNull,
    );
  });

  testWidgets('PindaiBarangPage input manual mengubah stok +1/-1 dan cek kode',
      (WidgetTester tester) async {
    final repo = StokRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: PindaiBarangPage(
          kodePosko: 'PSK-CJR-01',
          repository: repo,
          aktifkanKamera: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'LOG-BERAS-01');
    await tester.tap(find.text('Proses'));
    await tester.pumpAndSettle();
    expect(find.textContaining('menjadi 46 karung'), findsOneWidget);

    await tester.tap(find.text('Barang Keluar (-1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Proses'));
    await tester.pumpAndSettle();
    expect(find.textContaining('menjadi 45 karung'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'LOG-TIDAK-ADA');
    await tester.tap(find.text('Proses'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('tidak ditemukan di posko PSK-CJR-01'),
      findsOneWidget,
    );
  });

  testWidgets(
      'Peran Relawan Armada membatasi ubah master stok & pengajuan permintaan baru',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StokPoskoPage(
          kodePosko: 'PSK-CJR-01',
          peranPetugas: 'Relawan Armada',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tambah Stok'), findsNothing);
    expect(
      find.textContaining('Mode Relawan Armada: tampilan baca saja'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: PermintaanPage(
          kodePosko: 'PSK-CJR-01',
          peranPetugas: 'Relawan Armada',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ajukan Kebutuhan'), findsNothing);
    expect(find.byTooltip('Hapus permintaan'), findsNothing);

    await tester.tap(find.text('Update Status').first);
    await tester.pumpAndSettle();

    expect(find.text('Ubah ke Menunggu'), findsNothing);
    expect(find.text('Ubah ke Dikirim'), findsOneWidget);

    await tester.tap(find.text('Ubah ke Dikirim'));
    await tester.pumpAndSettle();
  });

  testWidgets('PilihPoskoPage menyimpan identitas petugas dan mode gelap',
      (WidgetTester tester) async {
    final preferensi = Preferensi();
    await preferensi.muat();

    await tester.pumpWidget(ReliefLogApp(preferensi: preferensi));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Pengaturan Petugas & Posko'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'Andi Armada');
    await tester.tap(find.text('Mode Gelap'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Simpan Pengaturan'));
    await tester.pumpAndSettle();

    expect(preferensi.namaPetugas, 'Andi Armada');
    expect(preferensi.modeGelap, isTrue);
    expect(find.textContaining('Andi Armada'), findsOneWidget);
  });

  testWidgets(
      'SerahTerimaPage memvalidasi format manifest & menyelesaikan permintaan tertaut',
      (WidgetTester tester) async {
    final podRepo = SerahTerimaRepository();
    final reqRepo = PermintaanRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: SerahTerimaPage(
          kodePosko: 'PSK-CJR-01',
          namaPetugas: 'Relawan Uji',
          repository: podRepo,
          permintaanRepository: reqRepo,
          layananLokasi: _FakeLayananLokasi(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'FORMAT-SALAH');
    await tester.ensureVisible(find.text('Simpan Bukti Serah Terima'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Bukti Serah Terima'));
    await tester.pumpAndSettle();

    expect(find.text('Format harus MNF-YYYY-NNNN'), findsOneWidget);

    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'MNF-2026-8888');
    await tester.enterText(find.byType(TextFormField).at(1), 'Pak Rahmat');

    await tester.ensureVisible(find.text('Tidak ditautkan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tidak ditautkan'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('REQ-2026-0001').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Simpan Bukti Serah Terima'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Bukti Serah Terima'));
    await tester.pumpAndSettle();

    final daftarPod = await podRepo.ambilSemua(kodePosko: 'PSK-CJR-01');
    expect(
      daftarPod.any(
        (p) =>
            p.nomorManifest == 'MNF-2026-8888' &&
            p.kodeRequest == 'REQ-2026-0001',
      ),
      isTrue,
    );

    final daftarReq = await reqRepo.ambilSemua(kodePosko: 'PSK-CJR-01');
    final reqTertaut =
        daftarReq.firstWhere((r) => r.kodeRequest == 'REQ-2026-0001');
    expect(reqTertaut.status, 'Selesai');
  });
}
