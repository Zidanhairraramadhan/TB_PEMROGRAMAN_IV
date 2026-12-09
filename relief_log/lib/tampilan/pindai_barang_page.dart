import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../data/stok_repository.dart';

class PindaiBarangPage extends StatefulWidget {
  final String kodePosko;
  final StokRepository? repository;

  const PindaiBarangPage({
    super.key,
    required this.kodePosko,
    this.repository,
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

  Future<void> _prosesKode(String kode) async {
    if (_sedangProses || kode.trim().isEmpty) return;
    setState(() => _sedangProses = true);

    final stok = await _repo.cariByKodeBarang(
      kode.trim().toUpperCase(),
      kodePosko: widget.kodePosko,
    );

    if (!mounted) return;
    if (stok == null || stok.id == null) {
      setState(() {
        _sedangProses = false;
        _statusPesan =
            'Kode "$kode" tidak ditemukan di posko ${widget.kodePosko}.';
      });
      return;
    }

    final delta = _modeMasuk ? 1 : -1;
    final updated = await _repo.ubahJumlah(stok.id!, delta);
    if (!mounted) return;

    setState(() {
      _sedangProses = false;
      _statusPesan = updated != null
          ? '${updated.namaBarang}: stok ${ _modeMasuk ? "+1" : "-1" } menjadi ${updated.jumlah} ${updated.satuan}.'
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
                child: MobileScanner(
                  onDetect: (capture) {
                    final barcode = capture.barcodes.firstOrNull;
                    final raw = barcode?.rawValue;
                    if (raw != null && raw.isNotEmpty) {
                      _prosesKode(raw);
                    }
                  },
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
