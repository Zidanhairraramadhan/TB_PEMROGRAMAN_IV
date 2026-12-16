import 'package:flutter/material.dart';
import '../data/permintaan_repository.dart';
import '../data/preferensi.dart';
import '../data/sinkronisasi_api.dart';
import '../data/stok_repository.dart';
import '../model/posko.dart';
import '../widget/banner_sinkronisasi.dart';
import '../widget/status_tampilan.dart';
import 'permintaan_page.dart';
import 'peta_posko_page.dart';
import 'pilih_posko_page.dart';
import 'pindai_barang_page.dart';
import 'serah_terima_page.dart';
import 'stok_posko_page.dart';

class BerandaPage extends StatefulWidget {
  final Preferensi preferensi;
  final StokRepository? stokRepo;
  final PermintaanRepository? permintaanRepo;
  final SinkronisasiApi? sinkronApi;

  const BerandaPage({
    super.key,
    required this.preferensi,
    this.stokRepo,
    this.permintaanRepo,
    this.sinkronApi,
  });

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  late StokRepository _stokRepo;
  late PermintaanRepository _permintaanRepo;
  late SinkronisasiApi _sinkronApi;

  int _totalStokPosko = 0;
  int _itemStokKritis = 0;
  int _permintaanAktif = 0;
  int _belumSinkron = 0;
  bool _sedangSinkron = false;
  bool _modeLuring = false;
  bool _loading = true;
  String? _errorPesan;

  @override
  void initState() {
    super.initState();
    _stokRepo = widget.stokRepo ?? StokRepository();
    _permintaanRepo = widget.permintaanRepo ?? PermintaanRepository();
    _sinkronApi = widget.sinkronApi ?? SinkronisasiApi();
    _muatRingkasan();
  }

  Future<void> _muatRingkasan() async {
    setState(() {
      _loading = true;
      _errorPesan = null;
    });
    try {
      final poskoAktif = widget.preferensi.poskoAktif;
      final daftarStok = await _stokRepo.ambilSemua(kodePosko: poskoAktif);
      final daftarReq = await _permintaanRepo.ambilSemua();
      final pendingCount = await _sinkronApi.hitungBelumTersinkron();

      if (!mounted) return;
      setState(() {
        _totalStokPosko = daftarStok.fold(0, (sum, item) => sum + item.jumlah);
        _itemStokKritis = daftarStok.where((item) => item.isKritis).length;
        _permintaanAktif =
            daftarReq.where((r) => r.status != 'Selesai').length;
        _belumSinkron = pendingCount;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorPesan = 'Gagal memuat ringkasan posko: $e';
      });
    }
  }

  Future<void> _sinkronkan() async {
    setState(() => _sedangSinkron = true);
    final hasil = await _sinkronApi.sinkronkanSemua();
    if (!mounted) return;
    setState(() {
      _sedangSinkron = false;
      _modeLuring = hasil.modeLuring;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(hasil.pesan)),
    );
    await _muatRingkasan();
  }

  Future<void> _bukaHalaman(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    await _muatRingkasan();
  }

