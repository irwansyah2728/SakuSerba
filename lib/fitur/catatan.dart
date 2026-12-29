import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../efek.dart';

class Catatan extends StatefulWidget {
  const Catatan({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<Catatan> createState() => _CatatanState();
}

class _CatatanState extends State<Catatan> {
  final input = TextEditingController();
  late final List<String> isi = widget.prefs.getStringList('catatan') ?? [];

  String cari = '';
  bool mencari = false;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void simpan() => widget.prefs.setStringList('catatan', isi);

  void tambah() {
    final teks = input.text.trim();
    if (teks.isEmpty) return;
    setState(() => isi.insert(0, teks));
    input.clear();
    simpan();
    centang(context);
  }

  Future<void> ubah(int i) async {
    final baru = await ubahIsian(context, 'Ubah catatan', [('Isi', isi[i])]);
    if (baru == null || baru.first.trim().isEmpty || !mounted) return;
    setState(() => isi[i] = baru.first.trim());
    simpan();
    centang(context);
  }

  void hapus(int i) {
    final lama = isi[i];
    setState(() => isi.removeAt(i));
    simpan();
    tawarkanUrung(context, () {
      if (!mounted) return;
      setState(() => isi.insert(i.clamp(0, isi.length), lama));
      simpan();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tampil = [
      for (var i = 0; i < isi.length; i++)
        if (isi[i].toLowerCase().contains(cari.toLowerCase())) i,
    ];
    return Scaffold(
      appBar: AppBar(
        title: mencari
            ? TextField(
                autofocus: true,
                decoration: const InputDecoration(hintText: 'Cari catatan'),
                onChanged: (v) => setState(() => cari = v),
              )
            : const Text('Catatan'),
        actions: [
          IconButton(
            icon: Icon(mencari ? Icons.close_rounded : Icons.search_rounded),
            onPressed: () => setState(() {
              mencari = !mencari;
              cari = '';
            }),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: TextField(
                controller: input,
                onSubmitted: (_) => tambah(),
                decoration: InputDecoration(
                  hintText: 'Tulis catatan',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.add_rounded),
                    onPressed: tambah,
                  ),
                ),
              ),
            ),
            Expanded(
              child: tampil.isEmpty
                  ? const Center(child: Text('Belum ada catatan'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: tampil.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.description_rounded),
                          title: Text(isi[tampil[i]]),
                          onTap: () => ubah(tampil[i]),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () => hapus(tampil[i]),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
