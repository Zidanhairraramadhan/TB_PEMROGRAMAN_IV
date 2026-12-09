import 'package:flutter/material.dart';
import '../data/permintaan_repository.dart';
import '../model/permintaan_darurat.dart';

class FormPermintaanPage extends StatefulWidget {
  final String kodePosko;
  final PermintaanRepository? repository;

  const FormPermintaanPage({
    super.key,
    required this.kodePosko,
    this.repository,
  });

  @override
  State<FormPermintaanPage> createState() => _FormPermintaanPageState();
}

class _FormPermintaanPageState extends State<FormPermintaanPage> {
  final _formKey = GlobalKey<FormState>();
  late PermintaanRepository _repo;
  late TextEditingController _kodeCtrl;
  final _kebutuhanCtrl = TextEditingController();
  final _jumlahCtrl = TextEditingController(text: '10');
  final _catatanCtrl = TextEditingController();
  String _prioritas = 'Kritis';
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? PermintaanRepository();
    final tahun = DateTime.now().year;
    final seq = (DateTime.now().millisecondsSinceEpoch % 9000 + 1000).toString();
    _kodeCtrl = TextEditingController(text: 'REQ-$tahun-$seq');
  }

  @override
  void dispose() {
    _kodeCtrl.dispose();
    _kebutuhanCtrl.dispose();
    _jumlahCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);

    final req = PermintaanDarurat(
      kodeRequest: _kodeCtrl.text.trim().toUpperCase(),
      kodePosko: widget.kodePosko,
      namaKebutuhan: _kebutuhanCtrl.text.trim(),
      jumlahDiminta: int.parse(_jumlahCtrl.text.trim()),
      prioritas: _prioritas,
      status: 'Menunggu',
      catatan: _catatanCtrl.text.trim(),
    );

    await _repo.simpan(req);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Permintaan Darurat')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _kodeCtrl,
              decoration: const InputDecoration(
                labelText: 'Kode Permintaan',
                hintText: 'Format: REQ-2026-0001',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Kode permintaan wajib diisi';
                }
                if (!PermintaanDarurat.isKodeValid(v)) {
                  return 'Format harus REQ-YYYY-NNNN';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _kebutuhanCtrl,
              decoration: const InputDecoration(
                labelText: 'Jenis Kebutuhan Mendesak',
                hintText: 'Misal: Susu Bayi & Popok',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Jenis kebutuhan wajib diisi'
                  : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _jumlahCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah Diminta',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 1) return 'Minimal 1';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _prioritas,
                    decoration: const InputDecoration(
                      labelText: 'Tingkat Prioritas',
                      border: OutlineInputBorder(),
                    ),
                    items: PermintaanDarurat.daftarPrioritas
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _prioritas = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _catatanCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan Kondisi Lapangan',
                hintText: 'Jelaskan urgensi atau jumlah pengungsi terdampak...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _menyimpan ? null : _simpan,
              icon: const Icon(Icons.send_outlined),
              label: Text(_menyimpan ? 'Menyimpan...' : 'Kirim Permintaan'),
            ),
          ],
        ),
      ),
    );
  }
}
