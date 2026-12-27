import 'package:flutter/material.dart';
import 'fitur/beranda.dart';
import 'fitur/pengaturan.dart';
import 'fitur/semua_fitur.dart';
import 'setelan.dart';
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
      if (mounted) cekUpdate(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.setelan,
      builder: (context, _) => Scaffold(
        body: IndexedStack(
          index: tab,
          children: [
            Beranda(
              setelan: widget.setelan,
              aturUrutan: () => setState(() => tab = 2),
            ),
            SemuaFitur(setelan: widget.setelan),
            Pengaturan(setelan: widget.setelan),
          ],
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
              icon: Icon(Icons.grid_view_rounded),
              label: 'Semua Fitur',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_rounded),
              label: 'Pengaturan',
            ),
          ],
        ),
      ),
    );
  }
}
