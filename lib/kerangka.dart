import 'package:flutter/material.dart';
import 'fitur/beranda.dart';
import 'fitur/kategori.dart';
import 'pengingat.dart';
import 'setelan.dart';
import 'tampilan.dart';
import 'update.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Pengingat.sinkron(widget.setelan.prefs);
      if (mounted) cekUpdate(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.setelan,
      builder: (context, _) => Scaffold(
        body: Latar(
          child: IndexedStack(
            index: tab,
            children: [
              Beranda(setelan: widget.setelan),
              Kategori(
                setelan: widget.setelan,
                judul: 'Dokumen',
                isi: const [
                  'sertifikat',
                  'surat',
                  'nota',
                  'scan',
                  'fotopdf',
                  'qr',
                  'makalah',
                  'cv',
                  'kartu',
                ],
              ),
              Kategori(
                setelan: widget.setelan,
                judul: 'Harian',
                isi: const [
                  'catatan',
                  'keuangan',
                  'tugas',
                  'habit',
                  'utang',
                  'patungan',
                  'spin',
                  'ai',
                  'suara',
                  'rutin',
                  'jadwal',
                  'belanja',
                  'absensi',
                  'kalkulator',
                ],
              ),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) {
            FocusScope.of(context).unfocus();
            setState(() => tab = i);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.description_rounded),
              label: 'Dokumen',
            ),
            NavigationDestination(
              icon: Icon(Icons.today_rounded),
              label: 'Harian',
            ),
          ],
        ),
      ),
    );
  }
}
