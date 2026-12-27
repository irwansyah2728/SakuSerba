import 'package:flutter/material.dart';
import '../setelan.dart';
import '../widget_bersama.dart';
import 'daftar_fitur.dart';

class Pengaturan extends StatelessWidget {
  const Pengaturan({super.key, required this.setelan});
  final Setelan setelan;

  Widget bagian(String judul, Widget isi) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(judul,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                isi,
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final urutan = setelan.urutan;
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          bagian(
            'Nama di beranda',
            TextFormField(
              initialValue: setelan.nama,
              onChanged: setelan.ubahNama,
              decoration: InputDecoration(
                fillColor: Theme.of(context).colorScheme.surface,
              ),
            ),
          ),
          bagian(
            'Logo',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final l in daftarLogo)
                  ChoiceChip(
                    showCheckmark: false,
                    label: LogoPengguna(l, ukuran: 30),
                    selected: setelan.logo == l,
                    onSelected: (_) => setelan.ubahLogo(l),
                  ),
              ],
            ),
          ),
          bagian(
            'Tampilan',
            Column(
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (var i = 0; i < daftarWarna.length; i++)
                      InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => setelan.ubahWarna(i),
                        child: CircleAvatar(
                          backgroundColor: daftarWarna[i],
                          child: setelan.indeksWarna == i
                              ? const Icon(Icons.check_rounded,
                                  color: Colors.white)
                              : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mode gelap'),
                  value: setelan.gelap,
                  onChanged: setelan.ubahGelap,
                ),
              ],
            ),
          ),
          bagian(
            'Urutan menu (geser ikon di kanan)',
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              onReorder: setelan.pindahMenu,
              children: [
                for (var i = 0; i < urutan.length; i++)
                  ListTile(
                    key: ValueKey(urutan[i]),
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(daftarFitur[urutan[i]]!.ikon),
                    title: Text(daftarFitur[urutan[i]]!.judul),
                    trailing: ReorderableDragStartListener(
                      index: i,
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(Icons.drag_handle_rounded),
                      ),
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
