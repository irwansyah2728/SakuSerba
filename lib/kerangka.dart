import 'package:flutter/material.dart';
import 'fitur/beranda.dart';
import 'fitur/daftar_fitur.dart';
import 'fitur/kategori.dart';
import 'laporan.dart';
import 'pengingat.dart';
import 'setelan.dart';
import 'tampilan.dart';
import 'update.dart';

const _menu = [
  ('Beranda', Icons.home_rounded, <String>[]),
  (
    'Dokumen',
    Icons.description_rounded,
    [
      'riwayat', 'sertifikat', 'surat', 'makalah', 'pkl', 'proposal', //
      'notulen', 'kwitansi', 'cv', 'kartu', 'scan', 'fotopdf', 'qr',
    ],
  ),
  (
    'Usaha',
    Icons.storefront_rounded,
    ['keuangan', 'nota', 'utang', 'patungan', 'kalkulator'],
  ),
  (
    'Sekolah',
    Icons.school_rounded,
    ['jadwal', 'tugas', 'absensi', 'catatan'],
  ),
  (
    'Harian',
    Icons.today_rounded,
    ['rutin', 'habit', 'belanja', 'suara', 'spin'],
  ),
];

class Kerangka extends StatefulWidget {
  const Kerangka({super.key, required this.setelan});
  final Setelan setelan;

  @override
  State<Kerangka> createState() => _KerangkaState();
}

class _KerangkaState extends State<Kerangka> {
  int tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      Pengingat.sinkron(widget.setelan.prefs);
      await cekSelesaiUpdate(context, widget.setelan.prefs);
      if (!mounted) return;
      await Laporan.periksa(context, widget.setelan.prefs);
      final beriTahu =
          widget.setelan.prefs.getBool('beriTahuUpdate') ?? true;
      if (mounted && beriTahu) {
        cekUpdate(context, prefs: widget.setelan.prefs);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.setelan,
      builder: (context, _) => Scaffold(
        body: Latar(
          child: KeyedSubtree(
            key: ValueKey(tab),
            child: tab == 0
                ? Beranda(setelan: widget.setelan)
                : Kategori(
                    setelan: widget.setelan,
                    judul: _menu[tab].$1,
                    isi: _menu[tab].$3,
                  ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: 'ai',
          tooltip: 'Asisten AI',
          onPressed: () => bukaFitur(context, widget.setelan, 'ai'),
          child: const Icon(Icons.auto_awesome_rounded),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) {
            FocusScope.of(context).unfocus();
            setState(() => tab = i);
          },
          destinations: [
            for (var i = 0; i < _menu.length; i++)
              NavigationDestination(
                icon: Icon(_menu[i].$2),
                selectedIcon: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.5, end: 1),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.elasticOut,
                  builder: (_, v, anak) =>
                      Transform.scale(scale: v, child: anak),
                  child: Icon(_menu[i].$2),
                ),
                label: _menu[i].$1,
              ),
          ],
        ),
      ),
    );
  }
}
