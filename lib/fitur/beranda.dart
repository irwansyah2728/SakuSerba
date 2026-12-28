import 'package:flutter/material.dart';
import '../setelan.dart';
import '../tema.dart';
import '../widget_bersama.dart';
import 'daftar_fitur.dart';
import 'pengaturan.dart';

class Beranda extends StatelessWidget {
  const Beranda({super.key, required this.setelan});
  final Setelan setelan;

  String get sapaan {
    final jam = DateTime.now().hour;
    if (jam < 11) return 'Selamat pagi';
    if (jam < 15) return 'Selamat siang';
    if (jam < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              LogoPengguna(setelan.logo),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  setelan.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                tooltip: 'Pengaturan',
                icon: const Icon(Icons.settings_rounded),
                onPressed: () => bukaPengaturan(context, setelan),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            '$sapaan 👋',
            style: tema.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [navy, royal]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Serba ada di saku',
                  style: TextStyle(
                    color: emas,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Bikin sertifikat, simpan catatan, dan pilih menu makan. '
                  'Semua bisa tanpa internet.',
                  style: TextStyle(color: Colors.white, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text('Fitur utama', style: tema.textTheme.titleMedium),
              ),
              TextButton.icon(
                onPressed: () => bukaPengaturan(context, setelan),
                icon: const Icon(Icons.swap_vert_rounded),
                label: const Text('Atur urutan'),
              ),
            ],
          ),
          GridView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 240,
              mainAxisExtent: 112 + MediaQuery.textScalerOf(context).scale(80),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            children: [
              for (final id in setelan.urutan)
                Card(
                  child: InkWell(
                    onTap: () => bukaFitur(context, setelan, id),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: tema.colorScheme.primaryContainer,
                            foregroundColor:
                                tema.colorScheme.onPrimaryContainer,
                            child: Icon(daftarFitur[id]!.ikon),
                          ),
                          const Spacer(),
                          Text(
                            daftarFitur[id]!.judul,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tema.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            daftarFitur[id]!.info,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: tema.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
