class PermintaanDarurat {
  final int? id;
  final String kodeRequest;
  final String kodePosko;
  final String namaKebutuhan;
  final int jumlahDiminta;
  final String prioritas;
  final String status;
  final String catatan;
  final DateTime tanggalBuat;
  final bool tersinkron;

  static const List<String> daftarPrioritas = ['Kritis', 'Tinggi', 'Normal'];
  static const List<String> daftarStatus = ['Menunggu', 'Dikirim', 'Selesai'];

  static final RegExp formatKodeRegex = RegExp(r'^REQ-\d{4}-\d{4}$');

  PermintaanDarurat({
    this.id,
    required this.kodeRequest,
    required this.kodePosko,
    required this.namaKebutuhan,
    required this.jumlahDiminta,
    required this.prioritas,
    this.status = 'Menunggu',
    this.catatan = '',
    DateTime? tanggalBuat,
    this.tersinkron = false,
  }) : tanggalBuat = tanggalBuat ?? DateTime.now();

  static bool isKodeValid(String kode) => formatKodeRegex.hasMatch(kode.trim());

  PermintaanDarurat copyWith({
    int? id,
    String? kodeRequest,
    String? kodePosko,
    String? namaKebutuhan,
    int? jumlahDiminta,
    String? prioritas,
    String? status,
    String? catatan,
    DateTime? tanggalBuat,
    bool? tersinkron,
  }) {
    return PermintaanDarurat(
      id: id ?? this.id,
      kodeRequest: kodeRequest ?? this.kodeRequest,
      kodePosko: kodePosko ?? this.kodePosko,
      namaKebutuhan: namaKebutuhan ?? this.namaKebutuhan,
      jumlahDiminta: jumlahDiminta ?? this.jumlahDiminta,
      prioritas: prioritas ?? this.prioritas,
      status: status ?? this.status,
      catatan: catatan ?? this.catatan,
      tanggalBuat: tanggalBuat ?? this.tanggalBuat,
      tersinkron: tersinkron ?? this.tersinkron,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'kodeRequest': kodeRequest,
      'kodePosko': kodePosko,
      'namaKebutuhan': namaKebutuhan,
      'jumlahDiminta': jumlahDiminta,
      'prioritas': prioritas,
      'status': status,
      'catatan': catatan,
      'tanggalBuat': tanggalBuat.toIso8601String(),
      'tersinkron': tersinkron,
    };
  }

  factory PermintaanDarurat.fromMap(Map<String, dynamic> map, {int? id}) {
    return PermintaanDarurat(
      id: id ?? (map['id'] as num?)?.toInt(),
      kodeRequest: map['kodeRequest'] as String? ?? '',
      kodePosko: map['kodePosko'] as String? ?? '',
      namaKebutuhan: map['namaKebutuhan'] as String? ?? '',
      jumlahDiminta: (map['jumlahDiminta'] as num?)?.toInt() ?? 1,
      prioritas: map['prioritas'] as String? ?? 'Normal',
      status: map['status'] as String? ?? 'Menunggu',
      catatan: map['catatan'] as String? ?? '',
      tanggalBuat: map['tanggalBuat'] != null
          ? DateTime.tryParse(map['tanggalBuat'] as String) ?? DateTime.now()
          : DateTime.now(),
      tersinkron: map['tersinkron'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    final data = toMap();
    if (id != null) {
      data['id'] = id;
    }
    return data;
  }

  factory PermintaanDarurat.fromJson(Map<String, dynamic> json) =>
      PermintaanDarurat.fromMap(json);
}
