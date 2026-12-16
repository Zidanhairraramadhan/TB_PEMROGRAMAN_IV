import 'package:flutter/material.dart';
import '../data/permintaan_repository.dart';
import '../data/preferensi.dart';
import '../model/permintaan_darurat.dart';
import '../widget/kartu_permintaan.dart';
import '../widget/status_tampilan.dart';
import 'form_permintaan_page.dart';

class PermintaanPage extends StatefulWidget {
  final String kodePosko;
  final String peranPetugas;
  final PermintaanRepository? repository;

  const PermintaanPage({
    super.key,
    required this.kodePosko,
    this.peranPetugas = 'Koordinator Posko',
    this.repository,
  });

  @override
  State<PermintaanPage> createState() => _PermintaanPageState();
}

class _PermintaanPageState extends State<PermintaanPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late PermintaanRepository _repo;
  final List<String> _tabs = ['Semua', 'Kritis', 'Menunggu', 'Selesai'];
  List<PermintaanDarurat> _daftar = [];
  bool _loading = true;
  bool _semuaPosko = true;
  String? _errorPesan;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? PermintaanRepository();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _muatData();
      }
    });
    _muatData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _muatData() async {
    setState(() {
      _loading = true;
      _errorPesan = null;
    });
    try {
      final tab = _tabs[_tabController.index];
      final hasil = await _repo.ambilSemua(
        kodePosko: _semuaPosko ? null : widget.kodePosko,
        filterTab: tab,
      );
      if (!mounted) return;
      setState(() {
        _daftar = hasil;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorPesan = 'Gagal memuat daftar permintaan darurat: $e';
      });
    }
  }

  Future<void> _ubahStatus(PermintaanDarurat req, String statusBaru) async {
    if (req.id == null) return;
    await _repo.ubahStatus(req.id!, statusBaru);
    await _muatData();
  }

  Future<void> _hapusPermintaan(PermintaanDarurat req) async {
    if (req.id == null) return;
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Permintaan?'),
        content: Text(
          'Permintaan ${req.kodeRequest} (${req.namaKebutuhan}) akan dihapus dari data lokal.',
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
    await _repo.hapus(req.id!);
    await _muatData();
  }

  @override
  Widget build(BuildContext context) {
    final bolehAjukan = Preferensi.dapatAjukanPermintaan(widget.peranPetugas);
    final bolehHapus = Preferensi.dapatHapusData(widget.peranPetugas);
    final statusDiizinkan =
        Preferensi.statusPermintaanDiizinkan(widget.peranPetugas);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Permintaan Darurat'),
        actions: [
          IconButton(
            icon: Icon(_semuaPosko ? Icons.public : Icons.location_on),
            tooltip: _semuaPosko
                ? 'Menampilkan Semua Posko'
                : 'Hanya Posko ${widget.kodePosko}',
            onPressed: () {
              setState(() => _semuaPosko = !_semuaPosko);
              _muatData();
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _errorPesan != null
              ? StatusTampilan.gagal(
                  pesan: _errorPesan!,
                  onCobaLagi: _muatData,
                )
              : _daftar.isEmpty
                  ? StatusTampilan.kosong(
                      judul: 'Belum Ada Permintaan',
                      subjudul:
                          'Tidak ada permintaan darurat pada kategori "${_tabs[_tabController.index]}".',
                    )
                  : RefreshIndicator(
                      onRefresh: _muatData,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 80),
                        itemCount: _daftar.length,
                        itemBuilder: (context, idx) {
                          final item = _daftar[idx];
                          return KartuPermintaan(
                            permintaan: item,
                            daftarStatusDiizinkan: statusDiizinkan,
                            onUbahStatus: (statusBaru) =>
                                _ubahStatus(item, statusBaru),
                            onHapus: bolehHapus
                                ? () => _hapusPermintaan(item)
                                : null,
                          );
                        },
                      ),
                    ),
      floatingActionButton: bolehAjukan
          ? FloatingActionButton.extended(
              onPressed: () async {
                final created = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FormPermintaanPage(
                      kodePosko: widget.kodePosko,
                      repository: _repo,
                    ),
                  ),
                );
                if (created == true) _muatData();
              },
              icon: const Icon(Icons.add_alert_outlined),
              label: const Text('Ajukan Kebutuhan'),
            )
          : null,
    );
  }
}
