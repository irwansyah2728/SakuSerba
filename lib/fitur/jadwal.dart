import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../efek.dart';
import '../pengingat.dart';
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

  Future<void> simpan() async {
    tulisData(widget.prefs, 'jadwal', data);
    await Pengingat.sinkron(widget.prefs);
  }

  Future<void> tambah() async {
    var hariKe = DateTime.now().weekday - 1;
    var jam = '';
    var nama = '';
    var ruang = '';
    var ingat = true;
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
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Alarm saat mulai'),
                  value: ingat,
                  onChanged: (v) => ubah(() => ingat = v),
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
      data.add(
          {'h': hariKe, 'j': jam, 'm': nama, 'r': ruang, 'g': ingat});
      data.sort((a, b) => (a['j'] as String).compareTo(b['j'] as String));
    });
    centang(context);
    if (ingat) {
      if (Pengingat.jamMulai(jam) == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Alarm butuh jam, contoh 07.30')));
      }
      await Pengingat.mintaIzin();
    }
    await simpan();
  }

  Future<void> ubah(Map<String, dynamic> d) async {
    final baru = await ubahIsian(context, 'Ubah jadwal', [
      ('Pelajaran / matkul', d['m'] as String),
      ('Jam (contoh 07.30-09.00)', d['j'] as String),
      ('Ruang / pengajar', d['r'] as String),
    ]);
    if (baru == null || baru[0].trim().isEmpty || !mounted) return;
    setState(() {
      d['m'] = baru[0].trim();
      d['j'] = baru[1].trim();
      d['r'] = baru[2].trim();
      data.sort((a, b) => (a['j'] as String).compareTo(b['j'] as String));
    });
    centang(context);
    await simpan();
  }

  void hapus(Map<String, dynamic> d) {
    final i = data.indexOf(d);
    setState(() => data.removeAt(i));
    simpan();
    tawarkanUrung(context, () {
      if (!mounted) return;
      setState(() => data.insert(i.clamp(0, data.length), d));
      simpan();
    });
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
                    leading: d['g'] == true
                        ? const Icon(Icons.alarm_rounded)
                        : null,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => hapus(d),
                    ),
                    onTap: () => ubah(d),
                  ),
                ),
            ],
        ],
      ),
    );
  }
}
