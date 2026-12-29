import 'package:flutter/material.dart';
import '../efek.dart';
import '../setelan.dart';
import '../tampilan.dart';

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
        actions: [TombolPengaturan(setelan: setelan)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
        children: [
          LayoutBuilder(
            builder: (_, c) => Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (var i = 0; i < isi.length; i++)
                  SizedBox(
                    width: (c.maxWidth - 12) / 2,
                    child: Muncul(
                      urutan: i,
                      child: KartuFitur(setelan: setelan, id: isi[i]),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
