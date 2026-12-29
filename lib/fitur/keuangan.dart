import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../efek.dart';
import 'simpan.dart';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'pratinjau.dart';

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

  static const kategoriKeluar = [
    'Makan', 'Transport', 'Belanja', 'Tagihan', 'Sekolah', 'Hiburan', //
    'Lainnya',
  ];
  static const kategoriMasuk = ['Gaji', 'Usaha', 'Kiriman', 'Lainnya'];

  /// Kosong berarti semua bulan.
  String bulan = '';

  /// [lama] diisi kalau sedang mengubah transaksi.
  Future<void> tambah([Map<String, dynamic>? lama]) async {
    var ket = lama?['t'] as String? ?? '';
    var nilai = lama?['n'] as int? ?? 0;
    var masuk = lama?['m'] as bool? ?? false;
    var kategori = lama?['k'] as String? ?? 'Lainnya';
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (_, ubah) => AlertDialog(
          title: Text(lama == null ? 'Transaksi baru' : 'Ubah transaksi'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(masuk ? 'Pemasukan' : 'Pengeluaran'),
                  value: masuk,
                  onChanged: (v) => ubah(() {
                    masuk = v;
                    kategori = 'Lainnya';
                  }),
                ),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final k in masuk ? kategoriMasuk : kategoriKeluar)
                      ChoiceChip(
                        label: Text(k),
                        selected: kategori == k,
                        onSelected: (_) => ubah(() => kategori = k),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  initialValue: ket,
                  decoration: const InputDecoration(labelText: 'Keterangan'),
                  onChanged: (v) => ket = v.trim(),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: nilai == 0 ? '' : '$nilai',
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Jumlah (Rp)'),
                  onChanged: (v) => nilai = angka(v),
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
    final isi = <String, dynamic>{
      't': ket.isEmpty ? kategori : ket,
      'n': nilai,
      'm': masuk,
      'k': kategori,
      'd': lama?['d'] ?? hari(DateTime.now()),
    };
    setState(() {
      if (lama == null) {
        data.insert(0, isi);
      } else {
        data[data.indexOf(lama)] = isi;
      }
    });
    tulisData(widget.prefs, 'keuangan', data);
    centang(context);
  }

  void hapus(Map<String, dynamic> d) {
    final i = data.indexOf(d);
    setState(() => data.removeAt(i));
    tulisData(widget.prefs, 'keuangan', data);
    tawarkanUrung(context, () {
      if (!mounted) return;
      setState(() => data.insert(i.clamp(0, data.length), d));
      tulisData(widget.prefs, 'keuangan', data);
    });
  }

  List<Map<String, dynamic>> get tampil => [
        for (final d in data)
          if ((d['d'] as String).startsWith(bulan)) d,
      ];

  String labelBulan(String b) => b.isEmpty
      ? 'Semua bulan'
      : '${namaBulan[int.parse(b.substring(5)) - 1]} ${b.substring(0, 4)}';

  Future<Uint8List> susun() async {
    final isi = tampil;
    var masuk = 0, keluar = 0;
    for (final d in isi) {
      if (d['m'] == true) {
        masuk += d['n'] as int;
      } else {
        keluar += d['n'] as int;
      }
    }
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (_) => [
          pw.Text('REKAP KEUANGAN - ${labelBulan(bulan)}',
              style:
                  pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: ['Tanggal', 'Keterangan', 'Kategori', 'Masuk', 'Keluar'],
            data: [
              for (final d in isi)
                [
                  '${d['d']}',
                  bersih('${d['t']}'),
                  '${d['k'] ?? 'Lainnya'}',
                  d['m'] == true ? rupiah(d['n'] as int) : '',
                  d['m'] == true ? '' : rupiah(d['n'] as int),
                ],
            ],
            cellStyle: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 12),
          pw.Text('Total masuk: ${rupiah(masuk)}'),
          pw.Text('Total keluar: ${rupiah(keluar)}'),
          pw.Text('Selisih: ${rupiah(masuk - keluar)}'),
        ],
      ),
    );
    return doc.save();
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
      appBar: AppBar(
        title: const Text('Keuangan'),
        actions: [
          IconButton(
            tooltip: 'Rekap PDF',
            icon: const Icon(Icons.picture_as_pdf_rounded),
            onPressed: () => bukaPratinjau(context, 'keuangan.pdf', susun),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => tambah(),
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
          Wrap(
            spacing: 8,
            children: [
              for (final b in [
                '',
                ...{for (final d in data) (d['d'] as String).substring(0, 7)},
              ])
                ChoiceChip(
                  label: Text(labelBulan(b)),
                  selected: bulan == b,
                  onSelected: (_) => setState(() => bulan = b),
                ),
            ],
          ),
          for (final d in tampil)
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: () => tambah(d),
              leading: Icon(d['m'] == true
                  ? Icons.south_west_rounded
                  : Icons.north_east_rounded),
              title: Text(d['t'] as String),
              subtitle: Text('${d['d']}  •  ${d['k'] ?? 'Lainnya'}  •  '
                  '${rupiah(d['n'] as int)}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => hapus(d),
              ),
            ),
        ],
      ),
    );
  }
}
