import 'package:flutter/material.dart';

class BannerSinkronisasi extends StatelessWidget {
  final int jumlahBelumSinkron;
  final bool sedangSinkron;
  final bool modeLuring;
  final VoidCallback onSinkronkan;

  const BannerSinkronisasi({
    super.key,
    required this.jumlahBelumSinkron,
    required this.sedangSinkron,
    this.modeLuring = false,
    required this.onSinkronkan,
  });

  @override
  Widget build(BuildContext context) {
    final adaPending = jumlahBelumSinkron > 0;
    final cs = Theme.of(context).colorScheme;

    final Color bgColor;
    final Color borderColor;
    final Color iconColor;
    final IconData iconData;
    final String judul;
    final String subjudul;

    if (modeLuring) {
      bgColor = cs.errorContainer.withValues(alpha: 0.45);
      borderColor = cs.error;
      iconColor = cs.error;
      iconData = Icons.wifi_off_rounded;
      judul = adaPending
          ? 'Mode Luring • $jumlahBelumSinkron data belum sinkron'
          : 'Mode Luring Aktif';
      subjudul = 'Tidak ada koneksi server. Aplikasi berjalan penuh via Sembast.';
    } else if (adaPending) {
      bgColor = Colors.amber.withValues(alpha: 0.16);
      borderColor = Colors.amber.shade700;
      iconColor = Colors.amber.shade900;
      iconData = Icons.cloud_upload_outlined;
      judul = '$jumlahBelumSinkron data lokal belum tersinkron';
      subjudul = 'Mode Offline-First aktif. Aman di Sembast DB.';
    } else {
      bgColor = cs.primaryContainer.withValues(alpha: 0.45);
      borderColor = cs.primary;
      iconColor = cs.primary;
      iconData = Icons.cloud_done_outlined;
      judul = 'Semua data lokal tersinkron';
      subjudul = 'Siap menerima transaksi baru di posko.';
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        children: [
          Icon(iconData, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  subjudul,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonalIcon(
            onPressed: sedangSinkron ? null : onSinkronkan,
            icon: sedangSinkron
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync, size: 18),
            label: Text(sedangSinkron ? 'Proses...' : 'Sinkronkan'),
          ),
        ],
      ),
    );
  }
}
