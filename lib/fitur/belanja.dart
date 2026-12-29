import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pratinjau.dart';
import 'simpan.dart';
import '../efek.dart';

class Belanja extends StatefulWidget {
  const Belanja({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<Belanja> createState() => _BelanjaState();
}

class _BelanjaState extends State<Belanja> {
  late final data = bacaData(widget.prefs, 'belanja');
  final nama = TextEditingController();
  final harga = TextEditingController();

  @override
  void dispose() {
    nama.dispose();
    harga.dispose();
    super.dispose();
  }

  void simpan() => tulisData(widget.prefs, 'belanja', data);

  void tambah() {
    final n = nama.text.trim();
    if (n.isEmpty) return;
    setState(() => data.add({'n': n, 'h': angka(harga.text), 's': false}));
    nama.clear();
    harga.clear();
    simpan();
    centang(context);
  }

  @override
  Widget build(BuildContext context) {
    final total = data.fold(0, (t, d) => t + (d['h'] as int));
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Belanja')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: nama,
            decoration: const InputDecoration(labelText: 'Barang'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: harga,
            keyboardType: TextInputType.number,
            onSubmitted: (_) => tambah(),
            decoration: InputDecoration(
              labelText: 'Perkiraan harga (boleh kosong)',
              suffixIcon: IconButton(
                icon: const Icon(Icons.add_rounded),
                onPressed: tambah,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Perkiraan total: ${rupiah(total)}'),
          for (var i = 0; i < data.length; i++)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: data[i]['s'] == true,
              title: Text(
                data[i]['n'] as String,
                style: TextStyle(
                  decoration: data[i]['s'] == true
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
              subtitle: data[i]['h'] == 0
                  ? null
                  : Text(rupiah(data[i]['h'] as int)),
              onChanged: (v) {
                setState(() => data[i]['s'] = v == true);
                simpan();
              },
            ),
          if (data.any((d) => d['s'] == true))
            TextButton(
              onPressed: () {
                final lama = [...data];
                setState(() => data.removeWhere((d) => d['s'] == true));
                simpan();
                tawarkanUrung(context, () {
                  if (!mounted) return;
                  setState(() {
                    data
                      ..clear()
                      ..addAll(lama);
                  });
                  simpan();
                });
              },
              child: const Text('Hapus yang sudah dibeli'),
            ),
        ],
      ),
    );
  }
}
