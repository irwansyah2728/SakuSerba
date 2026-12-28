import 'package:flutter/material.dart';
import '../setelan.dart';
import 'daftar_fitur.dart';
import 'pengaturan.dart';

class SemuaFitur extends StatelessWidget {
  const SemuaFitur({super.key, required this.setelan});
  final Setelan setelan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Semua Fitur'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => bukaPengaturan(context, setelan),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final id in setelan.urutan)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: Icon(daftarFitur[id]!.ikon, size: 34),
                  title: Text(daftarFitur[id]!.judul),
                  subtitle: Text(daftarFitur[id]!.info),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => bukaFitur(context, setelan, id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
