import 'package:flutter/material.dart';
import '../setelan.dart';
import '../tampilan.dart';
import 'pengaturan.dart';

class Kategori extends StatelessWidget {
  const Kategori({
    super.key,
    required this.setelan,
    required this.judul,
    required this.isi,
  });
  final Setelan setelan;
  final String judul;
  final List<String> isi;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(judul),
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
          for (final id in isi) KartuFitur(setelan: setelan, id: id),
        ],
      ),
    );
  }
}
