import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'simpan.dart';

const _hari = [
  'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu', //
];

class Jadwal extends StatefulWidget {
  const Jadwal({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<Jadwal> createState() => _JadwalState();
}

class _JadwalState extends State<Jadwal> {
  late final data = bacaData(widget.prefs, 'jadwal');

  void simpan() => tulisData(widget.prefs, 'jadwal', data);

  Future<void> tambah() async {
    var hariKe = DateTime.now().weekday - 1;
    var jam = '';
    var nama = '';
    var ruang = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (_, ubah) => AlertDialog(
          title: const Text('Tambah jadwal'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                Wrap(
                  spacing: 6,
                  children: [
                    for (var i = 0; i < 7; i++)
                      ChoiceChip(
                        label: Text(_hari[i]),
                        selected: hariKe == i,
                        onSelected: (_) => ubah(() => hariKe = i),
                      ),
                  ],
                ),
                TextField(
                  decoration:
                      const InputDecoration(labelText: 'Pelajaran / matkul'),
                  onChanged: (v) => nama = v.trim(),
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                      labelText: 'Jam (contoh 07.30-09.00)'),
                  onChanged: (v) => jam = v.trim(),
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration:
                      const InputDecoration(labelText: 'Ruang / pengajar'),
                  onChanged: (v) => ruang = v.trim(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || nama.isEmpty || !mounted) return;
    setState(() {
      data.add({'h': hariKe, 'j': jam, 'm': nama, 'r': ruang});
      data.sort((a, b) => (a['j'] as String).compareTo(b['j'] as String));
    });
    simpan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: tambah,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
        children: [
          if (data.isEmpty) const Center(child: Text('Belum ada jadwal')),
          for (var h = 0; h < 7; h++)
            if (data.any((d) => d['h'] == h)) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(_hari[h],
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              for (final d in data.where((d) => d['h'] == h))
                Card(
                  child: ListTile(
                    title: Text(d['m'] as String),
                    subtitle: Text('${d['j']} ${d['r']}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () {
                        setState(() => data.remove(d));
                        simpan();
                      },
                    ),
                  ),
                ),
            ],
        ],
      ),
    );
  }
}
