import 'package:flutter/material.dart';
import '../data/stok_repository.dart';
import '../model/stok_posko.dart';
import '../widget/kartu_stok.dart';
import '../widget/status_tampilan.dart';
import 'form_stok_page.dart';
import 'pindai_barang_page.dart';

class StokPoskoPage extends StatefulWidget {
  final String kodePosko;
  final StokRepository? repository;

  const StokPoskoPage({
    super.key,
    required this.kodePosko,
    this.repository,
  });

  @override
  State<StokPoskoPage> createState() => _StokPoskoPageState();
}

class _StokPoskoPageState extends State<StokPoskoPage> {
  late StokRepository _repo;
  final _searchCtrl = TextEditingController();
  String _kategoriDipilih = 'Semua';
  bool _semuaPosko = false;
  List<StokPosko> _daftarStok = [];
  bool _loading = true;
  String? _errorPesan;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? StokRepository();
    _muatData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _muatData() async {
    setState(() {
      _loading = true;
      _errorPesan = null;
    });
    try {
      final hasil = await _repo.ambilSemua(
        kodePosko: _semuaPosko ? null : widget.kodePosko,
        kategori: _kategoriDipilih,
        kataKunci: _searchCtrl.text,
      );
      if (!mounted) return;
      setState(() {
        _daftarStok = hasil;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorPesan = 'Terjadi kesalahan membaca data stok lokal: $e';
      });
    }
  }

  Future<void> _ubahJumlah(StokPosko item, int delta) async {
    if (item.id == null) return;
    await _repo.ubahJumlah(item.id!, delta);
    await _muatData();
  }

  @override
  Widget build(BuildContext context) {
    final kategoriList = ['Semua', ...StokPosko.daftarKategori];

    return Scaffold(
      appBar: AppBar(
        title: Text(_semuaPosko ? 'Stok Semua Posko' : 'Stok ${widget.kodePosko}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Pindai QR Barang',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PindaiBarangPage(
                    kodePosko: widget.kodePosko,
                    repository: _repo,
                  ),
                ),
              );
              _muatData();
            },
          ),
          IconButton(
            icon: Icon(_semuaPosko ? Icons.filter_alt : Icons.filter_alt_off),
            tooltip: _semuaPosko ? 'Hanya Posko Aktif' : 'Tampilkan Semua Posko',
            onPressed: () {
              setState(() => _semuaPosko = !_semuaPosko);
              _muatData();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Cari nama atau kode barang...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          _muatData();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
              onChanged: (_) => _muatData(),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: kategoriList.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final kat = kategoriList[idx];
                return ChoiceChip(
                  label: Text(kat),
                  selected: _kategoriDipilih == kat,
                  onSelected: (_) {
                    setState(() => _kategoriDipilih = kat);
                    _muatData();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _errorPesan != null
                    ? StatusTampilan.gagal(
                        pesan: _errorPesan!,
                        onCobaLagi: _muatData,
                      )
                    : _daftarStok.isEmpty
                        ? StatusTampilan.kosong(
                            judul: 'Stok Logistik Kosong',
                            subjudul:
                                'Belum ada item logistik yang cocok dengan filter posko atau kata kunci.',
                          )
                        : RefreshIndicator(
                            onRefresh: _muatData,
                            child: ListView.builder(
                              padding: const EdgeInsets.only(bottom: 80),
                              itemCount: _daftarStok.length,
                              itemBuilder: (context, idx) {
                                final item = _daftarStok[idx];
                                return KartuStok(
                                  stok: item,
                                  onTambah: () => _ubahJumlah(item, 1),
                                  onKurang: () => _ubahJumlah(item, -1),
                                  onEdit: () async {
                                    final updated = await Navigator.push<bool>(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => FormStokPage(
                                          kodePosko: widget.kodePosko,
                                          stokAwal: item,
                                          repository: _repo,
                                        ),
                                      ),
                                    );
                                    if (updated == true) _muatData();
                                  },
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => FormStokPage(
                kodePosko: widget.kodePosko,
                repository: _repo,
              ),
            ),
          );
          if (created == true) _muatData();
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Stok'),
      ),
    );
  }
}
