import 'package:flutter/material.dart';
import '../data/preferensi.dart';
import '../model/posko.dart';

class PilihPoskoPage extends StatefulWidget {
  final Preferensi preferensi;

  const PilihPoskoPage({super.key, required this.preferensi});

  @override
  State<PilihPoskoPage> createState() => _PilihPoskoPageState();
}

class _PilihPoskoPageState extends State<PilihPoskoPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late String _peranTerpilih;
  late String _poskoTerpilih;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.preferensi.namaPetugas);
    _peranTerpilih = widget.preferensi.peranPetugas;
    _poskoTerpilih = widget.preferensi.poskoAktif;
  }

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.preferensi.simpanIdentitas(
      poskoAktif: _poskoTerpilih,
      namaPetugas: _namaController.text.trim(),
      peranPetugas: _peranTerpilih,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Identitas petugas & posko aktif disimpan.')),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Identitas & Posko Aktif')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Petugas / Relawan',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              validator: (val) => (val == null || val.trim().isEmpty)
                  ? 'Nama petugas wajib diisi'
                  : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _peranTerpilih,
              decoration: const InputDecoration(
                labelText: 'Peran Petugas',
                prefixIcon: Icon(Icons.badge_outlined),
                border: OutlineInputBorder(),
              ),
              items: Preferensi.daftarPeran
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _peranTerpilih = val);
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _poskoTerpilih,
              decoration: const InputDecoration(
                labelText: 'Posko Aktif',
                prefixIcon: Icon(Icons.location_city_outlined),
                border: OutlineInputBorder(),
              ),
              items: Posko.daftarPoskoDefault
                  .map(
                    (p) => DropdownMenuItem(
                      value: p.kodePosko,
                      child: Text('${p.kodePosko} — ${p.namaPosko}'),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _poskoTerpilih = val);
              },
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Mode Gelap'),
              subtitle: const Text('Aktifkan tampilan gelap untuk posko malam'),
              secondary: const Icon(Icons.dark_mode_outlined),
              value: widget.preferensi.modeGelap,
              onChanged: (val) async {
                await widget.preferensi.setModeGelap(val);
                if (mounted) setState(() {});
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _simpan,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Simpan Pengaturan'),
            ),
          ],
        ),
      ),
    );
  }
}
