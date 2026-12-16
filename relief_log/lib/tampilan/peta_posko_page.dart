import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../data/serah_terima_repository.dart';
import '../data/stok_repository.dart';
import '../layanan/layanan_lokasi.dart';
import '../model/posko.dart';
import '../model/serah_terima.dart';
import '../widget/status_tampilan.dart';

class PetaPoskoPage extends StatefulWidget {
  const PetaPoskoPage({super.key});

  @override
  State<PetaPoskoPage> createState() => _PetaPoskoPageState();
}

class _PetaPoskoPageState extends State<PetaPoskoPage> {
  final _stokRepo = StokRepository();
  final _podRepo = SerahTerimaRepository();
  final _layananLokasi = LayananLokasi();
  final Map<String, bool> _statusKritisPosko = {};
  List<SerahTerima> _riwayatPod = [];
  bool _loading = true;
  String? _errorPesan;
  bool _tileLuring = false;

  @override
  void initState() {
    super.initState();
    _muatDataPeta();
  }

  Future<void> _muatDataPeta() async {
    setState(() {
      _loading = true;
      _errorPesan = null;
    });
    try {
      final semuaStok = await _stokRepo.ambilSemua();
      final pod = await _podRepo.ambilSemua();

      final kritisMap = <String, bool>{};
      for (final p in Posko.daftarPoskoDefault) {
        final stokPosko =
            semuaStok.where((s) => s.kodePosko == p.kodePosko).toList();
        kritisMap[p.kodePosko] = stokPosko.any((s) => s.isKritis);
      }

      if (!mounted) return;
      setState(() {
        _statusKritisPosko
          ..clear()
          ..addAll(kritisMap);
        _riwayatPod = pod;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorPesan = 'Gagal memuat data sebaran posko: $e';
      });
    }
  }

  void _tampilkanInfoPosko(Posko posko, bool kritis) {
    final gudang = Posko.daftarPoskoDefault.first;
    final jarakKm = _layananLokasi.hitungJarakKm(
      gudang.latitude,
      gudang.longitude,
      posko.latitude,
      posko.longitude,
    );

    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              posko.namaPosko,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text('Kode: ${posko.kodePosko} • Kec. ${posko.kecamatan}'),
            if (!posko.isGudangInduk) ...[
              Text('Jumlah Pengungsi: ${posko.jumlahPengungsi} jiwa'),
              Text(
                'Jarak dari Gudang Induk: ${jarakKm.toStringAsFixed(2)} km',
              ),
            ],
            const SizedBox(height: 8),
            Chip(
              label: Text(
                posko.isGudangInduk
                    ? 'Gudang Induk BPBD'
                    : (kritis ? 'Butuh Bantuan Kritis' : 'Stok Posko Aman'),
              ),
              backgroundColor: posko.isGudangInduk
                  ? Colors.blue.withValues(alpha: 0.15)
                  : (kritis
                      ? Colors.red.withValues(alpha: 0.15)
                      : Colors.green.withValues(alpha: 0.15)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final poskoMarkers = Posko.daftarPoskoDefault.map((posko) {
      final kritis = _statusKritisPosko[posko.kodePosko] ?? false;
      final Color warnaPin;
      final IconData ikonPin;
      if (posko.isGudangInduk) {
        warnaPin = Colors.indigo;
        ikonPin = Icons.warehouse;
      } else if (kritis) {
        warnaPin = Colors.red;
        ikonPin = Icons.warning_amber_rounded;
      } else {
        warnaPin = Colors.green;
        ikonPin = Icons.location_on;
      }

      return Marker(
        point: LatLng(posko.latitude, posko.longitude),
        width: 46,
        height: 46,
        child: GestureDetector(
          onTap: () => _tampilkanInfoPosko(posko, kritis),
          child: Icon(ikonPin, color: warnaPin, size: 38),
        ),
      );
    }).toList();

    final podMarkers = _riwayatPod.map((pod) {
      return Marker(
        point: LatLng(pod.latitude, pod.longitude),
        width: 34,
        height: 34,
        child: Tooltip(
          message: 'POD ${pod.nomorManifest}: ${pod.penerima}',
          child: const Icon(
            Icons.local_shipping,
            color: Colors.deepOrange,
            size: 26,
          ),
        ),
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Peta Sebaran Posko & Armada')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _errorPesan != null
              ? StatusTampilan.gagal(
                  pesan: _errorPesan!,
                  onCobaLagi: _muatDataPeta,
                )
              : Column(
                  children: [
                    if (_tileLuring)
                      Container(
                        width: double.infinity,
                        color: Colors.amber.withValues(alpha: 0.2),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: const Text(
                          'Peta dasar OSM tidak dapat dimuat (Mode Luring). Pin posko tetap ditampilkan.',
                          style: TextStyle(fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    Expanded(
                      child: FlutterMap(
                        options: const MapOptions(
                          initialCenter: LatLng(-6.8200, 107.1350),
                          initialZoom: 12.2,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.ulbi.relieflog',
                            errorTileCallback: (_, _, _) {
                              if (!_tileLuring && mounted) {
                                setState(() => _tileLuring = true);
                              }
                            },
                          ),
                          MarkerLayer(
                            markers: [...poskoMarkers, ...podMarkers],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: const Wrap(
                        spacing: 14,
                        runSpacing: 6,
                        children: [
                          _LegendaItem(
                            warna: Colors.indigo,
                            ikon: Icons.warehouse,
                            label: 'Gudang Induk',
                          ),
                          _LegendaItem(
                            warna: Colors.green,
                            ikon: Icons.location_on,
                            label: 'Posko Aman',
                          ),
                          _LegendaItem(
                            warna: Colors.red,
                            ikon: Icons.warning_amber_rounded,
                            label: 'Butuh Bantuan Kritis',
                          ),
                          _LegendaItem(
                            warna: Colors.deepOrange,
                            ikon: Icons.local_shipping,
                            label: 'Titik POD',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _LegendaItem extends StatelessWidget {
  final Color warna;
  final IconData ikon;
  final String label;

  const _LegendaItem({
    required this.warna,
    required this.ikon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, color: warna, size: 18),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