  @override
  Widget build(BuildContext context) {
    final posko = Posko.cariByKode(widget.preferensi.poskoAktif);
    final peran = widget.preferensi.peranPetugas;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('RELIEF-LOG'),
        actions: [
          IconButton(
            icon: const Icon(Icons.manage_accounts_outlined),
            tooltip: 'Pengaturan Petugas & Posko',
            onPressed: () => _bukaHalaman(
              PilihPoskoPage(preferensi: widget.preferensi),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _errorPesan != null
              ? StatusTampilan.gagal(
                  pesan: _errorPesan!,
                  onCobaLagi: _muatRingkasan,
                )
              : RefreshIndicator(
                  onRefresh: _muatRingkasan,
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      Container(
                        margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [cs.primary, cs.primaryContainer],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: InkWell(
                          onTap: () => _bukaHalaman(
                            PilihPoskoPage(preferensi: widget.preferensi),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor:
                                    cs.onPrimary.withValues(alpha: 0.2),
                                child: Icon(
                                  Icons.health_and_safety_outlined,
                                  color: cs.onPrimary,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      posko.namaPosko,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: cs.onPrimary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${widget.preferensi.namaPetugas} • ${widget.preferensi.peranPetugas}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: cs.onPrimary
                                                .withValues(alpha: 0.9),
                                          ),
                                    ),
                                    Text(
                                      'Kode: ${posko.kodePosko} • Pengungsi: ${posko.jumlahPengungsi} jiwa',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: cs.onPrimary
                                                .withValues(alpha: 0.85),
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      Preferensi.deskripsiTugasPeran(peran),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: cs.onPrimary
                                                .withValues(alpha: 0.92),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.edit_outlined, color: cs.onPrimary),
                            ],
                          ),
                        ),
                      ),
                      BannerSinkronisasi(
                        jumlahBelumSinkron: _belumSinkron,
                        sedangSinkron: _sedangSinkron,
                        modeLuring: _modeLuring,
                        onSinkronkan: _sinkronkan,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _KartuRingkasan(
                                judul: 'Total Stok Posko',
                                nilai: '$_totalStokPosko',
                                ikon: Icons.inventory_2_outlined,
                                warna: cs.primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _KartuRingkasan(
                                judul: 'Item Stok Kritis',
                                nilai: '$_itemStokKritis',
                                ikon: Icons.warning_amber_rounded,
                                warna: _itemStokKritis > 0
                                    ? cs.error
                                    : Colors.green.shade700,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _KartuRingkasan(
                                judul: 'Permintaan Aktif',
                                nilai: '$_permintaanAktif',
                                ikon: Icons.campaign_outlined,
                                warna: Colors.orange.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: Text(
                          'Menu Operasi Lapangan',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.35,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          _MenuAksesCepat(
                            judul: 'Stok Posko',
                            subjudul: 'Inventaris & filter kategori',
                            ikon: Icons.inventory_outlined,
                            warna: Colors.teal,
                            isUtama: Preferensi.isMenuUtamaPeran(
                              peran,
                              'Stok Posko',
                            ),
                            onTap: () => _bukaHalaman(
                              StokPoskoPage(
                                kodePosko: widget.preferensi.poskoAktif,
                                peranPetugas: peran,
                                repository: _stokRepo,
                              ),
                            ),
                          ),
                          _MenuAksesCepat(
                            judul: 'Pindai QR',
                            subjudul: 'Bongkar muat +/- otomatis',
                            ikon: Icons.qr_code_scanner,
                            warna: Colors.indigo,
                            isUtama: Preferensi.isMenuUtamaPeran(
                              peran,
                              'Pindai QR',
                            ),
                            onTap: () => _bukaHalaman(
                              PindaiBarangPage(
                                kodePosko: widget.preferensi.poskoAktif,
                                repository: _stokRepo,
                              ),
                            ),
                          ),
                          _MenuAksesCepat(
                            judul: 'Permintaan Darurat',
                            subjudul: 'Ajukan kebutuhan mendesak',
                            ikon: Icons.emergency_outlined,
                            warna: Colors.redAccent,
                            isUtama: Preferensi.isMenuUtamaPeran(
                              peran,
                              'Permintaan Darurat',
                            ),
                            onTap: () => _bukaHalaman(
                              PermintaanPage(
                                kodePosko: widget.preferensi.poskoAktif,
                                peranPetugas: peran,
                                repository: _permintaanRepo,
                              ),
                            ),
                          ),
                          _MenuAksesCepat(
                            judul: 'Serah Terima (POD)',
                            subjudul: 'Foto bukti & koordinat GPS',
                            ikon: Icons.verified_user_outlined,
                            warna: Colors.deepOrange,
                            isUtama: Preferensi.isMenuUtamaPeran(
                              peran,
                              'Serah Terima (POD)',
                            ),
                            onTap: () => _bukaHalaman(
                              SerahTerimaPage(
                                kodePosko: widget.preferensi.poskoAktif,
                                namaPetugas: widget.preferensi.namaPetugas,
                                peranPetugas: peran,
                                permintaanRepository: _permintaanRepo,
                              ),
                            ),
                          ),
                          _MenuAksesCepat(
                            judul: 'Peta Posko',
                            subjudul: 'Sebaran posko OpenStreetMap',
                            ikon: Icons.map_outlined,
                            warna: Colors.blue,
                            isUtama: Preferensi.isMenuUtamaPeran(
                              peran,
                              'Peta Posko',
                            ),
                            onTap: () => _bukaHalaman(const PetaPoskoPage()),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _KartuRingkasan extends StatelessWidget {
  final String judul;
  final String nilai;
  final IconData ikon;
  final Color warna;

  const _KartuRingkasan({
    required this.judul,
    required this.nilai,
    required this.ikon,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(ikon, color: warna, size: 22),
            const SizedBox(height: 8),
            Text(
              nilai,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: warna,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              judul,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuAksesCepat extends StatelessWidget {
  final String judul;
  final String subjudul;
  final IconData ikon;
  final Color warna;
  final VoidCallback onTap;
  final bool isUtama;

  const _MenuAksesCepat({
    required this.judul,
    required this.subjudul,
    required this.ikon,
    required this.warna,
    required this.onTap,
    this.isUtama = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    backgroundColor: warna.withValues(alpha: 0.15),
                    child: Icon(ikon, color: warna),
                  ),
                  if (isUtama)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: warna.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Utama',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: warna,
                        ),
                      ),
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    subjudul,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
