import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/permintaan_repository.dart';
import '../data/preferensi.dart';
import '../data/serah_terima_repository.dart';
import '../layanan/layanan_lokasi.dart';
import '../model/permintaan_darurat.dart';
import '../model/posko.dart';
import '../model/serah_terima.dart';
import '../widget/status_tampilan.dart';

class SerahTerimaPage extends StatefulWidget {
  final String kodePosko;
  final String namaPetugas;
  final String peranPetugas;
  final SerahTerimaRepository? repository;
  final PermintaanRepository? permintaanRepository;
  final LayananLokasi? layananLokasi;

  const SerahTerimaPage({
    super.key,
    required this.kodePosko,
    required this.namaPetugas,
    this.peranPetugas = 'Koordinator Posko',
    this.repository,
    this.permintaanRepository,
    this.layananLokasi,
  });

  @override
  State<SerahTerimaPage> createState() => _SerahTerimaPageState();
}

class _SerahTerimaPageState extends State<SerahTerimaPage> {
  final _formKey = GlobalKey<FormState>();
  late SerahTerimaRepository _repo;
  late PermintaanRepository _permintaanRepo;
  late LayananLokasi _layananLokasi;
  final _picker = ImagePicker();

  late TextEditingController _manifestCtrl;
  final _penerimaCtrl = TextEditingController();
  final _rincianCtrl = TextEditingController();

  double? _lat;
  double? _lng;
  String _infoLokasi = 'Belum direkam';
  String? _fotoBase64;
  bool _sedangProses = false;
  bool _loadingRiwayat = true;
  bool _semuaPosko = true;
  String? _errorRiwayat;
  List<SerahTerima> _riwayat = [];
  List<PermintaanDarurat> _permintaanAktif = [];
  int? _idPermintaanTerpilih;

