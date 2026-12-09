import 'package:flutter/material.dart';
import 'data/database_lokal.dart';
import 'data/preferensi.dart';
import 'tampilan/beranda_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseLokal().database;
  final preferensi = Preferensi();
  await preferensi.muat();

  runApp(ReliefLogApp(preferensi: preferensi));
}

class ReliefLogApp extends StatelessWidget {
  final Preferensi preferensi;

  const ReliefLogApp({super.key, required this.preferensi});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: preferensi,
      builder: (context, _) {
        return MaterialApp(
          title: 'RELIEF-LOG',
          debugShowCheckedModeBanner: false,
          themeMode:
              preferensi.modeGelap ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0D6E6E),
              brightness: Brightness.light,
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0D6E6E),
              brightness: Brightness.dark,
            ),
          ),
          home: BerandaPage(preferensi: preferensi),
        );
      },
    );
  }
}
