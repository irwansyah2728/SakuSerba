import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../efek.dart';
import '../pengingat.dart';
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
  String jam = '08:00';

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void simpan() {
    tulisData(widget.prefs, 'tugas', data);
    Pengingat.sinkron(widget.prefs);
  }

  Future<void> pilihJam() async {
    final awal = jam.split(':');
    final t = await showTimePicker(
      context: context,
      initialTime:
          TimeOfDay(hour: int.parse(awal[0]), minute: int.parse(awal[1])),
    );
    if (t != null && mounted) {
      setState(() => jam = '${t.hour.toString().padLeft(2, '0')}:'
          '${t.minute.toString().padLeft(2, '0')}');
    }
  }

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
      data.insert(0, {
        't': t,
        's': false,
        'd': tenggat,
        if (tenggat != null) 'j': jam,
      });
      if (tenggat != null) Pengingat.mintaIzin().then((_) => simpan());
      tenggat = null;
      jam = '08:00';
    });
    input.clear();
    simpan();
    centang(context);
  }

  Future<void> ubah(Map<String, dynamic> t) async {
    final baru = await ubahIsian(context, 'Ubah tugas', [
      ('Tugas', t['t'] as String),
      ('Tanggal (tahun-bulan-hari)', t['d'] as String? ?? ''),
      ('Jam (contoh 08:00)', t['d'] == null ? '' : '${t['j'] ?? '08:00'}'),
    ]);
    if (baru == null || baru[0].trim().isEmpty || !mounted) return;
    final tanggal = baru[1].trim();
    final j = Pengingat.jamMulai(baru[2]);
    final jamBaru = j == null
        ? '08:00'
        : '${j.$1.toString().padLeft(2, '0')}:'
            '${j.$2.toString().padLeft(2, '0')}';
    if (tanggal.isNotEmpty &&
        DateTime.tryParse('$tanggal $jamBaru:00') == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Tanggal salah, contoh 2027-01-31')));
      return;
    }
    setState(() {
      t['t'] = baru[0].trim();
      t['d'] = tanggal.isEmpty ? null : tanggal;
      t['j'] = jamBaru;
    });
    simpan();
    centang(context);
  }

  void hapus(int i) {
    final lama = data[i];
    setState(() => data.removeAt(i));
    simpan();
    tawarkanUrung(context, () {
      if (!mounted) return;
      setState(() => data.insert(i.clamp(0, data.length), lama));
      simpan();
    });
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
          if (tenggat != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: pilihJam,
                icon: const Icon(Icons.notifications_active_rounded),
                label: Text('Diingatkan jam $jam'),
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
                  : Text('Tenggat ${data[i]['d']} ${data[i]['j'] ?? '08:00'}'),
              secondary: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Ubah',
                    icon: const Icon(Icons.edit_rounded),
                    onPressed: () => ubah(data[i]),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => hapus(i),
                  ),
                ],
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
