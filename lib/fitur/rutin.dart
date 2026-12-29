import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../efek.dart';
import '../pengingat.dart';
import 'simpan.dart';

/// Pengingat yang berulang setiap hari, misalnya minum air atau obat.
class Rutin extends StatefulWidget {
  const Rutin({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<Rutin> createState() => _RutinState();
}

class _RutinState extends State<Rutin> {
  late final data = bacaData(widget.prefs, 'rutin');
  final nama = TextEditingController();

  @override
  void dispose() {
    nama.dispose();
    super.dispose();
  }

  Future<void> simpan() async {
    tulisData(widget.prefs, 'rutin', data);
    await Pengingat.sinkron(widget.prefs);
  }

  Future<void> tambah() async {
    final n = nama.text.trim();
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (t == null || !mounted) return;
    setState(() => data.add({
          'n': n.isEmpty ? 'Pengingat' : n,
          'j': '${t.hour.toString().padLeft(2, '0')}:'
              '${t.minute.toString().padLeft(2, '0')}',
          'a': true,
        }));
    nama.clear();
    centang(context);
    await Pengingat.mintaIzin();
    await simpan();
  }

  Future<void> paketAir() async {
    setState(() {
      for (var j = 8; j <= 20; j += 2) {
        data.add({
          'n': 'Minum air',
          'j': '${j.toString().padLeft(2, '0')}:00',
          'a': true,
        });
      }
    });
    await Pengingat.mintaIzin();
    await simpan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengingat Harian')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: nama,
            decoration: const InputDecoration(
                labelText: 'Ingatkan apa? (contoh: minum obat)'),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: tambah,
            icon: const Icon(Icons.alarm_add_rounded),
            label: const Text('Pilih jam & tambah'),
          ),
          const SizedBox(height: 8),
          if (!data.any((d) => d['n'] == 'Minum air'))
            OutlinedButton.icon(
              onPressed: paketAir,
              icon: const Icon(Icons.water_drop_rounded),
              label: const Text('Minum air tiap 2 jam (08-20)'),
            ),
          for (var i = 0; i < data.length; i++)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${data[i]['j']}  ${data[i]['n']}'),
              value: data[i]['a'] == true,
              onChanged: (v) {
                setState(() => data[i]['a'] = v);
                simpan();
              },
              secondary: IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () {
                  setState(() => data.removeAt(i));
                  simpan();
                },
              ),
            ),
        ],
      ),
    );
  }
}
