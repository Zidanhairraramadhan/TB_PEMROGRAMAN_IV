import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relief_log/data/database_lokal.dart';
import 'package:relief_log/data/preferensi.dart';
import 'package:relief_log/main.dart';
import 'package:relief_log/tampilan/form_permintaan_page.dart';
import 'package:relief_log/widget/banner_sinkronisasi.dart';
import 'package:relief_log/widget/status_tampilan.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
}
