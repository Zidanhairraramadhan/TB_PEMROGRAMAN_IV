import 'package:flutter/material.dart';
import '../data/stok_repository.dart';
import '../model/stok_posko.dart';

class FormStokPage extends StatefulWidget {
  final String kodePosko;
  final StokPosko? stokAwal;
  final StokRepository? repository;

  const FormStokPage({
    super.key,
    required this.kodePosko,
    this.stokAwal,
    this.repository,
  });

  @override
  State<FormStokPage> createState() => _FormStokPageState();
}

class _FormStokPageState extends State<FormStokPage> {
  final _formKey = GlobalKey<FormState>();
  late StokRepository _repo;
  late TextEditingController _kodeCtrl;
  late TextEditingController _namaCtrl;
  late TextEditingController _jumlahCtrl;
  late TextEditingController _ambangCtrl;
  late String _kategori;
  late String _satuan;
  bool _menyimpan = false;
  String? _errorDuplikatKode;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? StokRepository();
    final s = widget.stokAwal;
    _kodeCtrl = TextEditingController(text: s?.kodeBarang ?? '');
    _namaCtrl = TextEditingController(text: s?.namaBarang ?? '');
    _jumlahCtrl = TextEditingController(text: s?.jumlah.toString() ?? '10');
    _ambangCtrl =
        TextEditingController(text: s?.ambangMinimum.toString() ?? '5');
    _kategori = s?.kategori ?? StokPosko.daftarKategori.first;
    _satuan = s?.satuan ?? StokPosko.daftarSatuan.first;
  }

  @override
  void dispose() {
    _kodeCtrl.dispose();
    _namaCtrl.dispose();
    _jumlahCtrl.dispose();
    _ambangCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    setState(() => _errorDuplikatKode = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);

    final targetKodePosko = widget.stokAwal?.kodePosko ?? widget.kodePosko;
    final kodeBersih = _kodeCtrl.text.trim().toUpperCase();
    final duplikat = await _repo.cariByKodeBarang(
      kodeBersih,
      kodePosko: targetKodePosko,
    );

    if (!mounted) return;
    if (duplikat != null && duplikat.id != widget.stokAwal?.id) {
      setState(() {
        _menyimpan = false;
        _errorDuplikatKode =
            'Kode "$kodeBersih" sudah terdaftar di posko $targetKodePosko';
      });
      _formKey.currentState!.validate();
      return;
    }

    final stok = StokPosko(
      id: widget.stokAwal?.id,
      kodeBarang: kodeBersih,
      namaBarang: _namaCtrl.text.trim(),
      kategori: _kategori,
      satuan: _satuan,
      kodePosko: targetKodePosko,
      jumlah: int.parse(_jumlahCtrl.text.trim()),
      ambangMinimum: int.parse(_ambangCtrl.text.trim()),
      pernahSinkron: widget.stokAwal?.pernahSinkron,
    );

    await _repo.simpan(stok);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  Future<void> _hapus() async {
    final id = widget.stokAwal?.id;
    if (id == null) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Item Stok?'),
        content: Text(
          'Item "${widget.stokAwal?.namaBarang}" akan dihapus dari penyimpanan lokal posko.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;
    setState(() => _menyimpan = true);
    await _repo.hapus(id);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.stokAwal != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Ubah Stok Logistik' : 'Tambah Stok Logistik'),
        actions: [
          if (isEdit && widget.stokAwal?.id != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Hapus Stok',
              onPressed: _menyimpan ? null : _hapus,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _kodeCtrl,
              decoration: const InputDecoration(
                labelText: 'Kode Barang / QR',
                hintText: 'Misal: LOG-BERAS-01',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) {
                if (_errorDuplikatKode != null) {
                  setState(() => _errorDuplikatKode = null);
                }
              },
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Kode barang wajib diisi';
                }
                if (_errorDuplikatKode != null) {
                  return _errorDuplikatKode;
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _namaCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Barang Logistik',
                hintText: 'Misal: Beras 5 kg',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nama barang wajib diisi'
                  : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _kategori,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                    ),
                    items: StokPosko.daftarKategori
                        .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _kategori = v);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _satuan,
                    decoration: const InputDecoration(
                      labelText: 'Satuan',
                      border: OutlineInputBorder(),
                    ),
                    items: StokPosko.daftarSatuan
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _satuan = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _jumlahCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah Tersedia',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 0) return 'Minimal 0';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _ambangCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Ambang Minimum',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 0) return 'Minimal 0';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _menyimpan ? null : _simpan,
              icon: const Icon(Icons.save_outlined),
              label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan Stok'),
            ),
          ],
        ),
      ),
    );
  }
}
