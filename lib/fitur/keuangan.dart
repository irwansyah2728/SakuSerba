import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../efek.dart';
import 'simpan.dart';

class Keuangan extends StatefulWidget {
  const Keuangan({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<Keuangan> createState() => _KeuanganState();
}

class _KeuanganState extends State<Keuangan> {
  late final data = bacaData(widget.prefs, 'keuangan');

  int jumlah(bool masuk) => data
      .where((d) => d['m'] == masuk)
      .fold(0, (t, d) => t + (d['n'] as int));

  Future<void> tambah() async {
    var ket = '';
    var nilai = 0;
    var masuk = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (_, ubah) => AlertDialog(
          title: const Text('Transaksi baru'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(masuk ? 'Pemasukan' : 'Pengeluaran'),
                  value: masuk,
                  onChanged: (v) => ubah(() => masuk = v),
                ),
                TextField(
                  decoration: const InputDecoration(labelText: 'Keterangan'),
                  onChanged: (v) => ket = v.trim(),
                ),
                const SizedBox(height: 12),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Jumlah (Rp)'),
                  onChanged: (v) => nilai =
                      int.tryParse(v.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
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
    if (ok != true || nilai <= 0 || !mounted) return;
    setState(() => data.insert(0, {
          't': ket.isEmpty ? (masuk ? 'Pemasukan' : 'Pengeluaran') : ket,
          'n': nilai,
          'm': masuk,
          'd': hari(DateTime.now()),
        }));
    tulisData(widget.prefs, 'keuangan', data);
    centang(context);
  }

  Widget grafik(Color warna) {
    final hariIni = [for (var i = 6; i >= 0; i--) mundur(i)];
    final total = [
      for (final t in hariIni)
        data
            .where((d) => d['m'] == false && d['d'] == hari(t))
            .fold(0, (a, d) => a + (d['n'] as int)),
    ];
    final puncak = max(1, total.reduce(max));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 4 + 90 * total[i] / puncak,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: warna,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 4),
                Text('${hariIni[i].day}'),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final masuk = jumlah(true), keluar = jumlah(false);
    return Scaffold(
      appBar: AppBar(title: const Text('Keuangan')),
      floatingActionButton: FloatingActionButton(
        onPressed: tambah,
        child: const Icon(Icons.add_rounded),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Saldo'),
                  Text(rupiah(masuk - keluar),
                      style: Theme.of(context).textTheme.headlineMedium),
                  Text('Masuk ${rupiah(masuk)}'),
                  Text('Keluar ${rupiah(keluar)}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Pengeluaran 7 hari terakhir'),
          const SizedBox(height: 12),
          grafik(Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          for (var i = 0; i < data.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(data[i]['m'] == true
                  ? Icons.south_west_rounded
                  : Icons.north_east_rounded),
              title: Text(data[i]['t'] as String),
              subtitle: Text(
                  '${data[i]['d']}  •  ${rupiah(data[i]['n'] as int)}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () {
                  setState(() => data.removeAt(i));
                  tulisData(widget.prefs, 'keuangan', data);
                },
              ),
            ),
        ],
      ),
    );
  }
}
