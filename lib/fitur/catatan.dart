import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Catatan extends StatefulWidget {
  const Catatan({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<Catatan> createState() => _CatatanState();
}

class _CatatanState extends State<Catatan> {
  final input = TextEditingController();
  late final List<String> isi = widget.prefs.getStringList('catatan') ?? [];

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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catatan')),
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
              child: isi.isEmpty
                  ? const Center(child: Text('Belum ada catatan'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: isi.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => Card(
                        child: ListTile(
                          title: Text(isi[i]),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () {
                              setState(() => isi.removeAt(i));
                              simpan();
                            },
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
