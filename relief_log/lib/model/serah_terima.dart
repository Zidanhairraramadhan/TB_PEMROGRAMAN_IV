class SerahTerima {
  final int? id;
  final String nomorManifest;
  final String kodePosko;
  final String penerima;
  final String rincianBarang;
  final double latitude;
  final double longitude;
  final String? fotoBuktiBase64;
  final String? kodeRequest;
  final DateTime waktuTerima;
  final bool tersinkron;

  static final RegExp formatManifestRegex = RegExp(r'^MNF-\d{4}-\d{4}$');

  static bool isManifestValid(String kode) =>
      formatManifestRegex.hasMatch(kode.trim().toUpperCase());

  SerahTerima({
    this.id,
    required this.nomorManifest,
    required this.kodePosko,
    required this.penerima,
    required this.rincianBarang,
    required this.latitude,
    required this.longitude,
    this.fotoBuktiBase64,
    this.kodeRequest,
    DateTime? waktuTerima,
    this.tersinkron = false,
  }) : waktuTerima = waktuTerima ?? DateTime.now();

  SerahTerima copyWith({
    int? id,
    String? nomorManifest,
    String? kodePosko,
    String? penerima,
    String? rincianBarang,
    double? latitude,
    double? longitude,
    String? fotoBuktiBase64,
    String? kodeRequest,
    DateTime? waktuTerima,
    bool? tersinkron,
  }) {
    return SerahTerima(
      id: id ?? this.id,
      nomorManifest: nomorManifest ?? this.nomorManifest,
      kodePosko: kodePosko ?? this.kodePosko,
      penerima: penerima ?? this.penerima,
      rincianBarang: rincianBarang ?? this.rincianBarang,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      fotoBuktiBase64: fotoBuktiBase64 ?? this.fotoBuktiBase64,
      kodeRequest: kodeRequest ?? this.kodeRequest,
      waktuTerima: waktuTerima ?? this.waktuTerima,
      tersinkron: tersinkron ?? this.tersinkron,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nomorManifest': nomorManifest,
      'kodePosko': kodePosko,
      'penerima': penerima,
      'rincianBarang': rincianBarang,
      'latitude': latitude,
      'longitude': longitude,
      'fotoBuktiBase64': fotoBuktiBase64,
      'kodeRequest': kodeRequest,
      'waktuTerima': waktuTerima.toIso8601String(),
      'tersinkron': tersinkron,
    };
  }

  factory SerahTerima.fromMap(Map<String, dynamic> map, {int? id}) {
    return SerahTerima(
      id: id ?? (map['id'] as num?)?.toInt(),
      nomorManifest: map['nomorManifest'] as String? ?? '',
      kodePosko: map['kodePosko'] as String? ?? '',
      penerima: map['penerima'] as String? ?? '',
      rincianBarang: map['rincianBarang'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      fotoBuktiBase64: map['fotoBuktiBase64'] as String?,
      kodeRequest: map['kodeRequest'] as String?,
      waktuTerima: map['waktuTerima'] != null
          ? DateTime.tryParse(map['waktuTerima'] as String) ?? DateTime.now()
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

  factory SerahTerima.fromJson(Map<String, dynamic> json) =>
      SerahTerima.fromMap(json);
}
