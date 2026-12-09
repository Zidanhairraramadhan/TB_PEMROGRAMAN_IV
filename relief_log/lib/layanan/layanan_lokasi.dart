import 'package:geolocator/geolocator.dart';

class HasilLokasi {
  final double latitude;
  final double longitude;
  final bool dariGpsAsli;
  final String keterangan;

  const HasilLokasi({
    required this.latitude,
    required this.longitude,
    required this.dariGpsAsli,
    required this.keterangan,
  });
}

class LayananLokasi {
  Future<HasilLokasi> ambilLokasiSaatIni({
    double fallbackLat = -6.8224,
    double fallbackLng = 107.1396,
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return HasilLokasi(
          latitude: fallbackLat,
          longitude: fallbackLng,
          dariGpsAsli: false,
          keterangan: 'Layanan GPS nonaktif, menggunakan koordinat posko.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return HasilLokasi(
            latitude: fallbackLat,
            longitude: fallbackLng,
            dariGpsAsli: false,
            keterangan: 'Izin lokasi ditolak, menggunakan koordinat posko.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return HasilLokasi(
          latitude: fallbackLat,
          longitude: fallbackLng,
          dariGpsAsli: false,
          keterangan:
              'Izin lokasi ditolak permanen, menggunakan koordinat posko.',
        );
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      return HasilLokasi(
        latitude: pos.latitude,
        longitude: pos.longitude,
        dariGpsAsli: true,
        keterangan: 'Koordinat GPS akurat terekam.',
      );
    } catch (_) {
      return HasilLokasi(
        latitude: fallbackLat,
        longitude: fallbackLng,
        dariGpsAsli: false,
        keterangan: 'GPS tidak tersedia di perangkat, memakai titik posko.',
      );
    }
  }

  double hitungJarakKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final meters = Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
    return meters / 1000.0;
  }
}
