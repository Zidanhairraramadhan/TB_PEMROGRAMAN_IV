import 'package:flutter/material.dart';
import '../model/permintaan_darurat.dart';

class KartuPermintaan extends StatelessWidget {
  final PermintaanDarurat permintaan;
  final ValueChanged<String>? onUbahStatus;
  final VoidCallback? onHapus;
  final List<String>? daftarStatusDiizinkan;

  const KartuPermintaan({
    super.key,
    required this.permintaan,
    this.onUbahStatus,
    this.onHapus,
    this.daftarStatusDiizinkan,
  });

  Color _warnaPrioritas(BuildContext context, String prioritas) {
    switch (prioritas) {
      case 'Kritis':
        return Theme.of(context).colorScheme.error;
      case 'Tinggi':
        return Colors.orange.shade700;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  Color _warnaStatus(String status) {
    switch (status) {
      case 'Selesai':
        return Colors.green.shade700;
      case 'Dikirim':
        return Colors.blue.shade700;
      default:
        return Colors.amber.shade800;
    }
  }

  @override
  Widget build(BuildContext context) {
    final warnaPrio = _warnaPrioritas(context, permintaan.prioritas);
    final warnaStat = _warnaStatus(permintaan.status);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: warnaPrio.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    permintaan.prioritas.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: warnaPrio,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  permintaan.kodeRequest,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: warnaStat.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    permintaan.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: warnaStat,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${permintaan.namaKebutuhan} (${permintaan.jumlahDiminta} unit)',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (permintaan.catatan.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                permintaan.catatan,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  permintaan.tersinkron ? Icons.cloud_done : Icons.cloud_off,
                  size: 16,
                  color: permintaan.tersinkron ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 6),
                Text(
                  'Posko ${permintaan.kodePosko}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                if (onHapus != null)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    tooltip: 'Hapus permintaan',
                    color: Theme.of(context).colorScheme.error,
                    onPressed: onHapus,
                    visualDensity: VisualDensity.compact,
                  ),
                if (onUbahStatus != null && permintaan.status != 'Selesai')
                  PopupMenuButton<String>(
                    onSelected: onUbahStatus,
                    itemBuilder: (_) =>
                        (daftarStatusDiizinkan ?? PermintaanDarurat.daftarStatus)
                            .map(
                              (s) => PopupMenuItem(
                                value: s,
                                child: Text('Ubah ke $s'),
                              ),
                            )
                            .toList(),
                    child: const Chip(
                      label: Text('Update Status'),
                      avatar: Icon(Icons.sync_alt, size: 16),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
