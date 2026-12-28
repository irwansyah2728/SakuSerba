import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'simpan.dart';

class Tugas extends StatefulWidget {
  const Tugas({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<Tugas> createState() => _TugasState();
}

class _TugasState extends State<Tugas> {
  final input = TextEditingController();
  late final data = bacaData(widget.prefs, 'tugas');
  String? tenggat;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void simpan() => tulisData(widget.prefs, 'tugas', data);

  Future<void> pilihTanggal() async {
    final d = await showDatePicker(
      context: context,
      firstDate: mundur(0),
      lastDate: DateTime(DateTime.now().year + 5),
    );
    if (d != null && mounted) setState(() => tenggat = hari(d));
  }

  void tambah() {
    final t = input.text.trim();
    if (t.isEmpty) return;
    setState(() {
      data.insert(0, {'t': t, 's': false, 'd': tenggat});
      tenggat = null;
    });
    input.clear();
    simpan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tugas')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: input,
            onSubmitted: (_) => tambah(),
            decoration: InputDecoration(
              hintText: 'Tugas baru',
              suffixIcon: IconButton(
                icon: const Icon(Icons.add_rounded),
                onPressed: tambah,
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: pilihTanggal,
              icon: const Icon(Icons.event_rounded),
              label: Text(tenggat ?? 'Pilih tenggat'),
            ),
          ),
          for (var i = 0; i < data.length; i++)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: data[i]['s'] == true,
              title: Text(
                data[i]['t'] as String,
                style: TextStyle(
                  decoration: data[i]['s'] == true
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
              subtitle: data[i]['d'] == null
                  ? null
                  : Text('Tenggat ${data[i]['d']}'),
              secondary: IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () {
                  setState(() => data.removeAt(i));
                  simpan();
                },
              ),
              onChanged: (v) {
                setState(() => data[i]['s'] = v == true);
                simpan();
              },
            ),
        ],
      ),
    );
  }
}
