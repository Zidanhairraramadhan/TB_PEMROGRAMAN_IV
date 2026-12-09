import 'package:flutter/material.dart';

class BannerSinkronisasi extends StatelessWidget {
  final int jumlahBelumSinkron;
  final bool sedangSinkron;
  final VoidCallback onSinkronkan;

  const BannerSinkronisasi({
    super.key,
    required this.jumlahBelumSinkron,
    required this.sedangSinkron,
    required this.onSinkronkan,
  });

  @override
  Widget build(BuildContext context) {
    final adaPending = jumlahBelumSinkron > 0;
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: adaPending
            ? Colors.amber.withValues(alpha: 0.16)
            : cs.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: adaPending ? Colors.amber.shade700 : cs.primary,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            adaPending ? Icons.cloud_upload_outlined : Icons.cloud_done_outlined,
            color: adaPending ? Colors.amber.shade900 : cs.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  adaPending
                      ? '$jumlahBelumSinkron data lokal belum tersinkron'
                      : 'Semua data lokal tersinkron',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  adaPending
                      ? 'Mode Offline-First aktif. Aman di Sembast DB.'
                      : 'Siap menerima transaksi baru di posko.',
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