  String _buatNomorManifestBaru() {
    final tahun = DateTime.now().year;
    final seq = (DateTime.now().millisecondsSinceEpoch % 9000 + 1000).toString();
    return 'MNF-$tahun-$seq';
  }

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? SerahTerimaRepository();
    _permintaanRepo = widget.permintaanRepository ?? PermintaanRepository();
    _layananLokasi = widget.layananLokasi ?? LayananLokasi();
    _manifestCtrl = TextEditingController(text: _buatNomorManifestBaru());
    _muatRiwayat();
    _rekamLokasi();
  }

  @override
  void dispose() {
    _manifestCtrl.dispose();
    _penerimaCtrl.dispose();
    _rincianCtrl.dispose();
    super.dispose();
  }

  Future<void> _muatRiwayat() async {
    setState(() {
      _loadingRiwayat = true;
      _errorRiwayat = null;
    });
    try {
      final list = await _repo.ambilSemua(
        kodePosko: _semuaPosko ? null : widget.kodePosko,
      );
      final reqPosko = await _permintaanRepo.ambilSemua(
        kodePosko: widget.kodePosko,
      );
      final aktif = reqPosko.where((r) => r.status != 'Selesai').toList();
      if (!mounted) return;
      setState(() {
        _riwayat = list;
        _permintaanAktif = aktif;
        if (_idPermintaanTerpilih != null &&
            !aktif.any((r) => r.id == _idPermintaanTerpilih)) {
          _idPermintaanTerpilih = null;
        }
        _loadingRiwayat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingRiwayat = false;
        _errorRiwayat = 'Gagal memuat riwayat POD: $e';
      });
    }
  }

  Future<void> _rekamLokasi() async {
    final posko = Posko.cariByKode(widget.kodePosko);
    final hasil = await _layananLokasi.ambilLokasiSaatIni(
      fallbackLat: posko.latitude,
      fallbackLng: posko.longitude,
    );
    if (!mounted) return;
    setState(() {
      _lat = hasil.latitude;
      _lng = hasil.longitude;
      _infoLokasi =
          '${hasil.latitude.toStringAsFixed(5)}, ${hasil.longitude.toStringAsFixed(5)} (${hasil.keterangan})';
    });
  }

  Future<void> _ambilFoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 70,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _fotoBase64 = base64Encode(bytes));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kamera/galeri tidak tersedia di perangkat ini.'),
        ),
      );
    }
  }

  Future<void> _simpanPod() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sedangProses = true);

    PermintaanDarurat? reqTerpilih;
    if (_idPermintaanTerpilih != null) {
      for (final r in _permintaanAktif) {
        if (r.id == _idPermintaanTerpilih) {
          reqTerpilih = r;
          break;
        }
      }
    }

    final posko = Posko.cariByKode(widget.kodePosko);
    final pod = SerahTerima(
      nomorManifest: _manifestCtrl.text.trim().toUpperCase(),
      kodePosko: widget.kodePosko,
      penerima: _penerimaCtrl.text.trim(),
      rincianBarang: _rincianCtrl.text.trim(),
      latitude: _lat ?? posko.latitude,
      longitude: _lng ?? posko.longitude,
      fotoBuktiBase64: _fotoBase64,
      kodeRequest: reqTerpilih?.kodeRequest,
    );

    await _repo.simpan(pod);
    if (reqTerpilih?.id != null) {
      await _permintaanRepo.ubahStatus(reqTerpilih!.id!, 'Selesai');
    }
    if (!mounted) return;
    _penerimaCtrl.clear();
    _rincianCtrl.clear();
    setState(() {
      _fotoBase64 = null;
      _idPermintaanTerpilih = null;
      _sedangProses = false;
      _manifestCtrl.text = _buatNomorManifestBaru();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          reqTerpilih != null
              ? 'Bukti POD tersimpan & permintaan ${reqTerpilih.kodeRequest} ditandai Selesai.'
              : 'Bukti Serah Terima (POD) tersimpan lokal.',
        ),
      ),
    );
    await _muatRiwayat();
  }

  Future<void> _hapusPod(SerahTerima pod) async {
    if (pod.id == null) return;
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Bukti Serah Terima?'),
        content: Text(
          'Data POD ${pod.nomorManifest} (${pod.penerima}) akan dihapus dari penyimpanan lokal.',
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
    await _repo.hapus(pod.id!);
    await _muatRiwayat();
  }

  void _tampilkanPratinjauFoto(SerahTerima pod) {
    if (pod.fotoBuktiBase64 == null) return;
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(pod.nomorManifest),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Image.memory(
              base64Decode(pod.fotoBuktiBase64!),
              fit: BoxFit.contain,
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Penerima: ${pod.penerima}\n${pod.rincianBarang}',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bolehHapus = Preferensi.dapatHapusData(widget.peranPetugas);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Serah Terima (POD)'),
        actions: [
          IconButton(
            icon: Icon(_semuaPosko ? Icons.public : Icons.location_on),
            tooltip: _semuaPosko
                ? 'Menampilkan Semua Posko'
                : 'Hanya Posko ${widget.kodePosko}',
            onPressed: () {
              setState(() => _semuaPosko = !_semuaPosko);
              _muatRiwayat();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _manifestCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nomor Manifest Pengiriman',
                    hintText: 'Format: MNF-2026-1001',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Nomor manifest wajib diisi';
                    }
                    if (!SerahTerima.isManifestValid(v)) {
                      return 'Format harus MNF-YYYY-NNNN';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int?>(
                  key: ValueKey(_idPermintaanTerpilih),
                  initialValue: _idPermintaanTerpilih,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Tautkan Permintaan Darurat (Opsional)',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Tidak ditautkan'),
                    ),
                    ..._permintaanAktif.map(
                      (r) => DropdownMenuItem<int?>(
                        value: r.id,
                        child: Text(
                          '${r.kodeRequest} — ${r.namaKebutuhan} (${r.jumlahDiminta})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() => _idPermintaanTerpilih = val);
                    if (val != null && _rincianCtrl.text.trim().isEmpty) {
                      final req = _permintaanAktif.firstWhere(
                        (r) => r.id == val,
                      );
                      _rincianCtrl.text =
                          '${req.jumlahDiminta} unit ${req.namaKebutuhan}';
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _penerimaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Koordinator Penerima',
                    hintText: 'Misal: Bapak Ahmad (Koordinator)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama penerima wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _rincianCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Rincian Barang & Jumlah Riil',
                    hintText: 'Misal: 10 karung Beras 5 kg, 5 dus Air Mineral',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Rincian barang wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.my_location),
                    title: const Text('Koordinat GPS Serah Terima'),
                    subtitle: Text(_infoLokasi),
                    trailing: IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: _rekamLokasi,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _ambilFoto(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Ambil Foto'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _ambilFoto(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Dari Galeri'),
                      ),
                    ),
                  ],
                ),
                if (_fotoBase64 != null) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      base64Decode(_fotoBase64!),
                      height: 160,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _sedangProses ? null : _simpanPod,
                  icon: const Icon(Icons.verified_outlined),
                  label: Text(
                    _sedangProses ? 'Menyimpan...' : 'Simpan Bukti Serah Terima',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Riwayat Serah Terima (${_riwayat.length})',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (_loadingRiwayat)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_errorRiwayat != null)
            StatusTampilan.gagal(
              pesan: _errorRiwayat!,
              onCobaLagi: _muatRiwayat,
            )
          else if (_riwayat.isEmpty)
            StatusTampilan.kosong(
              judul: 'Belum Ada Riwayat POD',
              subjudul: 'Bukti serah terima yang disimpan akan tampil di sini.',
            )
          else
            ..._riwayat.map(
              (pod) => Card(
                child: ListTile(
                  onTap: pod.fotoBuktiBase64 != null
                      ? () => _tampilkanPratinjauFoto(pod)
                      : null,
                  leading: pod.fotoBuktiBase64 != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            base64Decode(pod.fotoBuktiBase64!),
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                          ),
                        )
                      : const CircleAvatar(
                          child: Icon(Icons.assignment_turned_in_outlined),
                        ),
                  title: Text('${pod.nomorManifest} • ${pod.kodePosko}'),
                  subtitle: Text(
                    'Penerima: ${pod.penerima}\n'
                    '${pod.rincianBarang}'
                    '${pod.kodeRequest != null ? " (${pod.kodeRequest})" : ""}\n'
                    'GPS: ${pod.latitude.toStringAsFixed(4)}, ${pod.longitude.toStringAsFixed(4)}',
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        pod.tersinkron ? Icons.cloud_done : Icons.cloud_off,
                        color: pod.tersinkron ? Colors.green : Colors.orange,
                      ),
                      if (bolehHapus && pod.id != null) ...[
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          tooltip: 'Hapus POD',
                          onPressed: () => _hapusPod(pod),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
