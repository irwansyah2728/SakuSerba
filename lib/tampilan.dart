import 'package:flutter/material.dart';
import 'fitur/daftar_fitur.dart';
import 'setelan.dart';

/// Latar dengan cahaya warna tema di pojok kanan atas.
class Latar extends StatelessWidget {
  const Latar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: skema.surface,
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1.1,
          colors: [skema.primary.withValues(alpha: 0.28), skema.surface],
        ),
      ),
      child: child,
    );
  }
}

class KartuFitur extends StatelessWidget {
  const KartuFitur({super.key, required this.setelan, required this.id});
  final Setelan setelan;
  final String id;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final fitur = daftarFitur[id]!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        child: InkWell(
          onTap: () => bukaFitur(context, setelan, id),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: tema.colorScheme.primary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(fitur.ikon, color: tema.colorScheme.primary),
                ),
                const SizedBox(height: 14),
                Text(
                  fitur.judul,
                  style: tema.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  fitur.info,
                  style: tema.textTheme.bodyMedium
                      ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
