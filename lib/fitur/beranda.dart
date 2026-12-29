import 'package:flutter/material.dart';
import '../setelan.dart';
import '../tampilan.dart';
import 'bantuan.dart';
import 'daftar_fitur.dart';
import 'pengaturan.dart';

class Beranda extends StatefulWidget {
  const Beranda({super.key, required this.setelan});
  final Setelan setelan;

  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  String cari = '';

  static const aksi = {
    'ai': 'Tanya AI',
    'sertifikat': 'Buat sertifikat',
    'qr': 'Scan QR',
    'fotopdf': 'Gabung foto',
    'keuangan': 'Catat uang',
  };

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
    final setelan = widget.setelan;
    final judul = tema.textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.w800);
    final favorit = setelan.favorit;
    final cepat = favorit.isEmpty
        ? aksi
        : {for (final id in favorit) id: daftarFitur[id]!.judul};
    final tampil = setelan.urutan.where((id) {
      final f = daftarFitur[id]!;
      return '${f.judul} ${f.info}'.toLowerCase().contains(cari.toLowerCase());
    }).toList();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Image.asset('assets/logo.png', width: 46, height: 46),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => cari = v),
                  decoration: const InputDecoration(
                    hintText: 'Cari fitur',
                    isDense: true,
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                tooltip: 'Bantuan',
                icon: const Icon(Icons.question_mark_rounded),
                onPressed: () => bukaBantuan(context, setelan),
              ),
              IconButton.filledTonal(
                tooltip: 'Pengaturan',
                icon: const Icon(Icons.settings_rounded),
                onPressed: () => bukaPengaturan(context, setelan),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text(
            '$sapaan 👋',
            style: tema.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text('Pilih fitur untuk mulai.'),
          if (cari.isEmpty) ...[
            const SizedBox(height: 24),
            Text('Aksi cepat', style: judul),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final a in cepat.entries)
                  ActionChip(
                    avatar: Icon(daftarFitur[a.key]!.ikon,
                        color: tema.colorScheme.primary),
                    label: Text(a.value),
                    padding: const EdgeInsets.all(10),
                    shape: const StadiumBorder(),
                    onPressed: () => bukaFitur(context, setelan, a.key),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          Text('Semua fitur', style: judul),
          const SizedBox(height: 12),
          if (tampil.isEmpty) const Text('Fitur tidak ditemukan.'),
          for (final id in tampil)
            KartuFitur(key: ValueKey(id), setelan: setelan, id: id),
        ],
      ),
    );
  }
}
