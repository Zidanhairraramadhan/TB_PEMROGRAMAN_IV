import 'package:flutter/material.dart';

class StatusTampilan extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String subjudul;
  final VoidCallback? onCobaLagi;
  final Color? warnaIkon;

  const StatusTampilan({
    super.key,
    required this.ikon,
    required this.judul,
    required this.subjudul,
    this.onCobaLagi,
    this.warnaIkon,
  });

  factory StatusTampilan.kosong({
    Key? key,
    required String judul,
    required String subjudul,
  }) {
    return StatusTampilan(
      key: key,
      ikon: Icons.inbox_outlined,
      judul: judul,
      subjudul: subjudul,
    );
  }

  factory StatusTampilan.gagal({
    Key? key,
    required String pesan,
    required VoidCallback onCobaLagi,
  }) {
    return StatusTampilan(
      key: key,
      ikon: Icons.error_outline_rounded,
      judul: 'Gagal Memuat Data',
      subjudul: pesan,
      onCobaLagi: onCobaLagi,
      warnaIkon: Colors.redAccent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              ikon,
              size: 56,
              color: warnaIkon ?? cs.outline,
            ),
            const SizedBox(height: 12),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              subjudul,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (onCobaLagi != null) ...[
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: onCobaLagi,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
