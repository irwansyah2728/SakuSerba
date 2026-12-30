import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../efek.dart';

const _warnaCatatan = <Color?>[
  null,
  Color(0xFFE5A100),
  Color(0xFF1FAA59),
  Color(0xFF2F7DE1),
  Color(0xFFD9457A),
];

/// Catatan biasa disimpan sebagai teks. Yang punya judul, warna, atau pin
/// disimpan sebagai JSON dengan awalan khusus.
({String judul, String isi, int warna, bool pin}) _buka(String s) {
  if (s.startsWith('\u0001')) {
    try {
      final m = jsonDecode(s.substring(1)) as Map<String, dynamic>;
      return (
        judul: m['j'] as String,
        isi: m['i'] as String,
        warna: (m['w'] as int).clamp(0, _warnaCatatan.length - 1),
        pin: m['p'] as bool,
      );
    } catch (_) {}
  }
  return (judul: '', isi: s, warna: 0, pin: false);
}

String _tutup(String judul, String isi, int warna, bool pin) =>
    judul.isEmpty && warna == 0 && !pin
        ? isi
        : '\u0001${jsonEncode({'j': judul, 'i': isi, 'w': warna, 'p': pin})}';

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
    final c = _buka(isi[i]);
    var judul = c.judul, teks = c.isi, warna = c.warna;
    var pin = c.pin;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (_, segar) => AlertDialog(
          title: const Text('Ubah catatan'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  initialValue: judul,
                  decoration: const InputDecoration(labelText: 'Judul'),
                  onChanged: (v) => judul = v,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: teks,
                  minLines: 3,
                  maxLines: 8,
                  decoration: const InputDecoration(labelText: 'Isi'),
                  onChanged: (v) => teks = v,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (var w = 0; w < _warnaCatatan.length; w++)
                      InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => segar(() => warna = w),
                        child: CircleAvatar(
                          radius: 17,
                          backgroundColor: _warnaCatatan[w] ?? Colors.grey,
                          child: warna == w
                              ? const Icon(Icons.check_rounded,
                                  color: Colors.white)
                              : null,
                        ),
                      ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Sematkan di atas'),
                  value: pin,
                  onChanged: (v) => segar(() => pin = v),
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
    if (ok != true || teks.trim().isEmpty || !mounted) return;
    setState(() => isi[i] = _tutup(judul.trim(), teks.trim(), warna, pin));
    simpan();
    centang(context);
  }

  Widget kartu(int i) {
    final c = _buka(isi[i]);
    return Card(
      color: _warnaCatatan[c.warna]?.withValues(alpha: 0.28),
      child: ListTile(
        leading: Icon(c.pin
            ? Icons.push_pin_rounded
            : Icons.description_rounded),
        title: Text(c.judul.isEmpty ? c.isi : c.judul),
        subtitle: c.judul.isEmpty ? null : Text(c.isi),
        onTap: () => ubah(i),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline_rounded),
          onPressed: () => hapus(i),
        ),
      ),
    );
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
    final kata = cari.toLowerCase();
    final cocok = [
      for (var i = 0; i < isi.length; i++)
        if ('${_buka(isi[i]).judul} ${_buka(isi[i]).isi}'
            .toLowerCase()
            .contains(kata))
          i,
    ];
    final tampil = [
      ...cocok.where((i) => _buka(isi[i]).pin),
      ...cocok.where((i) => !_buka(isi[i]).pin),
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
                      itemBuilder: (_, i) => kartu(tampil[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
