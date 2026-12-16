import 'package:flutter/material.dart';
import '../model/stok_posko.dart';

class KartuStok extends StatelessWidget {
  final StokPosko stok;
  final VoidCallback? onTambah;
  final VoidCallback? onKurang;
  final VoidCallback? onEdit;

  const KartuStok({
    super.key,
    required this.stok,
    this.onTambah,
    this.onKurang,
    this.onEdit,
  });

  IconData _ikonKategori(String kategori) {
    switch (kategori) {
      case 'Pangan':
        return Icons.rice_bowl_outlined;
      case 'Medis':
        return Icons.medical_services_outlined;
      case 'Sandang':
        return Icons.checkroom_outlined;
      case 'Hunian/Tenda':
        return Icons.holiday_village_outlined;
      case 'Air Bersih':
        return Icons.water_drop_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final kritis = stok.isKritis;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: kritis ? cs.error.withValues(alpha: 0.6) : cs.outlineVariant,
          width: kritis ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: kritis
                        ? cs.errorContainer
                        : cs.primaryContainer,
                    child: Icon(
                      _ikonKategori(stok.kategori),
                      color: kritis
                          ? cs.onErrorContainer
                          : cs.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stok.namaBarang,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${stok.kodeBarang} • ${stok.kategori}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (kritis)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: cs.errorContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'STOK KRITIS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: cs.onErrorContainer,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    stok.tersinkron ? Icons.cloud_done : Icons.cloud_off,
                    size: 16,
                    color: stok.tersinkron ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    stok.tersinkron ? 'Tersinkron' : 'Lokal (Belum Sinkron)',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  if (onKurang != null)
                    IconButton.outlined(
                      icon: const Icon(Icons.remove, size: 18),
                      tooltip: 'Kurangi stok',
                      onPressed: stok.jumlah > 0 ? onKurang : null,
                      visualDensity: VisualDensity.compact,
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '${stok.jumlah} ${stok.satuan}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: kritis ? cs.error : cs.onSurface,
                          ),
                    ),
                  ),
                  if (onTambah != null)
                    IconButton.filledTonal(
                      icon: const Icon(Icons.add, size: 18),
                      tooltip: 'Tambah stok',
                      onPressed: onTambah,
                      visualDensity: VisualDensity.compact,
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
