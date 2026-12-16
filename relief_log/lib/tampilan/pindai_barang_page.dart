import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../data/stok_repository.dart';

class PindaiBarangPage extends StatefulWidget {
  final String kodePosko;
  final StokRepository? repository;
  final bool aktifkanKamera;

  const PindaiBarangPage({
    super.key,
    required this.kodePosko,
    this.repository,
    this.aktifkanKamera = true,
  });

  @override
  State<PindaiBarangPage> createState() => _PindaiBarangPageState();
}

class _PindaiBarangPageState extends State<PindaiBarangPage> {
  late StokRepository _repo;
  final _manualCtrl = TextEditingController();
  bool _modeMasuk = true;
  bool _sedangProses = false;
  String? _statusPesan;
  String? _kodeTerakhir;
  DateTime? _waktuScanTerakhir;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? StokRepository();
  }

  @override
  void dispose() {
    _manualCtrl.dispose();
    super.dispose();
  }

  Future<void> _prosesKode(String kode, {bool dariKamera = false}) async {
    final bersih = kode.trim().toUpperCase();
    if (_sedangProses || bersih.isEmpty) return;

    if (dariKamera &&
        _kodeTerakhir == bersih &&
        _waktuScanTerakhir != null &&
        DateTime.now().difference(_waktuScanTerakhir!) <
            const Duration(seconds: 2)) {
      return;
    }

    setState(() {
      _sedangProses = true;
      _kodeTerakhir = bersih;
      _waktuScanTerakhir = DateTime.now();
    });

    final stok = await _repo.cariByKodeBarang(
      bersih,
      kodePosko: widget.kodePosko,
    );

    if (!mounted) return;
    if (stok == null || stok.id == null) {
      setState(() {
        _sedangProses = false;
        _statusPesan =
            'Kode "$bersih" tidak ditemukan di posko ${widget.kodePosko}.';
      });
      return;
    }

    final delta = _modeMasuk ? 1 : -1;
    final updated = await _repo.ubahJumlah(stok.id!, delta);
    if (!mounted) return;

    setState(() {
      _sedangProses = false;
      _statusPesan = updated != null
          ? '${updated.namaBarang}: stok ${_modeMasuk ? "+1" : "-1"} menjadi ${updated.jumlah} ${updated.satuan}.'
          : 'Gagal memperbarui stok.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pindai QR Bongkar Muat')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.add_box_outlined),
                  label: Text('Barang Masuk (+1)'),
                ),
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.outbox_outlined),
                  label: Text('Barang Keluar (-1)'),
                ),
              ],
              selected: {_modeMasuk},
              onSelectionChanged: (sel) {
                setState(() => _modeMasuk = sel.first);
              },
            ),
          ),
          Expanded(
            flex: 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                color: Colors.black,
                child: widget.aktifkanKamera
                    ? MobileScanner(
                        onDetect: (capture) {
                          final barcode = capture.barcodes.firstOrNull;
                          final raw = barcode?.rawValue;
                          if (raw != null && raw.isNotEmpty) {
                            _prosesKode(raw, dariKamera: true);
                          }
                        },
                        errorBuilder: (context, error) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.videocam_off_outlined,
                                    color: Colors.white70,
                                    size: 42,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Kamera tidak tersedia (${error.errorCode.name}).\nGunakan input manual kode QR di bawah.',
                                    textAlign: TextAlign.center,
                                    style:
                                        const TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      )
                    : const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Pratinjau kamera nonaktif.\nGunakan input manual kode QR di bawah.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_statusPesan != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline),
                  const SizedBox(width: 10),
                  Expanded(child: Text(_statusPesan!)),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _manualCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Input Manual Kode QR',
                      hintText: 'Misal: LOG-BERAS-01',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => _prosesKode(_manualCtrl.text),
                  child: const Text('Proses'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
