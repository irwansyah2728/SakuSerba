import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'pratinjau.dart';
import 'simpan.dart';
import '../efek.dart';

class Utang extends StatefulWidget {
  const Utang({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<Utang> createState() => _UtangState();
}

class _UtangState extends State<Utang> {
  late final data = bacaData(widget.prefs, 'utang');

  void simpan() => tulisData(widget.prefs, 'utang', data);

  /// Jumlah yang belum lunas. [piutang] true = orang berutang ke saya.
  int sisa(bool piutang) => data
      .where((d) => d['p'] == piutang && d['l'] != true)
      .fold(0, (t, d) => t + (d['j'] as int));

  Future<void> tambah() async {
    var nama = '';
    var wa = '';
    var ket = '';
    var jumlah = 0;
    var piutang = true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (_, ubah) => AlertDialog(
          title: const Text('Catatan baru'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                      piutang ? 'Dia berutang ke saya' : 'Saya berutang'),
                  value: piutang,
                  onChanged: (v) => ubah(() => piutang = v),
                ),
                TextField(
                  decoration: const InputDecoration(labelText: 'Nama'),
                  onChanged: (v) => nama = v.trim(),
                ),
                const SizedBox(height: 12),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Jumlah (Rp)'),
                  onChanged: (v) => jumlah = angka(v),
                ),
                const SizedBox(height: 12),
                TextField(
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                      labelText: 'No. WA (boleh kosong)'),
                  onChanged: (v) => wa = v,
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(labelText: 'Keterangan'),
                  onChanged: (v) => ket = v.trim(),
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
    if (ok != true || nama.isEmpty || jumlah <= 0 || !mounted) return;
    setState(() => data.insert(0, {
          'n': nama,
          'j': jumlah,
          'w': wa,
          'k': ket,
          'p': piutang,
          'l': false,
          'd': hari(DateTime.now()),
        }));
    simpan();
    centang(context);
  }

  Future<void> ubah(Map<String, dynamic> d) async {
    final baru = await ubahIsian(context, 'Ubah catatan', [
      ('Nama', d['n'] as String),
      ('Jumlah (Rp)', '${d['j']}'),
      ('No. WA', d['w'] as String),
      ('Keterangan', d['k'] as String),
    ]);
    if (baru == null || !mounted) return;
    if (baru[0].trim().isEmpty || angka(baru[1]) <= 0) return;
    setState(() {
      d['n'] = baru[0].trim();
      d['j'] = angka(baru[1]);
      d['w'] = baru[2];
      d['k'] = baru[3].trim();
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

  Future<void> tagih(Map<String, dynamic> d) async {
    var nomor = (d['w'] as String).replaceAll(RegExp(r'[^0-9]'), '');
    if (nomor.startsWith('0')) nomor = '62${nomor.substring(1)}';
    final ket = d['k'] as String;
    final teks = 'Halo ${d['n']}, sekadar mengingatkan catatan utang '
        '${rupiah(d['j'] as int)} tanggal ${d['d']}'
        '${ket.isEmpty ? '' : ' ($ket)'}. Terima kasih.';
    await launchUrl(
      Uri.parse('https://wa.me/$nomor?text=${Uri.encodeComponent(teks)}'),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Utang Piutang')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: tambah,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
        children: [
          Card(
            child: ListTile(
              title: Text('Piutang: ${rupiah(sisa(true))}'),
              subtitle: Text('Utang saya: ${rupiah(sisa(false))}'),
            ),
          ),
          const SizedBox(height: 12),
          if (data.isEmpty) const Center(child: Text('Belum ada catatan')),
          for (var i = 0; i < data.length; i++)
            Card(
              child: ListTile(
                onTap: () => ubah(data[i]),
                leading: Checkbox(
                  value: data[i]['l'] == true,
                  onChanged: (v) {
                    setState(() => data[i]['l'] = v ?? false);
                    simpan();
                  },
                ),
                title: Text(
                  '${data[i]['n']} - ${rupiah(data[i]['j'] as int)}',
                  style: TextStyle(
                    decoration: data[i]['l'] == true
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                subtitle: Text(
                  '${data[i]['p'] == true ? 'Piutang' : 'Utang saya'}'
                  ' | ${data[i]['d']} ${data[i]['k']}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (data[i]['p'] == true && data[i]['l'] != true)
                      IconButton(
                        tooltip: 'Tagih lewat WA',
                        icon: const Icon(Icons.send_rounded),
                        onPressed: () => tagih(data[i]),
                      ),
                    IconButton(
                      tooltip: 'Hapus',
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => hapus(i),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
