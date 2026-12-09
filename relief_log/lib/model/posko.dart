class Posko {
  final String kodePosko;
  final String namaPosko;
  final String kecamatan;
  final int jumlahPengungsi;
  final double latitude;
  final double longitude;
  final bool isGudangInduk;

  const Posko({
    required this.kodePosko,
    required this.namaPosko,
    required this.kecamatan,
    required this.jumlahPengungsi,
    required this.latitude,
    required this.longitude,
    this.isGudangInduk = false,
  });

  Posko copyWith({
    String? kodePosko,
    String? namaPosko,
    String? kecamatan,
    int? jumlahPengungsi,
    double? latitude,
    double? longitude,
    bool? isGudangInduk,
  }) {
    return Posko(
      kodePosko: kodePosko ?? this.kodePosko,
      namaPosko: namaPosko ?? this.namaPosko,
      kecamatan: kecamatan ?? this.kecamatan,
      jumlahPengungsi: jumlahPengungsi ?? this.jumlahPengungsi,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isGudangInduk: isGudangInduk ?? this.isGudangInduk,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'kodePosko': kodePosko,
      'namaPosko': namaPosko,
      'kecamatan': kecamatan,
      'jumlahPengungsi': jumlahPengungsi,
      'latitude': latitude,
      'longitude': longitude,
      'isGudangInduk': isGudangInduk,
    };
  }

  factory Posko.fromMap(Map<String, dynamic> map) {
    return Posko(
      kodePosko: map['kodePosko'] as String? ?? '',
      namaPosko: map['namaPosko'] as String? ?? '',
      kecamatan: map['kecamatan'] as String? ?? '',
      jumlahPengungsi: (map['jumlahPengungsi'] as num?)?.toInt() ?? 0,
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      isGudangInduk: map['isGudangInduk'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => toMap();

  factory Posko.fromJson(Map<String, dynamic> json) => Posko.fromMap(json);

  static const List<Posko> daftarPoskoDefault = [
    Posko(
      kodePosko: 'BPBD-INDUK-01',
      namaPosko: 'Gudang Induk BPBD Cianjur',
      kecamatan: 'Cianjur',
      jumlahPengungsi: 0,
      latitude: -6.8168,
      longitude: 107.1425,
      isGudangInduk: true,
    ),
    Posko(
      kodePosko: 'PSK-CJR-01',
      namaPosko: 'Posko Utama Cianjur Kota',
      kecamatan: 'Cianjur',
      jumlahPengungsi: 340,
      latitude: -6.8224,
      longitude: 107.1396,
    ),
    Posko(
      kodePosko: 'PSK-CUG-02',
      namaPosko: 'Posko Lapangan Cugenang',
      kecamatan: 'Cugenang',
      jumlahPengungsi: 520,
      latitude: -6.7985,
      longitude: 107.0812,
    ),
    Posko(
      kodePosko: 'PSK-WRS-03',
      namaPosko: 'Posko Pengungsian Warungkondang',
      kecamatan: 'Warungkondang',
      jumlahPengungsi: 280,
      latitude: -6.8510,
      longitude: 107.1015,
    ),
    Posko(
      kodePosko: 'PSK-KRD-04',
      namaPosko: 'Posko Terpadu Karangtengah',
      kecamatan: 'Karangtengah',
      jumlahPengungsi: 195,
      latitude: -6.8092,
      longitude: 107.1840,
    ),
  ];

  static Posko cariByKode(String kode) {
    return daftarPoskoDefault.firstWhere(
      (p) => p.kodePosko == kode,
      orElse: () => daftarPoskoDefault[1],
    );
  }
}
