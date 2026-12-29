import 'package:flutter/material.dart';
import 'efek.dart';
import 'fitur/daftar_fitur.dart';
import 'fitur/pengaturan.dart';
import 'setelan.dart';
import 'update.dart';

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

/// Ikon fitur besar dengan warna sendiri.
class IkonFitur extends StatelessWidget {
  const IkonFitur({super.key, required this.id, this.sisi = 68});
  final String id;
  final double sisi;

  @override
  Widget build(BuildContext context) {
    final i = menuAwal.indexOf(id);
    // sudut emas, supaya warna antar fitur berjauhan
    final sudut = ((i < 0 ? 0 : i) * 137.508 + 210) % 360;
    final warna = [
      HSLColor.fromAHSL(1, sudut, 0.75, 0.62).toColor(),
      HSLColor.fromAHSL(1, (sudut + 25) % 360, 0.7, 0.4).toColor(),
    ];
    return Container(
      width: sisi,
      height: sisi,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(sisi * 0.3),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: warna,
        ),
        boxShadow: [
          BoxShadow(
            color: warna[1].withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(daftarFitur[id]!.ikon,
          size: sisi * 0.6, color: Colors.white),
    );
  }
}

/// Tombol gerigi, diberi titik merah kalau ada update.
class TombolPengaturan extends StatelessWidget {
  const TombolPengaturan({super.key, required this.setelan});
  final Setelan setelan;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: adaUpdate,
      builder: (_, ada, __) => IconButton(
        tooltip: 'Pengaturan',
        icon: Badge(
          isLabelVisible: ada,
          smallSize: 10,
          child: const Icon(Icons.settings_rounded),
        ),
        onPressed: () => bukaPengaturan(context, setelan),
      ),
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
    final bintang = setelan.favorit.contains(id);
    return Card(
      child: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            child: Tekan(
              onTap: () => bukaFitur(context, setelan, id),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IkonFitur(id: id),
                    const SizedBox(height: 12),
                    Text(
                      fitur.judul,
                      style: tema.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fitur.info,
                      style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: IconButton(
              tooltip: 'Bintangi',
              icon: Icon(
                bintang ? Icons.star_rounded : Icons.star_border_rounded,
                color: bintang
                    ? Colors.amber
                    : tema.colorScheme.onSurfaceVariant,
              ),
              onPressed: () async {
                final pesan = ScaffoldMessenger.of(context);
                if (!await setelan.ubahFavorit(id)) {
                  pesan.showSnackBar(
                      const SnackBar(content: Text('Maksimal 6 bintang')));
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
