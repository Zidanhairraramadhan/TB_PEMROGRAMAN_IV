class StokPosko {
  final int? id;
  final String kodeBarang;
  final String namaBarang;
  final String kategori;
  final String satuan;
  final String kodePosko;
  final int jumlah;
  final int ambangMinimum;
  final DateTime diperbaruiPada;
  final bool tersinkron;
  final bool pernahSinkron;

  static const List<String> daftarKategori = [
    'Pangan',
    'Medis',
    'Sandang',
    'Hunian/Tenda',
    'Air Bersih',
  ];

  static const List<String> daftarSatuan = [
    'karung',
    'dus',
    'paket',
    'buah',
    'unit',
  ];

  StokPosko({
    this.id,
    required this.kodeBarang,
    required this.namaBarang,
    required this.kategori,
    required this.satuan,
    required this.kodePosko,
    required int jumlah,
    required this.ambangMinimum,
    DateTime? diperbaruiPada,
    this.tersinkron = false,
    bool? pernahSinkron,
  })  : assert(jumlah >= 0, 'Jumlah stok tidak boleh negatif'),
        jumlah = jumlah < 0 ? 0 : jumlah,
        diperbaruiPada = diperbaruiPada ?? DateTime.now(),
        pernahSinkron = pernahSinkron ?? tersinkron;

  bool get isKritis => jumlah <= ambangMinimum;

  StokPosko copyWith({
    int? id,
    String? kodeBarang,
    String? namaBarang,
    String? kategori,
    String? satuan,
    String? kodePosko,
    int? jumlah,
    int? ambangMinimum,
    DateTime? diperbaruiPada,
    bool? tersinkron,
    bool? pernahSinkron,
  }) {
    return StokPosko(
      id: id ?? this.id,
      kodeBarang: kodeBarang ?? this.kodeBarang,
      namaBarang: namaBarang ?? this.namaBarang,
      kategori: kategori ?? this.kategori,
      satuan: satuan ?? this.satuan,
      kodePosko: kodePosko ?? this.kodePosko,
      jumlah: jumlah ?? this.jumlah,
      ambangMinimum: ambangMinimum ?? this.ambangMinimum,
      diperbaruiPada: diperbaruiPada ?? this.diperbaruiPada,
      tersinkron: tersinkron ?? this.tersinkron,
      pernahSinkron: pernahSinkron ?? this.pernahSinkron,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'kodeBarang': kodeBarang,
      'namaBarang': namaBarang,
      'kategori': kategori,
      'satuan': satuan,
      'kodePosko': kodePosko,
      'jumlah': jumlah,
      'ambangMinimum': ambangMinimum,
      'diperbaruiPada': diperbaruiPada.toIso8601String(),
      'tersinkron': tersinkron,
      'pernahSinkron': pernahSinkron,
    };
  }

  factory StokPosko.fromMap(Map<String, dynamic> map, {int? id}) {
    final parsedJumlah = (map['jumlah'] as num?)?.toInt() ?? 0;
    final sudahSinkron = map['tersinkron'] as bool? ?? false;
    return StokPosko(
      id: id ?? (map['id'] as num?)?.toInt(),
      kodeBarang: map['kodeBarang'] as String? ?? '',
      namaBarang: map['namaBarang'] as String? ?? '',
      kategori: map['kategori'] as String? ?? 'Pangan',
      satuan: map['satuan'] as String? ?? 'paket',
      kodePosko: map['kodePosko'] as String? ?? '',
      jumlah: parsedJumlah < 0 ? 0 : parsedJumlah,
      ambangMinimum: (map['ambangMinimum'] as num?)?.toInt() ?? 5,
      diperbaruiPada: map['diperbaruiPada'] != null
          ? DateTime.tryParse(map['diperbaruiPada'] as String) ?? DateTime.now()
          : DateTime.now(),
      tersinkron: sudahSinkron,
      pernahSinkron: (map['pernahSinkron'] as bool?) ?? sudahSinkron,
    );
  }

  Map<String, dynamic> toJson() {
    final data = toMap();
    if (id != null) {
      data['id'] = id;
    }
    return data;
  }

  factory StokPosko.fromJson(Map<String, dynamic> json) =>
      StokPosko.fromMap(json);
}
